import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/day_labels.dart';
import '../models/special_day.dart';
import 'date_tile.dart';
import 'pressable.dart';

/// One special day in a list: its date as printed in the month, its name, and
/// how far away it is.
class DayRow extends StatelessWidget {
  final SpecialDay day;
  final DateTime today;
  final VoidCallback onTap;

  /// Lists that span months say the month here; a list under a month heading
  /// says the weekday.
  final bool showMonth;

  const DayRow({
    super.key,
    required this.day,
    required this.today,
    required this.onTap,
    this.showMonth = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final date = day.date;
    final weekday = TurkishDateFormatter.weekdayName(date);
    final when = showMonth
        ? '${TurkishDateFormatter.monthAndYear(date)}, $weekday'
        : weekday;
    final distance = Text(
      TurkishDateFormatter.relativeDayLabel(date, reference: today),
      style: AppType.label(17, color: c.inkSoft),
    );
    // Large text needs the whole width for the name.
    final beside = MediaQuery.textScalerOf(context).scale(10) < 13;

    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            DateTile(
              day: date.day,
              width: 46,
              duration: day.holidayDuration,
              bars: [
                if (!day.isOfficialHoliday) c.ofCategory(day.category),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day.title,
                    style: AppType.label(21, color: c.ink, strong: true),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$when, ${_lowerFirst(day.kindLabel)}',
                    style: AppType.label(17, color: c.inkSoft),
                  ),
                  if (!beside) distance,
                ],
              ),
            ),
            if (beside) ...[const SizedBox(width: 10), distance],
          ],
        ),
      ),
    );
  }

  static String _lowerFirst(String text) =>
      '${text[0].toLowerCase()}${text.substring(1)}';
}
