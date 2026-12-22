import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:specialdays/app.dart';
import 'package:specialdays/providers/special_days_providers.dart';
import 'package:specialdays/screens/countdown_screen.dart';
import 'package:specialdays/services/notification_service.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
  });

  Future<void> pumpSpecialDaysApp(
    WidgetTester tester, {
    Size logicalSize = const Size(430, 932),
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
          useGoogleFontsProvider.overrideWithValue(false),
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
    'Navigates across all 5 tabs, calendar modes, Imsakiye, and leave planner on mobile',
    (WidgetTester tester) async {
      await pumpSpecialDaysApp(tester);

      // 1. Takvim tab: Monthly -> Weekly -> Agenda view modes
      expect(find.text('Aralık 2026'), findsOneWidget);
      await tester.tap(find.text('Haftalık'));
      await tester.pumpAndSettle();
      expect(
        find.text('Üç Ayların Başlangıcı ve Regaib Kandili'),
        findsOneWidget,
      );

      await tester.tap(find.text('Ajanda'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Aralık 2026 Ajandası'), findsOneWidget);

      // 2. Liste tab: search & sort
      await tester.tap(find.text('Liste'));
      await tester.pumpAndSettle();
      expect(find.text('Tarih Listesi'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Cumhuriyet');
      await tester.pumpAndSettle();
      expect(find.text('29 Ekim Cumhuriyet Bayramı'), findsWidgets);
      await tester.tap(find.byTooltip('Temizle'));
      await tester.pumpAndSettle();

      // 3. Geri Sayım tab: live timer & annual leave planner
      await tester.tap(find.text('Geri Sayım'));
      await tester.pumpAndSettle();
      expect(find.text('Kategori Bazlı Yaklaşanlar'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Yıllık İzin & Tatil Birleştirme Planlayıcı'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(CountdownScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(
        find.text('Yıllık İzin & Tatil Birleştirme Planlayıcı'),
        findsOneWidget,
      );

      // 4. İmsakiye tab: daily timings & Ramadan Imsakiye switch
      await tester.tap(find.text('İmsakiye'));
      await tester.pumpAndSettle();
      expect(find.text('Namaz Vakitleri & İmsakiye'), findsOneWidget);
      expect(find.text('İmsak'), findsOneWidget);
      await tester.tap(find.text('Ramazan İmsakiyesi'));
      await tester.pumpAndSettle();
      expect(find.text('İmsak (Sahur)'), findsOneWidget);

      // 5. Bildirimler & Ayarlar tab: country & color theme customization
      await tester.tap(find.text('Bildirimler'));
      await tester.pumpAndSettle();
      expect(find.text('Bildirimler ve Ayarlar'), findsOneWidget);
      expect(find.text('Hatırlatıcı Bildirimleri'), findsOneWidget);
    },
  );

  testWidgets(
    'Renders modern desktop sidebar, adds personal day, and launches visual greeting card builder',
    (WidgetTester tester) async {
      await pumpSpecialDaysApp(
        tester,
        logicalSize: const Size(1280, 900),
      );

      expect(find.text('MENÜ'), findsOneWidget);
      expect(find.text('SIRADAKİ GÜN'), findsOneWidget);

      await tester.tap(find.text('Özel Gün Ekle'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Başlık'),
        'Evlilik Yıl Dönümü',
      );
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();

      expect(find.text('Evlilik Yıl Dönümü'), findsOneWidget);

      await tester.tap(find.text('Evlilik Yıl Dönümü'));
      await tester.pumpAndSettle();

      expect(find.text('Gün Detayı'), findsOneWidget);
      expect(find.text('Hazır Kutlama ve Tebrik Mesajları'), findsOneWidget);

      await tester.tap(find.text('Tebrik Kartı Oluştur'));
      await tester.pumpAndSettle();
      expect(find.text('Görsel Tebrik Kartı Oluştur'), findsOneWidget);
    },
  );
}
