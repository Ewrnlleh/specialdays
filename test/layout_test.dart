import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/site.dart';

/// A Saturday in August: the longest names a weekday and a month can have.
final DateTime _longNames = DateTime.utc(2026, 8, 29, 11).toLocal();

/// Fails if a word is so long for its place that it goes on in the next line.
void _expectWholeWords(WidgetTester tester) {
  for (final text in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  )) {
    if (text.overflow == TextOverflow.ellipsis) continue;
    expect(
      text.size.width + 0.5,
      greaterThanOrEqualTo(text.getMinIntrinsicWidth(double.infinity)),
      reason: 'A word is broken in “${text.text.toPlainText()}”.',
    );
  }
}

/// Any text or row that does not fit makes Flutter report an error, which
/// fails the test.
void main() {
  setUpAll(loadSiteFonts);

  for (final (width, height) in [
    (320.0, 568.0),
    (360.0, 740.0),
    (600.0, 900.0),
    (768.0, 1024.0),
    (900.0, 700.0),
    (1024.0, 768.0),
    (1280.0, 720.0),
    (1920.0, 1080.0),
  ]) {
    testWidgets('everything fits in $width x $height', (tester) async {
      await pumpSite(tester, size: Size(width, height), now: _longNames);
      _expectWholeWords(tester);
      await tester.tapOn(find.text('Tatiller'));
      await tester.tapOn(find.text('2026'));
      _expectWholeWords(tester);
      await tester.tapOn(find.text('Namaz vakitleri'));
      _expectWholeWords(tester);
    });
  }

  for (final width in [320.0, 412.0, 1280.0]) {
    testWidgets('large text fits at $width px', (tester) async {
      await pumpSite(
        tester,
        size: Size(width, 900),
        now: _longNames,
        textScale: 1.6,
      );
      _expectWholeWords(tester);
      await tester.tapOn(find.text('Tatiller'));
      _expectWholeWords(tester);
      await tester.tapOn(find.text('Namaz vakitleri'));
      _expectWholeWords(tester);
    });
  }
}
