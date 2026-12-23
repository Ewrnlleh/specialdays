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
          autoRemoteRefreshEnabledProvider.overrideWithValue(false),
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
    'Desktop web layout renders full-canvas calendar, countdown/timeline, and 81-province Imsakiye cleanly',
    (WidgetTester tester) async {
      await pumpWebApp(tester);

      expect(find.text('Özel Günler'), findsOneWidget);
      expect(find.text('Aralık 2026'), findsOneWidget);
      expect(
        find.text('Üç Ayların Başlangıcı ve Regaib Kandili'),
        findsWidgets,
      );
      expect(find.text('Google Takvim\'e Ekle'), findsOneWidget);
      expect(find.text('.ics İndir'), findsOneWidget);

      await tester.tap(find.text('Tatil & Sayaç'));
      await tester.pumpAndSettle();

      expect(
        find.text('Yıllık İzin & Köprü Tatil Fırsatları'),
        findsOneWidget,
      );

      // Verify Dark Mode filter pill contrast & wrapped multi-day leave cards
      await tester.tap(find.byTooltip('Koyu Görünüm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dinî Günler'));
      await tester.pumpAndSettle();

      final diniText = tester.widget<Text>(find.text('Dinî Günler'));
      final tumuText = tester.widget<Text>(find.text('Tümü'));
      expect(diniText.style?.color, equals(const Color(0xFF090D14)));
      expect(tumuText.style?.color, equals(const Color(0xFFF8FAFC)));

      await tester.tap(find.byTooltip('Açık Görünüm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tümü'));
      await tester.pumpAndSettle();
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

      await tester.tap(find.text('İmsakiye'));
      await tester.pumpAndSettle();

      expect(find.text('İstanbul Namaz Vakitleri'), findsOneWidget);
      expect(find.text('İMSAK'), findsOneWidget);
      expect(find.text('AKŞAM'), findsOneWidget);

      // Verify 81-province selector searches by plate code and switches province
      await tester.tap(find.text('34 İstanbul'));
      await tester.pumpAndSettle();
      expect(find.text('81 İl'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, '61');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Trabzon'));
      await tester.pumpAndSettle();
      expect(find.text('Trabzon Namaz Vakitleri'), findsOneWidget);
    },
  );

  testWidgets(
    'Spotlight search, personal day dialog, and greeting card modal work cleanly',
    (WidgetTester tester) async {
      await pumpWebApp(tester, logicalSize: const Size(1360, 900));

      await tester.tap(find.byTooltip('Ara (Ctrl+K)'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Cumhuriyet');
      await tester.pumpAndSettle();
      expect(find.text('29 Ekim Cumhuriyet Bayramı'), findsWidgets);

      await tester.tap(find.text('29 Ekim Cumhuriyet Bayramı').first);
      await tester.pumpAndSettle();
      expect(find.text('Ekim 2027'), findsOneWidget);

      await tester.tap(find.text('Tebrik Kartı Oluştur'));
      await tester.pumpAndSettle();
      expect(find.text('PNG Görsel Olarak İndir'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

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
      await tester.tap(find.text('Tatil & Sayaç'));
      await tester.pumpAndSettle();
      expect(find.text('GÜN'), findsOneWidget);

      await tester.tap(find.text('İmsakiye'));
      await tester.pumpAndSettle();
      expect(find.text('İstanbul Namaz Vakitleri'), findsOneWidget);
    },
  );
}
