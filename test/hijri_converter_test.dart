import 'package:flutter_test/flutter_test.dart';
import 'package:specialdays/core/utils/hijri_converter.dart';
import 'package:specialdays/services/local_asset_service.dart';

/// First day of every Hijri month as published by Diyanet: the 2025 and 2026
/// religious day lists and the 2027 daily prayer time pages.
const _officialMonthStarts = <(String, int, int)>[
  ('2025-01-01', 7, 1446),
  ('2025-01-31', 8, 1446),
  ('2025-03-01', 9, 1446),
  ('2025-03-30', 10, 1446),
  ('2025-04-29', 11, 1446),
  ('2025-05-28', 12, 1446),
  ('2025-06-26', 1, 1447),
  ('2025-07-26', 2, 1447),
  ('2025-08-24', 3, 1447),
  ('2025-09-23', 4, 1447),
  ('2025-10-23', 5, 1447),
  ('2025-11-21', 6, 1447),
  ('2025-12-21', 7, 1447),
  ('2026-01-20', 8, 1447),
  ('2026-02-19', 9, 1447),
  ('2026-03-20', 10, 1447),
  ('2026-04-18', 11, 1447),
  ('2026-05-18', 12, 1447),
  ('2026-06-16', 1, 1448),
  ('2026-07-15', 2, 1448),
  ('2026-08-14', 3, 1448),
  ('2026-09-12', 4, 1448),
  ('2026-10-12', 5, 1448),
  ('2026-11-10', 6, 1448),
  ('2026-12-10', 7, 1448),
  ('2027-01-09', 8, 1448),
  ('2027-02-08', 9, 1448),
  ('2027-03-09', 10, 1448),
  ('2027-04-08', 11, 1448),
  ('2027-05-07', 12, 1448),
  ('2027-06-06', 1, 1449),
  ('2027-07-05', 2, 1449),
  ('2027-08-03', 3, 1449),
  ('2027-09-02', 4, 1449),
  ('2027-10-01', 5, 1449),
  ('2027-10-31', 6, 1449),
  ('2027-11-29', 7, 1449),
  ('2027-12-29', 8, 1449),
];

DateTime _nextDay(DateTime d) => DateTime(d.year, d.month, d.day + 1);

String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every day of 2025-2027 matches the Diyanet calendar', () {
    final wrong = <String>[];
    var checked = 0;

    for (var i = 0; i < _officialMonthStarts.length; i++) {
      final (start, month, year) = _officialMonthStarts[i];
      final end = i + 1 < _officialMonthStarts.length
          ? DateTime.parse(_officialMonthStarts[i + 1].$1)
          : DateTime(2028);
      var expectedDay = 1;
      for (var d = DateTime.parse(start); d.isBefore(end); d = _nextDay(d)) {
        final actual = HijriConverter.fromGregorian(d);
        if (actual.day != expectedDay ||
            actual.month != month ||
            actual.year != year) {
          wrong.add('${_iso(d)}: ${actual.format()}');
        }
        expectedDay++;
        checked++;
      }
    }

    expect(checked, equals(1095));
    expect(wrong, isEmpty);
  });

  test('days run on without a repeat or a gap', () {
    var previous = HijriConverter.fromGregorian(DateTime(2025));
    for (var d = DateTime(2025, 1, 2); d.year < 2036; d = _nextDay(d)) {
      final current = HijriConverter.fromGregorian(d);
      if (current.day == 1) {
        expect(previous.day, inInclusiveRange(29, 30), reason: _iso(d));
      } else {
        expect(current.day, equals(previous.day + 1), reason: _iso(d));
        expect(current.month, equals(previous.month), reason: _iso(d));
      }
      previous = current;
    }
  });

  test('agrees with the Hijri label of every bundled religious day', () async {
    final dataset = await LocalAssetService().loadBundledDataset();
    final labelled = dataset.days.where((d) => d.hijriLabel != null).toList();

    expect(labelled, hasLength(75));
    for (final day in labelled) {
      expect(
        HijriConverter.fromGregorian(day.date).format(),
        equals(day.hijriLabel),
        reason: '${_iso(day.date)} ${day.title}',
      );
    }
  });

  test('finds the Ramadan that starts in a Gregorian year', () {
    expect(
      HijriConverter.ramadanOf(2027),
      equals((start: DateTime(2027, 2, 8), days: 29)),
    );
    expect(
      HijriConverter.ramadanOf(2028),
      equals((start: DateTime(2028, 1, 28), days: 29)),
    );
    expect(
      HijriConverter.ramadanOf(2030),
      equals((start: DateTime(2030, 1, 5), days: 30)),
    );
  });
}
