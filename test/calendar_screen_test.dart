import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:specialdays/screens/day_detail_screen.dart';
import 'package:specialdays/widgets/day_leaf.dart';
import 'package:specialdays/widgets/month_picker.dart';
import 'package:specialdays/widgets/month_sheet.dart';

import 'support/site.dart';

Finder dayCell(int year, int month, int day) =>
    inside(MonthSheet, find.byKey(ValueKey(DateTime(year, month, day))));

void main() {
  setUpAll(loadSiteFonts);

  testWidgets('opens on today', (tester) async {
    await pumpSite(tester);

    expect(find.text('Aralık 2026'), findsOneWidget);
    expect(inside(DayLeaf, find.text('22')), findsOneWidget);
    expect(inside(DayLeaf, find.text('13 Recep 1448')), findsOneWidget);
    expect(find.text('Yılın 356. günü'), findsOneWidget);
  });

  testWidgets('an ordinary day leads to the next special one', (tester) async {
    await pumpSite(tester);

    expect(find.text('Sıradaki: Yılbaşı'), findsOneWidget);
    expect(find.text('10 gün sonra'), findsOneWidget);

    await tester.tapOn(find.text('Sıradaki: Yılbaşı'));
    expect(find.text('Ocak 2027'), findsOneWidget);
    expect(inside(DayLeaf, find.text('Yılbaşı')), findsOneWidget);
    expect(find.text('Resmî tatil, 10 gün kaldı'), findsOneWidget);
  });

  testWidgets('a tap on a day puts it on the leaf', (tester) async {
    await pumpSite(tester);
    await tester.tapOn(dayCell(2026, 12, 10));

    expect(
      inside(DayLeaf, find.text('Üç Ayların Başlangıcı ve Regaib Kandili')),
      findsOneWidget,
    );
    expect(inside(DayLeaf, find.text('1 Recep 1448')), findsOneWidget);
    expect(find.text('Dinî gün, 12 gün önce'), findsOneWidget);
    expect(find.text('Tebrik kartı'), findsOneWidget);
  });

  testWidgets('nobody is congratulated on a memorial day', (tester) async {
    await pumpSite(tester, now: DateTime(2026, 11, 10, 9, 5));

    expect(find.text('Anma günü, bugün'), findsOneWidget);
    expect(find.text('Anma kartı'), findsOneWidget);
    expect(find.text('Tebrik kartı'), findsNothing);
    expect(find.textContaining('utlanıyor'), findsNothing);
  });

  testWidgets('a holiday shows the break around it', (tester) async {
    await pumpSite(tester, now: DateTime(2027, 5, 1, 12));
    await tester.tapOn(dayCell(2027, 5, 18));

    expect(find.text('2 gün izinle 9 gün: 15–23 Mayıs'), findsOneWidget);
    expect(find.text('İzin günleri: 20 ve 21 Mayıs'), findsOneWidget);
  });

  for (final size in [desktop, phone]) {
    testWidgets('the month stays in place at ${size.width} px', (tester) async {
      await pumpSite(tester, size: size);
      final place = tester.getRect(find.byType(MonthSheet));

      // January 2027 has no event on the 1st's neighbours, February 2027
      // fills exactly four rows, May 2027 needs six.
      for (var month = 0; month < 6; month++) {
        await tester.tap(find.byTooltip('Sonraki ay'));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byType(MonthSheet)), equals(place));
      }
    });
  }

  testWidgets('turning the page selects today or the 1st', (tester) async {
    await pumpSite(tester);
    await tester.tapOn(find.byTooltip('Önceki ay'));
    expect(inside(DayLeaf, find.text('Pazar')), findsOneWidget);
    expect(inside(DayLeaf, find.text('1')), findsOneWidget);

    await tester.tapOn(find.byTooltip('Sonraki ay'));
    expect(inside(DayLeaf, find.text('22')), findsOneWidget);
  });

  testWidgets('the calendar ends with its last year', (tester) async {
    await pumpSite(tester);
    await tester.tapOn(find.text('Aralık 2026'));
    await tester.tapOn(find.text('2028'));
    await tester.tapOn(inside(MonthPicker, find.text('Aralık')));

    expect(find.text('Aralık 2028'), findsOneWidget);
    final next = tester.widget<IconButton>(
      find.ancestor(
        of: find.byTooltip('Sonraki ay'),
        matching: find.byType(IconButton),
      ),
    );
    expect(next.onPressed, isNull);
  });

  testWidgets('a day of the neighbouring month turns the page', (tester) async {
    await pumpSite(tester);
    await tester.tapOn(dayCell(2027, 1, 4));

    expect(find.text('Ocak 2027'), findsOneWidget);
    expect(inside(DayLeaf, find.text('Miraç Kandili')), findsOneWidget);
  });

  testWidgets('the signs are explained', (tester) async {
    await pumpSite(tester, size: phone);

    for (final sign in [
      'Resmî tatil',
      'Yarım gün tatil',
      'Dinî gün',
      'Özel ve anma',
      'Kişisel',
    ]) {
      expect(inside(MonthSheet, find.text(sign)), findsOneWidget);
    }
  });

  testWidgets('days are read out in full', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSite(tester);

    expect(find.bySemanticsLabel('22 Aralık Salı, bugün'), findsOneWidget);
    expect(
      find.bySemanticsLabel('1 Ocak Cuma, Yılbaşı, resmî tatil'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('on a phone the leaf opens as a page', (tester) async {
    await pumpSite(tester, size: phone);
    await tester.tapOn(dayCell(2026, 12, 10));
    expect(
      find.text('Üç Ayların Başlangıcı ve Regaib Kandili'),
      findsWidgets,
    );

    await tester.tapOn(inside(CompactLeaf, find.text('Perşembe')));
    expect(find.byType(DayDetailScreen), findsOneWidget);
    expect(inside(DayLeaf, find.text('İkindi')), findsOneWidget);

    await tester.tapOn(find.byType(BackButton));
    expect(find.byType(MonthSheet), findsOneWidget);
  });

  testWidgets('on a phone the open leaf turns to the next special day',
      (tester) async {
    await pumpSite(tester, size: phone);
    await tester.tapOn(inside(CompactLeaf, find.text('Salı')));
    await tester.tapOn(inside(DayDetailScreen, find.text('Sıradaki: Yılbaşı')));

    expect(inside(DayLeaf, find.text('Yılbaşı')), findsOneWidget);
    expect(inside(DayLeaf, find.text('Cuma')), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Ocak 2027'), findsWidgets);
  });

  testWidgets('a personal day is added, changed and deleted', (tester) async {
    await pumpSite(tester);

    await tester.tapOn(find.text('Bu tarihe gün ekle'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Başlık'),
      'Elif’in doğum günü',
    );
    await tester.tapOn(find.text('Kaydet'));
    expect(
      inside(DayLeaf, find.text('Elif’in doğum günü')),
      findsOneWidget,
    );
    expect(find.text('Kişisel gün, bugün'), findsOneWidget);

    await tester.tapOn(find.byTooltip('Düzenle'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Başlık'),
      'Elif’in nikâhı',
    );
    await tester.tapOn(find.text('Kaydet'));
    expect(inside(DayLeaf, find.text('Elif’in nikâhı')), findsOneWidget);

    await tester.tapOn(find.byTooltip('Sil'));
    await tester.tapOn(find.widgetWithText(FilledButton, 'Sil'));
    expect(find.text('Elif’in nikâhı'), findsNothing);
    expect(find.text('Bu tarihte özel bir gün yok.'), findsOneWidget);
  });

  testWidgets('a personal day needs a title', (tester) async {
    await pumpSite(tester);
    await tester.tapOn(find.text('Özel gün ekle'));
    await tester.tapOn(find.text('Kaydet'));

    expect(find.text('Bir başlık yaz.'), findsOneWidget);
  });

  for (final width in [360.0, 375.0]) {
    testWidgets('a long month name moves nothing at $width px', (tester) async {
      await pumpSite(
        tester,
        size: Size(width, 1400),
        now: DateTime.utc(2026, 5, 1, 11).toLocal(),
      );
      final next = find.byTooltip('Sonraki ay');
      final place = tester.getTopLeft(next);
      for (final month in ['Haziran 2026', 'Temmuz 2026', 'Ağustos 2026']) {
        await tester.tapOn(next);
        expect(inside(MonthSheet, find.text(month)), findsOneWidget);
        expect(tester.getTopLeft(next), equals(place), reason: month);
      }
    });
  }

  for (final width in [345.0, 412.0, 620.0, 660.0, 680.0, 768.0]) {
    testWidgets('the weekday has its full size at $width px', (tester) async {
      await pumpSite(
        tester,
        size: Size(width, 900),
        now: DateTime.utc(2026, 5, 30, 11).toLocal(),
      );
      final weekday = inside(CompactLeaf, find.text('Cumartesi'));
      // Its place on the screen shows whether the text was scaled down.
      expect(
        tester.getRect(weekday).height,
        moreOrLessEquals(tester.renderObject<RenderBox>(weekday).size.height),
      );
    });
  }

  testWidgets('Tab goes through the leaf first and then through the month',
      (tester) async {
    await pumpSite(tester);

    final places = <String>[];
    for (var i = 0; i < 40; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focus = FocusManager.instance.primaryFocus!.context!;
      if (focus.findAncestorWidgetOfExactType<DayLeaf>() != null) {
        places.add('leaf');
      } else if (focus.findAncestorWidgetOfExactType<MonthSheet>() != null) {
        places.add('month');
      }
    }
    expect(places, contains('leaf'));
    expect(places, contains('month'));
    expect(places.lastIndexOf('leaf'), lessThan(places.indexOf('month')));
  });

  testWidgets('a day tells a screen reader that it can have the focus',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSite(tester);

    expect(
      tester.getSemantics(dayCell(2026, 12, 10)),
      isSemantics(
        label: '10 Aralık Perşembe, Üç Ayların Başlangıcı ve Regaib Kandili',
        isButton: true,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });
}
