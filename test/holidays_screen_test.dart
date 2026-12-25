import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:specialdays/screens/day_detail_screen.dart';
import 'package:specialdays/widgets/day_leaf.dart';
import 'package:specialdays/widgets/day_row.dart';
import 'package:specialdays/widgets/plan_strip.dart';

import 'support/site.dart';

void main() {
  setUpAll(loadSiteFonts);

  Future<void> open(WidgetTester tester,
      {Size size = desktop, DateTime? now}) async {
    await pumpSite(tester, size: size, now: now);
    await tester.tapOn(find.text('Tatiller'));
  }

  Iterable<String> listed(WidgetTester tester) => tester
      .widgetList<DayRow>(find.byType(DayRow))
      .map((row) => row.day.title);

  testWidgets('counts down to the next special day', (tester) async {
    await open(tester, now: DateTime(2026, 12, 24, 14, 54, 48));

    expect(find.text('8 gün kaldı'), findsWidgets);
    expect(
      find.text('Tam olarak 7 gün 9 saat 5 dakika 12 saniye'),
      findsOneWidget,
    );

    await tester.tapOn(find.byTooltip('Sonraki özel gün'));
    expect(
      find.text('Tam olarak 10 gün 9 saat 5 dakika 12 saniye'),
      findsOneWidget,
    );

    await tester.tapOn(find.byTooltip('Önceki özel gün'));
    expect(
      find.text('Tam olarak 7 gün 9 saat 5 dakika 12 saniye'),
      findsOneWidget,
    );
  });

  testWidgets('leaves out units that are zero', (tester) async {
    await open(tester, now: DateTime(2026, 12, 31, 23, 0, 5));
    expect(find.text('Tam olarak 59 dakika 55 saniye'), findsOneWidget);
  });

  testWidgets('a day that has come is not counted down', (tester) async {
    await open(tester, now: DateTime(2027, 1, 1, 10));
    expect(find.textContaining('Tam olarak'), findsNothing);
    expect(find.text('Bugün'), findsWidgets);
  });

  testWidgets('adds up the days off of a year', (tester) async {
    await open(tester);
    await tester.tapOn(find.text('2027'));

    // 1 Ocak, 23 Nisan, 1 and 19 Mayıs (the latter inside Kurban Bayramı),
    // 15 Temmuz, 30 Ağustos, 28 Ekim (half) and 29 Ekim, 3.5 days of Ramazan
    // and 4.5 days of Kurban Bayramı.
    expect(find.text('2027 yılında 14,5 gün resmî tatil var.'), findsOneWidget);
    expect(find.text('2 gün izinle 9 gün'), findsOneWidget);
    expect(find.text('Kurban Bayramı ve 19 Mayıs'), findsOneWidget);
    expect(find.text('İzin günleri: 20 ve 21 Mayıs'), findsOneWidget);
    expect(find.byType(PlanStrip), findsNWidgets(7));
  });

  testWidgets('plans ahead once the year has no break left', (tester) async {
    await open(tester);

    expect(find.byType(PlanStrip), findsNWidgets(7));
    expect(find.text('2027 yılında 14,5 gün resmî tatil var.'), findsOneWidget);
  });

  testWidgets('hides the breaks that are over', (tester) async {
    await open(tester, now: DateTime(2027, 6, 1, 12));
    expect(find.byType(PlanStrip), findsNWidgets(3));
  });

  testWidgets('lists the kind of day asked for', (tester) async {
    await open(tester, size: const Size(1400, 6000));
    await tester.tapOn(find.text('2027'));
    await tester.tapOn(find.text('Resmî tatiller'));
    expect(listed(tester), contains('Ramazan Bayramı Arefesi'));
    expect(listed(tester), isNot(contains('Miraç Kandili')));

    await tester.tapOn(find.text('Özel ve anma'));
    expect(
      listed(tester),
      equals([
        'Dünya Kadınlar Günü',
        '18 Mart Çanakkale Zaferi ve Şehitleri Anma Günü',
        'Nevruz Bayramı',
        'Anneler Günü',
        'Babalar Günü',
        '10 Kasım Atatürk’ü Anma Günü',
        '24 Kasım Öğretmenler Günü',
      ]),
    );
  });

  testWidgets('an empty list shows a way back', (tester) async {
    await open(tester);
    await tester.tapOn(find.text('Kişisel'));
    expect(find.text('Henüz kişisel bir gün eklemedin.'), findsOneWidget);

    await tester.tapOn(find.text('Tüm günleri göster'));
    expect(find.byType(DayRow), findsWidgets);
  });

  testWidgets('a day in the list opens its leaf', (tester) async {
    await open(tester, size: phone);
    await tester.tapOn(inside(DayRow, find.text('Berat Kandili')).first);

    expect(find.byType(DayDetailScreen), findsOneWidget);
    expect(inside(DayLeaf, find.text('Berat Kandili')), findsOneWidget);
  });
}
