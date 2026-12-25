import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:specialdays/core/utils/turkey_time.dart';
import 'package:specialdays/models/prayer_times.dart';
import 'package:specialdays/services/prayer_times_service.dart';

void main() {
  final service = PrayerTimesService();

  test('matches the times Diyanet publishes, minute for minute', () {
    final fixture = jsonDecode(
      File('test/fixtures/diyanet_prayer_times_2027.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final cities = fixture['cities'] as Map<String, dynamic>;
    final exact = <String, int>{};
    final tooFar = <String>[];
    var days = 0;

    for (final MapEntry(key: cityId, value: rows) in cities.entries) {
      for (final MapEntry(key: date, value: published)
          in (rows as Map<String, dynamic>).entries) {
        final official = (published as String).split(' ');
        final computed = service
            .calculateForDate(
              city: TurkishCity.byId(cityId),
              date: DateTime.parse(date),
            )
            .entries;
        days++;
        for (var i = 0; i < 6; i++) {
          final [hour, minute] = official[i].split(':').map(int.parse).toList();
          final gap = computed[i].time.hour * 60 +
              computed[i].time.minute -
              (hour * 60 + minute);
          final label = computed[i].label;
          if (gap == 0) exact[label] = (exact[label] ?? 0) + 1;
          if (gap.abs() > 1) tooFar.add('$cityId $date $label: $gap min');
        }
      }
    }

    expect(days, equals(240));
    expect(tooFar, isEmpty);
    for (final label in [
      'İmsak',
      'Güneş',
      'Öğle',
      'İkindi',
      'Akşam',
      'Yatsı'
    ]) {
      expect(
        (exact[label] ?? 0) / days,
        greaterThan(0.93),
        reason: '$label must not drift from Diyanet in one direction',
      );
    }
  });

  group('next prayer', () {
    final istanbul = TurkishCity.byId('istanbul');

    test('is counted on the clock in Türkiye, wherever the visitor is', () {
      // 13:00 in Istanbul, 11:00 in Berlin, 05:00 in New York.
      final now = TurkeyTime.wallClock(DateTime.utc(2027, 1, 10, 10));
      final next = service.nextPrayer(city: istanbul, now: now);

      // Diyanet: Öğle 13:16.
      expect(next.label, equals('Öğle'));
      expect(next.time.difference(now), equals(const Duration(minutes: 16)));
    });

    test('rolls over to the next morning after Yatsı', () {
      final now = TurkeyTime.wallClock(DateTime.utc(2027, 1, 9, 20, 30));
      final next = service.nextPrayer(city: istanbul, now: now);

      expect(now.hour, equals(23));
      expect(next.label, equals('İmsak'));
      expect(next.time.day, equals(10));
    });

    test('counts midnight in Türkiye as the new day', () {
      // 22:30 on 9 January in Berlin is 00:30 on 10 January in Istanbul.
      final now = TurkeyTime.wallClock(DateTime.utc(2027, 1, 9, 21, 30));

      expect((now.day, now.hour, now.minute), equals((10, 0, 30)));
    });
  });
}
