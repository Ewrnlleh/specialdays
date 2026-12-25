import 'package:flutter_test/flutter_test.dart';
import 'package:specialdays/core/utils/day_search.dart';
import 'package:specialdays/models/special_day.dart';

import 'support/catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final today = DateTime(2026, 12, 24);
  late List<SpecialDay> days;
  setUpAll(() async => days = await loadTurkishCatalog());

  List<String> search(String query) => [
        for (final day in searchDays(days, query, today: today))
          '${day.date.day}.${day.date.month}.${day.date.year} ${day.title}',
      ];

  test('finds the example the search box suggests', () {
    expect(
      search('Ramazan 2027'),
      equals([
        '8.2.2027 Ramazan Başlangıcı',
        '5.3.2027 Kadir Gecesi',
        '8.3.2027 Ramazan Bayramı Arefesi',
        '9.3.2027 Ramazan Bayramı (1. Gün)',
        '10.3.2027 Ramazan Bayramı (2. Gün)',
        '11.3.2027 Ramazan Bayramı (3. Gün)',
      ]),
    );
  });

  group('understands the way people write', () {
    const nearest = {
      'yilbasi': '1.1.2027 Yılbaşı',
      'YILBAŞI': '1.1.2027 Yılbaşı',
      'yeni yıl': '1.1.2027 Yılbaşı',
      'mirac': '4.1.2027 Miraç Kandili',
      'beraat kandili': '22.1.2027 Berat Kandili',
      'arife': '8.3.2027 Ramazan Bayramı Arefesi',
      'şeker bayramı': '8.3.2027 Ramazan Bayramı Arefesi',
      'bayram mart': '8.3.2027 Ramazan Bayramı Arefesi',
      'işçi bayramı': '1.5.2027 1 Mayıs Emek ve Dayanışma Günü',
      'kurban bayramı tatili': '15.5.2027 Kurban Bayramı Arefesi',
      '1 muharrem': '6.6.2027 Hicrî Yılbaşı',
      'mevlüt': '13.8.2027 Mevlid Kandili',
      "Atatürk'ü anma": '19.5.2027 19 Mayıs Atatürk’ü Anma, Gençlik ve Spor '
          'Bayramı',
      'regaip': '2.12.2027 Regaib Kandili',
      'dini günler': '4.1.2027 Miraç Kandili',
      'resmi tatiller': '1.1.2027 Yılbaşı',
    };
    for (final MapEntry(key: query, value: expected) in nearest.entries) {
      test(query, () => expect(search(query).firstOrNull, equals(expected)));
    }
  });

  test('takes a day number as a whole number', () {
    expect(
      search('10 kasım'),
      equals([
        for (final year in [2027, 2028, 2026, 2025])
          '10.11.$year 10 Kasım Atatürk’ü Anma Günü',
      ]),
    );
    // Nothing falls on 2 May; the "2" must not match 2027 or 20-29 May.
    expect(search('2 mayıs'), isEmpty);
  });

  test('lists coming days first, then past ones from the latest back', () {
    expect(
      search('yılbaşı'),
      equals([
        '1.1.2027 Yılbaşı',
        '6.6.2027 Hicrî Yılbaşı',
        '1.1.2028 Yılbaşı',
        '25.5.2028 Hicrî Yılbaşı',
        '16.6.2026 Hicrî Yılbaşı',
        '1.1.2026 Yılbaşı',
        '26.6.2025 Hicrî Yılbaşı',
        '1.1.2025 Yılbaşı',
      ]),
    );
  });

  test('does not list a civic day because it falls in a holy month', () {
    // 8 March 2027 is 29 Ramazan 1448.
    expect(
      search('ramazan 2027'),
      isNot(contains('8.3.2027 Dünya Kadınlar Günü')),
    );
  });

  test('finds nothing for a word that is in no day', () {
    expect(search('zürafa'), isEmpty);
  });

  test('starts from the next day when nothing is typed', () {
    expect(search('  ').first, equals('1.1.2027 Yılbaşı'));
  });
}
