import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:specialdays/app.dart';
import 'package:specialdays/providers/special_days_providers.dart';
import 'package:specialdays/services/notification_service.dart';

/// 22 December 2026, 14.00 in Türkiye, wherever the tests run.
final DateTime siteNow = DateTime.utc(2026, 12, 22, 11).toLocal();

const Size desktop = Size(1400, 920);
const Size phone = Size(412, 915);

/// Loads the real fonts: with the test font every text would be much wider.
Future<void> loadSiteFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final families = {
    'SofiaSans': ['SofiaSans-Regular', 'SofiaSans-SemiBold'],
    'SofiaSansExtraCondensed': [
      'SofiaSansExtraCondensed-Medium',
      'SofiaSansExtraCondensed-Bold',
      'SofiaSansExtraCondensed-ExtraBold',
    ],
  };
  await Future.wait([
    for (final MapEntry(key: family, value: files) in families.entries)
      (FontLoader(family)
            ..addFont(rootBundle.load('assets/fonts/${files.first}.ttf'))
            ..addFont(rootBundle.load('assets/fonts/${files[1]}.ttf'))
            ..addFont(rootBundle.load('assets/fonts/${files.last}.ttf')))
          .load(),
  ]);
}

/// Opens the site in a window of [size] at [now].
Future<ProviderContainer> pumpSite(
  WidgetTester tester, {
  Size size = desktop,
  DateTime? now,
  double textScale = 1,
  Map<String, Object> stored = const {},
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      autoRemoteRefreshEnabledProvider.overrideWithValue(false),
      notificationServiceProvider.overrideWithValue(
        NotificationService(platformEnabled: false),
      ),
      currentDateTimeProvider.overrideWithValue(now ?? siteNow),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const SpecialDaysApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

extension SiteActions on WidgetTester {
  Future<void> tapOn(FinderBase<Element> finder) async {
    await ensureVisible(finder);
    await pumpAndSettle();
    await tap(finder);
    await pumpAndSettle();
  }

  Future<void> pressCtrlK() async {
    await sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await sendKeyEvent(LogicalKeyboardKey.keyK);
    await sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await pumpAndSettle();
  }

  Future<void> submitText(String text) async {
    await enterText(find.byType(TextField), text);
    await pumpAndSettle();
    await testTextInput.receiveAction(TextInputAction.done);
    await pumpAndSettle();
  }
}

Finder inside(Type widget, FinderBase<Element> matching) =>
    find.descendant(of: find.byType(widget), matching: matching);
