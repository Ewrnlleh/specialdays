import 'package:flutter_test/flutter_test.dart';
import 'package:specialdays/core/utils/greeting_messages.dart';
import 'package:specialdays/models/special_day.dart';
import 'package:specialdays/services/local_asset_service.dart';

SpecialDay _personal(String title) => SpecialDay(
      id: 'custom_1',
      title: title,
      description: '',
      date: DateTime(2027, 4, 2),
      category: DayCategory.personal,
      isCustom: true,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<SpecialDay> bundled;
  setUpAll(() async {
    bundled = (await LocalAssetService().loadBundledDataset()).days;
  });

  SpecialDay byId(String id) => bundled.firstWhere((d) => d.id == id);

  test('knows which bundled days remember the dead', () {
    final memorials = bundled
        .where(GreetingHelper.isMemorial)
        .map((d) => d.id)
        .toList(growable: false);

    // 19 Mayıs has "Anma" in its name but is celebrated.
    expect(
      memorials,
      unorderedEquals(['tr_canakkale_zaferi', 'tr_15_temmuz', 'tr_10_kasim']),
    );
  });

  test('never congratulates anyone on a day of remembrance', () {
    final memorials = [
      ...bundled.where(GreetingHelper.isMemorial),
      _personal('Dedemi Anma Günü'),
      _personal('BABAMI ANMA GÜNÜ'),
    ];

    for (final day in memorials) {
      final messages = GreetingHelper.messagesFor(day);
      expect(messages, isNotEmpty, reason: day.title);
      for (final message in messages) {
        expect(
          message,
          isNot(matches(RegExp('kutlu olsun|mutlu|güzel anılar|İyi ki'))),
          reason: day.title,
        );
        expect(message, contains('anıyoruz'), reason: day.title);
      }
    }
  });

  test('still congratulates on holidays and birthdays', () {
    expect(
      GreetingHelper.messagesFor(byId('tr_19_mayis')).first,
      contains('kutlu olsun'),
    );
    expect(
      GreetingHelper.messagesFor(_personal('Doğum Günüm')).first,
      contains('kutlu olsun'),
    );
  });

  test('does not call the start of the three holy months a kandil', () {
    final message =
        GreetingHelper.messagesFor(byId('rel_2027_uc_aylar')).join(' ');

    expect(message.toLowerCase(), isNot(contains('kandil')));
  });

  test('names a kandil without the Hijri year in its title', () {
    // The title is "Miraç Kandili (1449)".
    final message =
        GreetingHelper.messagesFor(byId('rel_2027_mirac_2')).join(' ');

    expect(message, contains('Miraç Kandili'));
    expect(message, isNot(contains('1449')));
  });

  test('does not celebrate Aşure, which is also a day of mourning', () {
    final message = GreetingHelper.messagesFor(byId('rel_2027_asure')).join();

    expect(message, isNot(contains('kutlu olsun')));
  });
}
