import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:specialdays/app.dart';
import 'package:specialdays/providers/special_days_providers.dart';
import 'package:specialdays/screens/countdown_screen.dart';
import 'package:specialdays/services/notification_service.dart';

Future<void> _loadBundledFonts() async {
  final sansLoader = FontLoader('PlusJakartaSans')
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-Medium.ttf'))
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-SemiBold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-Bold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-ExtraBold.ttf'));

  final monoLoader = FontLoader('JetBrainsMono')
    ..addFont(rootBundle.load('assets/fonts/JetBrainsMono-Medium.ttf'))
    ..addFont(rootBundle.load('assets/fonts/JetBrainsMono-Bold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/JetBrainsMono-ExtraBold.ttf'));

  await Future.wait([sansLoader.load(), monoLoader.load()]);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('tr_TR');
    await _loadBundledFonts();
  });

  Future<void> pumpWebApp(
    WidgetTester tester, {
    Size logicalSize = const Size(1400, 920),
  }) async {
    tester.view.physicalSize = logicalSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fixedNow = DateTime(2026, 12, 22, 14, 0, 0);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationServiceProvider.overrideWithValue(
            NotificationService(platformEnabled: false),
          ),
          currentDateTimeProvider.overrideWithValue(fixedNow),
          focusedMonthProvider.overrideWith((ref) => DateTime(2026, 12)),
          selectedCalendarDateProvider.overrideWith(
            (ref) => DateTime(2026, 12, 10),
          ),
        ],
        child: const SpecialDaysApp(),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Desktop web layout renders full-canvas calendar, countdown/timeline, and Imsakiye cleanly',
    (WidgetTester tester) async {
      await pumpWebApp(tester);

      // 1. Takvim shows December 2026, in-cell title + right inspector actions
      expect(find.text('ÖZEL GÜNLER'), findsOneWidget);
      expect(find.text('Aralık 2026'), findsOneWidget);
      expect(
        find.text('Üç Ayların Başlangıcı ve Regaib Kandili'),
        findsWidgets,
      );
      expect(find.text('Google Takvim\'e Ekle'), findsOneWidget);
      expect(find.text('.ics İndir'), findsOneWidget);

      // 2. Yaklaşanlar & Tatiller tab
      await tester.tap(find.text('Yaklaşanlar & Tatiller'));
      await tester.pumpAndSettle();

      expect(
        find.text('Yıllık İzin & Köprü Tatil Fırsatları'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Tarih Listesi'),
        220,
        scrollable: find
            .descendant(
              of: find.byType(CountdownScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Tarih Listesi'), findsOneWidget);

      // 3. İmsakiye tab
      await tester.tap(find.text('İmsakiye'));
      await tester.pumpAndSettle();

      expect(find.text('İstanbul Namaz Vakitleri'), findsOneWidget);
      expect(find.text('İMSAK'), findsOneWidget);
      expect(find.text('AKŞAM'), findsOneWidget);
    },
  );

  testWidgets(
    'Spotlight search, personal day dialog, and greeting card modal work cleanly',
    (WidgetTester tester) async {
      await pumpWebApp(tester, logicalSize: const Size(1360, 900));

      // Open Spotlight search from top masthead
      await tester.tap(find.byTooltip('Ara (Ctrl+K)'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Cumhuriyet');
      await tester.pumpAndSettle();
      expect(find.text('29 Ekim Cumhuriyet Bayramı'), findsWidgets);

      // First result is upcoming October 2027
      await tester.tap(find.text('29 Ekim Cumhuriyet Bayramı').first);
      await tester.pumpAndSettle();
      expect(find.text('Ekim 2027'), findsOneWidget);

      // Open Greeting Card modal from right inspector
      await tester.tap(find.text('Tebrik Kartı Oluştur'));
      await tester.pumpAndSettle();
      expect(find.text('PNG Görsel Olarak İndir'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Add personal event via top bar
      await tester.tap(find.text('Özel Gün Ekle'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Başlık'),
        'Proje Lansmanı',
      );
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('Proje Lansmanı'), findsWidgets);
    },
  );

  testWidgets(
    'Responsive narrow browser layout renders cleanly without overflow',
    (WidgetTester tester) async {
      await pumpWebApp(tester, logicalSize: const Size(412, 915));

      expect(find.text('Aralık 2026'), findsOneWidget);
      await tester.tap(find.text('Yaklaşanlar & Tatiller'));
      await tester.pumpAndSettle();
      expect(find.text('GÜN'), findsOneWidget);

      await tester.tap(find.text('İmsakiye'));
      await tester.pumpAndSettle();
      expect(find.text('İstanbul Namaz Vakitleri'), findsOneWidget);
    },
  );
}
