import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../providers/special_days_providers.dart';
import '../widgets/day_leaf.dart';
import '../widgets/day_row.dart';
import '../widgets/leaf.dart';
import '../widgets/month_sheet.dart';
import '../widgets/wall_page.dart';
import 'day_detail_screen.dart';

/// Today's leaf and the month it belongs to: side by side when there is room,
/// else one above the other.
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  /// Window width from which leaf and month hang side by side.
  static const double sideBySideWidth = 1000;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedCalendarDateProvider);
    final sideBySide = MediaQuery.sizeOf(context).width >= sideBySideWidth;

    return LayoutBuilder(
      builder: (context, box) => WallPage(
        name: 'calendar',
        children: sideBySide
            ? [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: box.maxWidth < 1200 ? 330 : 372,
                      child: FocusTraversalGroup(
                        child: LeafPad(
                          leafKey: selected,
                          child: DayLeaf(
                            date: selected,
                            numeralSize: box.maxWidth < 1200 ? 230 : 270,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 28),
                    Expanded(
                      child: FocusTraversalGroup(
                        child: MonthSheet(fitHeight: box.maxHeight - 38),
                      ),
                    ),
                  ],
                ),
              ]
            : [
                LeafPad(
                  leafKey: selected,
                  child: CompactLeaf(
                    date: selected,
                    onOpen: () => openDay(context, selected),
                  ),
                ),
                const SizedBox(height: 14),
                const MonthSheet(),
                const SizedBox(height: 14),
                const _DaysOfMonth(),
              ],
      ),
    );
  }
}

/// The special days of the month by name, for screens on which the month
/// itself only has room for signs.
class _DaysOfMonth extends ConsumerWidget {
  const _DaysOfMonth();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(focusedMonthProvider);
    final all = ref.watch(visibleSpecialDaysProvider).valueOrNull ?? const [];
    final days = [
      for (final day in all)
        if (day.date.year == month.year && day.date.month == month.month) day,
    ];
    if (days.isEmpty) return const SizedBox.shrink();

    final c = CalendarColors.of(context);
    final today = ref.watch(todayDateProvider);
    return ColoredBox(
      color: c.paper,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${TurkishDateFormatter.monthName(month.month)} ayının '
                'özel günleri',
                style: AppType.heading(26, color: c.ink),
              ),
            ),
            for (final day in days)
              DayRow(
                day: day,
                today: today,
                onTap: () {
                  ref.showDate(day.date);
                  openDay(context, day.normalizedDate);
                },
              ),
          ],
        ),
      ),
    );
  }
}
