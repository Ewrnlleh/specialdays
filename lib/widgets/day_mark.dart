import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/special_day.dart';

/// The sign for a kind of day, the same in the grid, the lists and the legend:
/// a red tile for a day off, its lower half for a half day, and a bar in the
/// kind's own colour for the rest. The shape alone tells a day off apart.
class DayMark extends StatelessWidget {
  final DayCategory category;
  final HolidayDuration duration;
  final double size;

  const DayMark({
    super.key,
    required this.category,
    this.duration = HolidayDuration.none,
    this.size = 16,
  });

  DayMark.of(SpecialDay day, {super.key, this.size = 16})
      : category = day.category,
        duration = day.holidayDuration;

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    return SizedBox.square(
      dimension: size,
      child: switch (duration) {
        HolidayDuration.fullDay => ColoredBox(color: c.holiday),
        HolidayDuration.halfDay => DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: c.holiday, width: 1.5),
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: 0.5,
                widthFactor: 1,
                child: ColoredBox(color: c.holiday),
              ),
            ),
          ),
        HolidayDuration.none => Center(
            child: SizedBox(
              width: size,
              height: size * 0.3,
              child: ColoredBox(color: c.ofCategory(category)),
            ),
          ),
      },
    );
  }
}

/// What the signs in the month mean.
class DayLegend extends StatelessWidget {
  const DayLegend({super.key});

  static const List<(DayCategory, HolidayDuration, String)> _entries = [
    (DayCategory.publicHoliday, HolidayDuration.fullDay, 'Resmî tatil'),
    (DayCategory.publicHoliday, HolidayDuration.halfDay, 'Yarım gün tatil'),
    (DayCategory.religious, HolidayDuration.none, 'Dinî gün'),
    (DayCategory.cultural, HolidayDuration.none, 'Özel ve anma'),
    (DayCategory.personal, HolidayDuration.none, 'Kişisel'),
  ];

  @override
  Widget build(BuildContext context) {
    final style = AppType.label(17, color: CalendarColors.of(context).ink);
    return Wrap(
      spacing: 18,
      runSpacing: 8,
      children: [
        for (final (category, duration, label) in _entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DayMark(category: category, duration: duration, size: 14),
              const SizedBox(width: 7),
              Text(label, style: style),
            ],
          ),
      ],
    );
  }
}
