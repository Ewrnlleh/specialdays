import '../../models/special_day.dart';
import 'date_formatter.dart';
import 'turkish_text.dart';

enum PlanDayKind {
  weekend,
  holiday,

  /// Half-day holiday that opens the break: work in the morning, off from 13.00.
  halfHoliday,
  leave,

  /// Half-day holiday inside the break: the morning takes half a day of leave.
  halfLeave,
}

/// One unbroken stretch of days off around official holidays.
class LeaveOpportunity {
  final String title;
  final List<({DateTime date, PlanDayKind kind})> days;

  const LeaveOpportunity({required this.title, required this.days});

  DateTime get startDate => days.first.date;
  DateTime get endDate => days.last.date;

  double get requiredLeaveDays => days.fold(
        0,
        (sum, day) =>
            sum +
            switch (day.kind) {
              PlanDayKind.leave => 1,
              PlanDayKind.halfLeave => 0.5,
              _ => 0,
            },
      );

  double get totalVacationDays => days.fold(
        0,
        (sum, day) => sum + (day.kind == PlanDayKind.halfHoliday ? 0.5 : 1),
      );

  /// The dates to ask leave for, half days included.
  List<DateTime> get leaveDates => [
        for (final day in days)
          if (day.kind == PlanDayKind.leave ||
              day.kind == PlanDayKind.halfLeave)
            day.date,
      ];

  bool contains(DateTime date) =>
      !date.isBefore(startDate) && !date.isAfter(endDate);

  /// "2 gün izinle 9 gün"
  String get headline {
    final total = TurkishDateFormatter.formatDayCount(totalVacationDays);
    if (requiredLeaveDays == 0) return 'İzinsiz $total gün';
    final leave = TurkishDateFormatter.formatDayCount(requiredLeaveDays);
    return '$leave gün izinle $total gün';
  }

  /// "15–23 Mayıs" or "28 Ekim – 1 Kasım"
  String get dateRange => startDate.month == endDate.month
      ? '${startDate.day}–${_dayAndMonth(endDate)}'
      : '${_dayAndMonth(startDate)} – ${_dayAndMonth(endDate)}';

  /// "20 ve 21 Mayıs"; a half day is asked for as "8 Mart sabahı".
  String get leaveDatesLabel {
    final leave = days.where(
      (day) =>
          day.kind == PlanDayKind.leave || day.kind == PlanDayKind.halfLeave,
    );
    if (leave.isEmpty) return '';
    final shareMonth = leave.every(
      (day) =>
          day.kind == PlanDayKind.leave &&
          day.date.month == leave.first.date.month,
    );
    if (shareMonth) {
      final numbers = joinWithAnd([for (final d in leave) '${d.date.day}']);
      return '$numbers ${TurkishDateFormatter.monthName(leave.first.date.month)}';
    }
    return joinWithAnd([
      for (final day in leave)
        day.kind == PlanDayKind.halfLeave
            ? '${_dayAndMonth(day.date)} sabahı'
            : _dayAndMonth(day.date),
    ]);
  }

  static String _dayAndMonth(DateTime date) =>
      '${date.day} ${TurkishDateFormatter.monthName(date.month)}';
}

/// Finds the long breaks that official holidays make possible with no more
/// than [maxLeaveDays] of annual leave each.
class LeavePlanner {
  static const double maxLeaveDays = 2.5;
  static const double _shortestBreak = 3;

  /// No break needs to reach further than this from its holidays: that is a
  /// weekend, a working week and the next weekend.
  static const int _reach = 9;

  /// The breaks around the holidays of [year], in date order.
  static List<LeaveOpportunity> buildOpportunitiesForYear({
    required List<SpecialDay> allDays,
    required int year,
  }) {
    final holidays = _officialByDate(allDays);
    final plans = <DateTime, LeaveOpportunity>{};
    for (final run in _holidayRuns(holidays)) {
      if (run.first.year != year) continue;
      final plan = _bestPlan(run, holidays);
      // Two holidays can lead to the same break; it is listed once.
      if (plan != null) plans.putIfAbsent(plan.startDate, () => plan);
    }
    return plans.values.toList(growable: false);
  }

  /// The break that [date] is part of, if there is one.
  static LeaveOpportunity? opportunityAround({
    required List<SpecialDay> allDays,
    required DateTime date,
  }) {
    final day = TurkishDateFormatter.dateOnly(date);
    for (final year in [day.year, day.year + 1]) {
      final plans = buildOpportunitiesForYear(allDays: allDays, year: year);
      for (final plan in plans) {
        if (plan.contains(day)) return plan;
      }
    }
    return null;
  }

  /// Official days off in [year]. Holidays on the same date count once.
  static double officialDaysOff(List<SpecialDay> days, int year) =>
      _officialByDate(days)
          .entries
          .where((entry) => entry.key.year == year)
          .fold(0, (sum, entry) => sum + _longest(entry.value).dayCount);

  static Map<DateTime, List<SpecialDay>> _officialByDate(
    List<SpecialDay> days,
  ) {
    final byDate = <DateTime, List<SpecialDay>>{};
    for (final day in days) {
      if (!day.holidayDuration.isOfficial) continue;
      (byDate[day.normalizedDate] ??= []).add(day);
    }
    return byDate;
  }

  static HolidayDuration _longest(List<SpecialDay> days) => days
      .map((day) => day.holidayDuration)
      .reduce((a, b) => a.dayCount >= b.dayCount ? a : b);

  /// First and last date of every group of holidays with no working day in
  /// between.
  static List<({DateTime first, DateTime last})> _holidayRuns(
    Map<DateTime, List<SpecialDay>> holidays,
  ) {
    final runs = <({DateTime first, DateTime last})>[];
    for (final date in holidays.keys.toList()..sort()) {
      if (runs.isNotEmpty && _isFreeBetween(runs.last.last, date, holidays)) {
        runs.last = (first: runs.last.first, last: date);
      } else {
        runs.add((first: date, last: date));
      }
    }
    return runs;
  }

  static bool _isFreeBetween(
    DateTime from,
    DateTime to,
    Map<DateTime, List<SpecialDay>> holidays,
  ) {
    for (var date = _shift(from, 1);
        date.isBefore(to);
        date = _shift(date, 1)) {
      if (!_isWeekend(date) && !holidays.containsKey(date)) return false;
    }
    return true;
  }

  /// The break with the most days gained per day of leave: the largest
  /// difference between the two, then the least leave, then the later one.
  static LeaveOpportunity? _bestPlan(
    ({DateTime first, DateTime last}) run,
    Map<DateTime, List<SpecialDay>> holidays,
  ) {
    ({
      double gain,
      double leave,
      List<({DateTime date, PlanDayKind kind})> days
    })? best;
    for (var before = _reach; before >= 0; before--) {
      for (var after = 0; after <= _reach; after++) {
        final days = _daysOff(
          _shift(run.first, -before),
          _shift(run.last, after),
          holidays,
        );
        if (days.first.kind == PlanDayKind.leave ||
            days.last.kind == PlanDayKind.leave) {
          continue;
        }
        final plan = LeaveOpportunity(title: '', days: days);
        final leave = plan.requiredLeaveDays;
        if (leave > maxLeaveDays) continue;
        final gain = plan.totalVacationDays - leave;
        if (best == null ||
            gain > best.gain ||
            (gain == best.gain && leave <= best.leave)) {
          best = (gain: gain, leave: leave, days: days);
        }
      }
    }
    if (best == null || best.gain + best.leave < _shortestBreak) return null;
    return LeaveOpportunity(
      title: _titleFor(best.days, holidays),
      days: best.days,
    );
  }

  static List<({DateTime date, PlanDayKind kind})> _daysOff(
    DateTime start,
    DateTime end,
    Map<DateTime, List<SpecialDay>> holidays,
  ) {
    final days = <({DateTime date, PlanDayKind kind})>[];
    for (var date = start; !date.isAfter(end); date = _shift(date, 1)) {
      final official = holidays[date];
      final PlanDayKind kind;
      if (official != null && _longest(official) == HolidayDuration.fullDay) {
        kind = PlanDayKind.holiday;
      } else if (_isWeekend(date)) {
        kind = PlanDayKind.weekend;
      } else if (official != null) {
        kind = days.isEmpty ? PlanDayKind.halfHoliday : PlanDayKind.halfLeave;
      } else {
        kind = PlanDayKind.leave;
      }
      days.add((date: date, kind: kind));
    }
    return days;
  }

  /// "Kurban Bayramı ve 19 Mayıs": every holiday of the break, once.
  static String _titleFor(
    List<({DateTime date, PlanDayKind kind})> days,
    Map<DateTime, List<SpecialDay>> holidays,
  ) {
    final names = <String>{
      for (final day in days)
        for (final holiday in holidays[day.date] ?? const <SpecialDay>[])
          if (holiday.holidayDuration == HolidayDuration.fullDay)
            _shortName(holiday),
    };
    return joinWithAnd(names.toList());
  }

  /// "23 Nisan" for a holiday named after its date, otherwise the title
  /// without "(1. Gün)".
  static String _shortName(SpecialDay holiday) {
    final date = '${holiday.date.day} '
        '${TurkishDateFormatter.monthName(holiday.date.month)}';
    if (holiday.title.startsWith('$date ')) return date;
    return holiday.title.replaceFirst(RegExp(r' \(.*\)$'), '');
  }

  static bool _isWeekend(DateTime date) => date.weekday >= DateTime.saturday;

  static DateTime _shift(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);
}
