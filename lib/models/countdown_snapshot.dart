import '../core/utils/date_formatter.dart';
import 'special_day.dart';

class CountdownSnapshot {
  final SpecialDay targetDay;
  final int days;
  final int hours;
  final int minutes;
  final int seconds;
  final bool isToday;
  final bool isPast;

  const CountdownSnapshot({
    required this.targetDay,
    required this.days,
    required this.hours,
    required this.minutes,
    required this.seconds,
    required this.isToday,
    required this.isPast,
  });

  factory CountdownSnapshot.calculate({
    required SpecialDay targetDay,
    required DateTime now,
  }) {
    final todayStart = TurkishDateFormatter.dateOnly(now);
    final eventStart = targetDay.normalizedDate;

    if (todayStart == eventStart) {
      return CountdownSnapshot(
        targetDay: targetDay,
        days: 0,
        hours: 0,
        minutes: 0,
        seconds: 0,
        isToday: true,
        isPast: false,
      );
    }

    final diff = eventStart.difference(now);
    if (diff.isNegative) {
      return CountdownSnapshot(
        targetDay: targetDay,
        days: 0,
        hours: 0,
        minutes: 0,
        seconds: 0,
        isToday: false,
        isPast: true,
      );
    }

    final days = diff.inDays;
    final hours = diff.inHours.remainder(24);
    final minutes = diff.inMinutes.remainder(60);
    final seconds = diff.inSeconds.remainder(60);

    return CountdownSnapshot(
      targetDay: targetDay,
      days: days,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
      isToday: false,
      isPast: false,
    );
  }
}
