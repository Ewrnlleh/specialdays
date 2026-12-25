import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:specialdays/widgets/day_leaf.dart';
import 'package:specialdays/widgets/day_row.dart';
import 'package:specialdays/widgets/greeting_card_sheet.dart';
import 'package:specialdays/widgets/leaf.dart';
import 'package:specialdays/widgets/paper_dialog.dart';
import 'package:specialdays/widgets/quick_search_dialog.dart';

import 'support/site.dart';

void main() {
  setUpAll(loadSiteFonts);

  testWidgets('the greeting on a card can be rewritten', (tester) async {
    await pumpSite(tester, now: DateTime(2027, 1, 4, 12));
    await tester.tapOn(find.text('Tebrik kartı'));

    expect(
      inside(GreetingCardPreview, find.textContaining('Miraç Kandiliniz')),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'Kandilin mübarek olsun.');
    await tester.pumpAndSettle();
    expect(
      inside(GreetingCardPreview, find.text('Kandilin mübarek olsun.')),
      findsOneWidget,
    );
    expect(find.text('Resim olarak indir'), findsOneWidget);
  });

  testWidgets('a card changes its colours', (tester) async {
    await pumpSite(tester, now: DateTime(2027, 1, 4, 12));
    await tester.tapOn(find.text('Tebrik kartı'));

    Color paper() => tester
        .widget<GreetingCardPreview>(find.byType(GreetingCardPreview))
        .style
        .paper;
    final before = paper();
    for (final style in ['Beyaz', 'Gece', 'Yeşil', 'Kırmızı']) {
      expect(find.text(style), findsOneWidget);
    }
    await tester.tapOn(find.text('Gece'));
    expect(paper(), isNot(equals(before)));
  });

  testWidgets('a memorial card carries no congratulation', (tester) async {
    await pumpSite(tester, now: DateTime(2026, 11, 10, 9, 5));
    await tester.tapOn(find.text('Anma kartı'));

    expect(
      inside(GreetingCardSheet, find.text('Anma kartı')),
      findsOneWidget,
    );
    expect(
      inside(GreetingCardPreview, find.textContaining('kutlu')),
      findsNothing,
    );
  });

  testWidgets('search lists what comes next before a word is typed',
      (tester) async {
    await pumpSite(tester);
    await tester.pressCtrlK();

    final titles = inside(QuickSearchDialog, find.text('Yılbaşı'));
    expect(titles, findsWidgets);
  });

  testWidgets('searching works without Turkish letters', (tester) async {
    await pumpSite(tester);
    await tester.pressCtrlK();
    await tester.submitText('yilbasi 2028');

    expect(inside(DayLeaf, find.text('2028')), findsOneWidget);
    expect(inside(DayLeaf, find.text('Yılbaşı')), findsOneWidget);
  });

  testWidgets('the month picker names the year it is on', (tester) async {
    await pumpSite(tester);
    await tester.tapOn(find.text('Aralık 2026'));

    expect(find.text('Ay ve yıl seç'), findsOneWidget);
    await tester.tapOn(find.text('2027'));
    await tester.tapOn(find.text('Mayıs'));
    expect(find.text('Mayıs 2027'), findsOneWidget);
  });

  testWidgets('the way out of a day window covers nothing', (tester) async {
    await pumpSite(tester);
    await tester.tapOn(find.text('Tatiller'));
    await tester.tapOn(inside(DayRow, find.text('Miraç Kandili')).first);

    final close = find.byTooltip('Kapat');
    expect(
      tester.getRect(close).overlaps(tester.getRect(find.byType(LeafPad).last)),
      isFalse,
    );
    await tester.tapOn(close);
    expect(find.byType(DayLeaf), findsNothing);
  });

  testWidgets('the date in the form stands under the title', (tester) async {
    await pumpSite(tester);
    await tester.tapOn(find.text('Özel gün ekle'));

    final title = tester.getTopLeft(find.byType(EditableText).first).dx;
    final date = inside(PaperDialog, find.text('22 Aralık 2026, Salı'));
    expect(tester.getTopLeft(date).dx, moreOrLessEquals(title, epsilon: 0.5));
  });

  testWidgets('the date picker speaks like the rest of the site',
      (tester) async {
    await pumpSite(tester);
    await tester.tapOn(find.text('Özel gün ekle'));
    await tester.tapOn(inside(PaperDialog, find.text('22 Aralık 2026, Salı')));

    expect(find.text('Tarih seç'), findsOneWidget);
    expect(find.text('Vazgeç'), findsOneWidget);
    await tester.tapOn(find.text('25').last);
    await tester.tapOn(find.text('Seç'));
    expect(
      inside(PaperDialog, find.text('25 Aralık 2026, Cuma')),
      findsOneWidget,
    );
  });
}
