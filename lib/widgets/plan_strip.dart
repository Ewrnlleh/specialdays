import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/leave_planner.dart';

/// A long break as a row of calendar days: red for holidays, turquoise for the
/// days to take as leave, pale for the weekend. A half day is split across its
/// middle, morning above and afternoon below.
class PlanStrip extends StatelessWidget {
  final LeaveOpportunity plan;

  const PlanStrip({super.key, required this.plan});

  static const double _widestTile = 46;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _widestTile * plan.days.length),
        child: Row(
          children: [
            for (final (:date, :kind) in plan.days)
              Expanded(child: _PlanTile(date: date, kind: kind)),
          ],
        ),
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  final DateTime date;
  final PlanDayKind kind;

  const _PlanTile({required this.date, required this.kind});

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final holiday = (c.holiday, c.onHoliday);
    final leave = (c.accent, c.onAccent);
    final weekend = (c.paperTint, c.ink);
    final (morning, afternoon) = switch (kind) {
      PlanDayKind.holiday => (holiday, holiday),
      PlanDayKind.leave => (leave, leave),
      PlanDayKind.weekend => (weekend, weekend),
      PlanDayKind.halfHoliday => (weekend, holiday),
      PlanDayKind.halfLeave => (leave, holiday),
    };

    return Padding(
      padding: const EdgeInsets.only(right: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _half(
            20,
            morning,
            TurkishDateFormatter.shortWeekdayNames[date.weekday - 1],
            AppType.label(14),
          ),
          _half(28, afternoon, '${date.day}', AppType.label(23, strong: true)),
        ],
      ),
    );
  }

  Widget _half(
    double height,
    (Color, Color) colors,
    String text,
    TextStyle style,
  ) =>
      Container(
        height: height,
        color: colors.$1,
        alignment: Alignment.center,
        child: Text(
          text,
          textScaler: TextScaler.noScaling,
          softWrap: false,
          style: style.copyWith(color: colors.$2),
        ),
      );
}
