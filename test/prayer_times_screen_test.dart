import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/site.dart';

/// [hour] and [minute] on [day] in Türkiye, wherever the tests run.
DateTime inTurkey(int year, int month, int day, int hour, int minute) =>
    DateTime.utc(year, month, day, hour - 3, minute).toLocal();

void main() {
  setUpAll(loadSiteFonts);

  Future<void> open(WidgetTester tester,
      {Size size = desktop, DateTime? now}) async {
    await pumpSite(tester, size: size, now: now);
    await tester.tapOn(find.text('Namaz vakitleri'));
  }

  testWidgets('says how long it is to the next prayer', (tester) async {
    // Diyanet, İstanbul, 24 December 2026: İkindi 15:27.
    await open(tester, now: inTurkey(2026, 12, 24, 14, 15));
    expect(find.text('İkindi’ye 1 saat 12 dakika'), findsOneWidget);
  });

  testWidgets('counts on to the next morning after Yatsı', (tester) async {
    // Diyanet, İstanbul, 25 December 2026: İmsak 06:48.
    await open(tester, now: inTurkey(2026, 12, 24, 22, 48));
    expect(find.text('İmsak’a 8 saat'), findsOneWidget);
  });

  testWidgets('finds a province by its plate', (tester) async {
    await open(tester);
    await tester.tapOn(find.text('İstanbul'));
    await tester.submitText('61');

    expect(find.text('Trabzon'), findsOneWidget);
    expect(find.text('İstanbul'), findsNothing);
  });

  testWidgets('shows the times of another day', (tester) async {
    await open(tester);
    await tester.tapOn(find.byTooltip('Sonraki gün'));
    expect(find.text('23 Aralık 2026, Çarşamba'), findsOneWidget);

    await tester.tapOn(find.text('Bugüne dön'));
    expect(find.text('22 Aralık 2026, Salı'), findsOneWidget);
  });

  for (final width in [320.0, 360.0]) {
    testWidgets('names of the prayers are whole at $width px', (tester) async {
      await open(tester, size: Size(width, 740));

      for (final name in [
        'İmsak',
        'Güneş',
        'Öğle',
        'İkindi',
        'Akşam',
        'Yatsı'
      ]) {
        final texts = find.text(name);
        expect(texts, findsWidgets, reason: name);
        for (final element in texts.evaluate()) {
          final text = element.renderObject! as RenderParagraph;
          expect(
            text.size.width,
            greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity)),
            reason: name,
          );
        }
      }
    });
  }

  testWidgets('has the whole Ramadan of a year', (tester) async {
    await open(tester, size: const Size(360, 740));

    // Diyanet: Ramazan 2027 is 8 February - 8 March.
    expect(find.text('Ramazan 2027 imsakiyesi'), findsOneWidget);
    expect(find.textContaining('8 Şubat – 8 Mart'), findsOneWidget);
    expect(find.text('8 Mart Pzt'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SingleChildScrollView &&
            widget.scrollDirection == Axis.horizontal,
      ),
      findsNothing,
    );

    await tester.tapOn(find.text('2026'));
    // Diyanet: Ramazan 2026 is 19 February - 19 March.
    expect(find.textContaining('19 Şubat – 19 Mart'), findsOneWidget);
  });
}
