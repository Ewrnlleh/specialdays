import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:specialdays/core/theme/app_theme.dart';
import 'package:specialdays/main.dart';
import 'package:specialdays/providers/special_days_providers.dart';
import 'package:specialdays/screens/calendar_screen.dart';
import 'package:specialdays/screens/day_detail_screen.dart';
import 'package:specialdays/screens/holidays_screen.dart';
import 'package:specialdays/screens/prayer_times_screen.dart';
import 'package:specialdays/widgets/day_leaf.dart';

import 'support/site.dart';

void main() {
  setUpAll(loadSiteFonts);

  for (final width in [320.0, 360.0, 412.0]) {
    testWidgets('the name is shown whole at $width px', (tester) async {
      await pumpSite(tester, size: Size(width, 720));

      final name =
          tester.renderObject<RenderParagraph>(find.text('Özel Günler'));
      expect(
        name.size.width,
        greaterThanOrEqualTo(name.getMaxIntrinsicWidth(double.infinity)),
      );
    });
  }

  for (final width in [600.0, 768.0, 899.0]) {
    testWidgets('header buttons end at the right edge at $width px',
        (tester) async {
      await pumpSite(tester, size: Size(width, 900));

      final right = tester.getTopRight(find.byTooltip('Koyu görünüm')).dx;
      expect(right, inInclusiveRange(width - 24, width));
    });
  }

  testWidgets('tabs lead to the three pages', (tester) async {
    await pumpSite(tester);
    expect(find.byType(CalendarScreen), findsOneWidget);

    await tester.tapOn(find.text('Tatiller'));
    expect(find.byType(HolidaysScreen), findsOneWidget);

    await tester.tapOn(find.text('Namaz vakitleri'));
    expect(find.byType(PrayerTimesScreen), findsOneWidget);

    await tester.tapOn(find.text('Takvim'));
    expect(find.byType(CalendarScreen), findsOneWidget);
  });

  test('the days are there before the first picture', () async {
    SharedPreferences.setMockInitialValues({
      'sp_last_remote_sync_v1': DateTime.now().toIso8601String(),
    });
    final site = await loadSite();
    addTearDown(site.dispose);

    expect(site.read(visibleSpecialDaysProvider).hasValue, isTrue);
  });

  testWidgets('the calendar stays up while the days are read anew',
      (tester) async {
    final site = await pumpSite(tester);

    site.read(remoteSyncRevisionProvider.notifier).state++;
    await tester.pump();

    expect(site.read(visibleSpecialDaysProvider).hasValue, isTrue);
    expect(find.byType(CalendarScreen), findsOneWidget);
  });

  testWidgets('the name leads back to today', (tester) async {
    await pumpSite(tester);
    await tester.tapOn(find.byTooltip('Sonraki ay'));
    await tester.tapOn(find.text('Tatiller'));

    await tester.tapOn(find.text('Özel Günler'));

    expect(find.text('Aralık 2026'), findsOneWidget);
    expect(inside(DayLeaf, find.text('Salı')), findsOneWidget);
  });

  testWidgets('the theme is switched and remembered', (tester) async {
    final site = await pumpSite(tester);
    await tester.tapOn(find.byTooltip('Koyu görünüm'));

    expect(
      Theme.of(tester.element(find.byType(CalendarScreen))).brightness,
      Brightness.dark,
    );
    expect(find.byTooltip('Açık görünüm'), findsOneWidget);
    expect(
      site.read(storageServiceProvider).loadSettings().themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('the bar of the browser continues the header', (tester) async {
    Color? bar() => SystemChrome.latestStyle?.statusBarColor;

    await pumpSite(tester, size: phone);
    expect(bar(), equals(CalendarColors.light.wallDeep));

    await tester.tapOn(find.byTooltip('Koyu görünüm'));
    expect(bar(), equals(CalendarColors.dark.wallDeep));

    await tester.tapOn(find.text('Sıradaki: Yılbaşı'));
    await tester.tapOn(find.text('Yılbaşı').first);
    expect(find.byType(DayDetailScreen), findsOneWidget);
    expect(bar(), equals(CalendarColors.dark.wallDeep));
  });

  testWidgets('Ctrl+K searches and Enter opens the first day found',
      (tester) async {
    await pumpSite(tester);
    await tester.tapOn(find.text('Tatiller'));

    await tester.pressCtrlK();
    await tester.submitText('29 ekim');

    expect(find.text('Ekim 2027'), findsOneWidget);
    expect(
      inside(DayLeaf, find.text('29 Ekim Cumhuriyet Bayramı')),
      findsOneWidget,
    );
  });

  testWidgets('a Mac names the shortcut without the sign its fonts lack',
      (tester) async {
    await pumpSite(tester);
    expect(
      find.textContaining('Cmd+K', findRichText: true),
      findsOneWidget,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('on a phone a day found opens as a page of its own',
      (tester) async {
    await pumpSite(tester, size: phone);

    await tester.tapOn(find.byTooltip('Ara'));
    await tester.submitText('berat');

    expect(find.byType(DayDetailScreen), findsOneWidget);
    expect(inside(DayLeaf, find.text('Berat Kandili')), findsOneWidget);
  });

  testWidgets('a search without a match says what to try', (tester) async {
    await pumpSite(tester);
    await tester.pressCtrlK();
    await tester.submitText('qwerty');

    expect(find.textContaining('“qwerty” ile eşleşen'), findsOneWidget);
  });
}
