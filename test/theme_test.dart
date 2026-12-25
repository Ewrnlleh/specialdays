import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:specialdays/core/theme/app_theme.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  // WCAG 2.2 AA: 4.5:1 for text, 3:1 for shapes that carry meaning.
  for (final (name, c) in [
    ('light', CalendarColors.light),
    ('dark', CalendarColors.dark),
  ]) {
    test('text is readable on every surface in the $name theme', () {
      final pairs = {
        'on wall': (c.onWall, c.wall),
        'soft on wall': (c.onWallSoft, c.wall),
        'on bar': (c.onWall, c.wallDeep),
        'soft on bar': (c.onWallSoft, c.wallDeep),
        'on holiday': (c.onHoliday, c.holiday),
        'on accent': (c.onAccent, c.accent),
        for (final (surface, paper) in [
          ('paper', c.paper),
          ('tint', c.paperTint),
        ]) ...{
          'ink on $surface': (c.ink, paper),
          'soft ink on $surface': (c.inkSoft, paper),
          'holiday on $surface': (c.holidayText, paper),
          'religious on $surface': (c.religious, paper),
          'cultural on $surface': (c.cultural, paper),
          'personal on $surface': (c.personal, paper),
          'accent on $surface': (c.accent, paper),
        },
      };
      for (final MapEntry(:key, :value) in pairs.entries) {
        expect(
          _contrast(value.$1, value.$2),
          greaterThanOrEqualTo(4.5),
          reason: key,
        );
      }
      expect(_contrast(c.holiday, c.paper), greaterThanOrEqualTo(3));
    });
  }
}
