import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/day_labels.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import 'date_tile.dart';
import 'day_leaf.dart';
import 'day_mark.dart';
import 'month_picker.dart';
import 'pressable.dart';

/// One month as a printed sheet. It always has six weeks, so that it keeps
/// its size and place from month to month.
class MonthSheet extends ConsumerWidget {
  /// Height the sheet should fill if its rows can do so in good proportion.
  final double? fitHeight;

  const MonthSheet({super.key, this.fitHeight});

  static const int _weeks = 6;

  /// From this width on, days have room for the names of their events.
  static const double _roomyWidth = 600;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final month = ref.watch(focusedMonthProvider);

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: ColoredBox(
        color: c.paper,
        child: LayoutBuilder(
          builder: (context, box) {
            final roomy = box.maxWidth >= _roomyWidth;
            final side = roomy ? 20.0 : 6.0;
            final cellHeight = roomy
                ? (((fitHeight ?? 0) - 190) / _weeks).clamp(92.0, 112.0)
                : ((box.maxWidth - 2 * side) / 7).clamp(44.0, 58.0);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(side, 10, side, 6),
                  child: _MonthHeader(month: month, roomy: roomy),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: side),
                  child: Column(
                    children: [
                      _WeekdayRow(roomy: roomy),
                      _DayGrid(
                        month: month,
                        weeks: _weeks,
                        cellHeight: cellHeight,
                        roomy: roomy,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(roomy ? side : 14, 14, 14, 16),
                  child: const DayLegend(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MonthHeader extends ConsumerWidget {
  final DateTime month;
  final bool roomy;

  const _MonthHeader({required this.month, required this.roomy});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final today = ref.watch(todayDateProvider);
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Pressable(
              onTap: () => MonthPicker.show(context),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: roomy ? 4 : 8,
                  vertical: 6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          TurkishDateFormatter.monthAndYear(month),
                          style: AppType.heading(roomy ? 46 : 33, color: c.ink),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down_rounded,
                      color: c.ink,
                      size: roomy ? 34 : 28,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        TextButton(
          onPressed: () => ref.showDate(today),
          child: const Text('Bugün'),
        ),
        IconButton(
          tooltip: 'Önceki ay',
          onPressed: _turn(ref, -1),
          icon: const Icon(Icons.chevron_left_rounded, size: 30),
        ),
        IconButton(
          tooltip: 'Sonraki ay',
          onPressed: _turn(ref, 1),
          icon: const Icon(Icons.chevron_right_rounded, size: 30),
        ),
      ],
    );
  }

  VoidCallback? _turn(WidgetRef ref, int months) =>
      ref.watch(availableYearsProvider).contains(
                DateTime(month.year, month.month + months).year,
              )
          ? () => ref.showMonth(DateTime(month.year, month.month + months))
          : null;
}

class _WeekdayRow extends StatelessWidget {
  final bool roomy;

  const _WeekdayRow({required this.roomy});

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final names = roomy
        ? TurkishDateFormatter.weekdayNames
        : TurkishDateFormatter.shortWeekdayNames;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final name in names)
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(roomy ? 9 : 0, 4, 0, 7),
                child: Text(
                  name,
                  textAlign: roomy ? TextAlign.left : TextAlign.center,
                  style: AppType.label(17, color: c.inkSoft),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayGrid extends ConsumerWidget {
  final DateTime month;
  final int weeks;
  final double cellHeight;
  final bool roomy;

  const _DayGrid({
    required this.month,
    required this.weeks,
    required this.cellHeight,
    required this.roomy,
  });

  /// In a browser the arrow keys scroll the page; among the days they move
  /// from one to the next.
  static const Map<ShortcutActivator, Intent> _arrows = {
    SingleActivator(LogicalKeyboardKey.arrowLeft):
        DirectionalFocusIntent(TraversalDirection.left),
    SingleActivator(LogicalKeyboardKey.arrowRight):
        DirectionalFocusIntent(TraversalDirection.right),
    SingleActivator(LogicalKeyboardKey.arrowUp):
        DirectionalFocusIntent(TraversalDirection.up),
    SingleActivator(LogicalKeyboardKey.arrowDown):
        DirectionalFocusIntent(TraversalDirection.down),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final events = ref.watch(daysByDateMapProvider);
    final today = ref.watch(todayDateProvider);
    final selected = ref.watch(selectedCalendarDateProvider);
    final years = ref.watch(availableYearsProvider);
    final offset = month.weekday - DateTime.monday;

    return Shortcuts(
      shortcuts: _arrows,
      child: GestureDetector(
        onHorizontalDragEnd: (drag) {
          final speed = drag.primaryVelocity ?? 0;
          if (speed.abs() < 250) return;
          final next = DateTime(month.year, month.month + (speed < 0 ? 1 : -1));
          if (years.contains(next.year)) ref.showMonth(next);
        },
        child: Column(
          children: [
            for (var week = 0; week < weeks; week++)
              Container(
                height: cellHeight,
                decoration: roomy
                    ? BoxDecoration(
                        border: Border(top: BorderSide(color: c.line)),
                      )
                    : null,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var day = 0; day < 7; day++)
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final date = DateTime(
                              month.year,
                              month.month,
                              1 - offset + week * 7 + day,
                            );
                            return _DayCell(
                              key: ValueKey(date),
                              date: date,
                              events: events[date] ?? const [],
                              inMonth: date.month == month.month,
                              isToday: date == today,
                              selected: date == selected,
                              height: cellHeight,
                              roomy: roomy,
                              onTap: years.contains(date.year)
                                  ? () => ref.showDate(date)
                                  : null,
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime date;
  final List<SpecialDay> events;
  final bool inMonth;
  final bool isToday;
  final bool selected;
  final double height;
  final bool roomy;
  final VoidCallback? onTap;

  const _DayCell({
    super.key,
    required this.date,
    required this.events,
    required this.inMonth,
    required this.isToday,
    required this.selected,
    required this.height,
    required this.roomy,
    required this.onTap,
  });

  String get _label => [
        '${date.day} ${TurkishDateFormatter.monthName(date.month)} '
            '${TurkishDateFormatter.weekdayName(date)}',
        for (final day in events) day.title,
        if (_dayOff.isOfficial) _dayOff.label.toLowerCase(),
        if (isToday) 'bugün',
      ].join(', ');

  HolidayDuration get _dayOff => dayOffOn(events);

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final frame = selected ? Border.all(color: c.ink, width: 3) : null;
    // White between frame and red keeps the frame visible on a holiday.
    final gap = selected && roomy && inMonth && _dayOff.isOfficial
        ? Border.all(color: c.paper, width: 5)
        : null;
    return Pressable(
      onTap: onTap,
      label: _label,
      selected: selected,
      borderRadius: BorderRadius.zero,
      child: Container(
        margin: roomy ? const EdgeInsets.only(right: 1) : null,
        color: roomy && date.weekday >= DateTime.saturday ? c.paperTint : null,
        foregroundDecoration: BoxDecoration(border: frame),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(border: gap),
          child: roomy ? _roomy(context, c) : _compact(c),
        ),
      ),
    );
  }

  static const double _numberHeight = 40;
  static const double _nameSize = 17;

  /// The number, and under it the names of the day's events.
  Widget _roomy(BuildContext context, CalendarColors c) {
    final fullDay = inMonth && _dayOff == HolidayDuration.fullDay;
    final halfDay = inMonth && _dayOff == HolidayDuration.halfDay;
    final numberHeight = halfDay ? height / 2 : _numberHeight;
    final lineHeight = MediaQuery.textScalerOf(context).scale(_nameSize) * 1.05;
    final lines =
        ((height - numberHeight - 9) / lineHeight).floor().clamp(1, 3);
    final names = inMonth ? events.take(lines).toList() : const <SpecialDay>[];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: fullDay ? c.holiday : null,
        gradient: halfDay ? halfDayFill(c.paper, c.holiday) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 9, right: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: numberHeight,
              child: Align(
                alignment: Alignment.centerLeft,
                child: inMonth
                    ? DateNumber(
                        day: date.day,
                        size: 28,
                        isToday: isToday,
                        onRed: fullDay,
                        color: fullDay ? c.onHoliday : c.ink,
                      )
                    : _neighbour(c, size: 26),
              ),
            ),
            if (halfDay) const SizedBox(height: 4),
            for (final (index, day) in names.indexed)
              Text(
                day.compactTitle,
                // The first name may use the lines the others leave free.
                maxLines: index == 0 ? lines - names.length + 1 : 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.label(
                  _nameSize,
                  color: fullDay || halfDay ? c.onHoliday : c.textFor(day),
                  strong: true,
                ).copyWith(height: 1.05),
              ),
          ],
        ),
      ),
    );
  }

  /// The date as a tile, with bars for events that are not a day off.
  Widget _compact(CalendarColors c) {
    if (!inMonth) return Center(child: _neighbour(c, size: 24));
    final gap = selected ? 5.0 : 2.0;
    return Padding(
      padding: EdgeInsets.all(gap),
      child: DateTile(
        day: date.day,
        duration: _dayOff,
        height: height - 2 * gap,
        isToday: isToday,
        bars: [
          for (final day in events)
            if (!day.isOfficialHoliday) c.ofCategory(day.category),
        ],
      ),
    );
  }

  /// A day of the month before or after, without its events.
  Widget _neighbour(CalendarColors c, {required double size}) => DateNumber(
        day: date.day,
        size: size,
        faint: true,
        isToday: isToday,
        color: _dayOff == HolidayDuration.fullDay ? c.holidayText : c.inkSoft,
      );
}
