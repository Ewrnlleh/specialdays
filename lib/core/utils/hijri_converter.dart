import 'dart:math' as math;

class HijriDate {
  final int day;
  final int month;
  final int year;

  const HijriDate({
    required this.day,
    required this.month,
    required this.year,
  });

  static const List<String> turkishMonthNames = [
    'Muharrem',
    'Safer',
    'Rebiülevvel',
    'Rebiülahir',
    'Cemaziyelevvel',
    'Cemaziyelahir',
    'Recep',
    'Şaban',
    'Ramazan',
    'Şevval',
    'Zilkade',
    'Zilhicce',
  ];

  String get monthName => turkishMonthNames[(month - 1).clamp(0, 11)];

  String format() => '$day $monthName $year';
}

/// The Hijri calendar Diyanet prints, worked out from the new moon.
///
/// A month starts the day after the new moon when the Moon passes the Sun
/// before noon (UTC), and one day later when it passes in the afternoon. This
/// reproduces all 38 month starts Diyanet published for 2025-2027; arithmetic
/// ("tabular") calendars are a day off on about half of all dates.
class HijriConverter {
  /// Latest hour (UTC) of a new moon that still starts the month on the next
  /// day. Diyanet's lists put the limit between 11:52 (17 April 2026, next
  /// day) and 12:01 (17 February 2026, two days later).
  static const double _latestHourForNextDay = 11.95;

  static const double _synodicMonth = 29.530588861;

  /// Lunation 0 is the new moon of 6 January 2000, which began Şevval 1420.
  static const int _monthIndexOfLunationZero = 1420 * 12 + 9;

  static HijriDate fromGregorian(DateTime date) {
    final day = DateTime.utc(date.year, date.month, date.day);
    final lunation = _lunationAt(day);
    final monthIndex = _monthIndexOfLunationZero + lunation;
    return HijriDate(
      day: day.difference(_monthStart(lunation)).inDays + 1,
      month: monthIndex % 12 + 1,
      year: monthIndex ~/ 12,
    );
  }

  /// The Ramadan that starts in Gregorian [year]; the first one in the rare
  /// years that see two.
  static ({DateTime start, int days}) ramadanOf(int year) {
    var lunation = _lunationAt(DateTime.utc(year));
    while (_monthStart(lunation).year < year ||
        (_monthIndexOfLunationZero + lunation) % 12 != 8) {
      lunation++;
    }
    final start = _monthStart(lunation);
    return (
      start: DateTime(start.year, start.month, start.day),
      days: _monthStart(lunation + 1).difference(start).inDays,
    );
  }

  static int _lunationAt(DateTime day) {
    final daysSinceZero = day.difference(DateTime.utc(2000, 1, 6)).inDays;
    var lunation = (daysSinceZero / _synodicMonth).floor();
    while (_monthStart(lunation).isAfter(day)) {
      lunation--;
    }
    while (!_monthStart(lunation + 1).isAfter(day)) {
      lunation++;
    }
    return lunation;
  }

  static DateTime _monthStart(int lunation) {
    final newMoon = _newMoon(lunation);
    final hour = newMoon.hour + newMoon.minute / 60;
    return DateTime.utc(
      newMoon.year,
      newMoon.month,
      newMoon.day + (hour < _latestHourForNextDay ? 1 : 2),
    );
  }

  /// Largest periodic terms of a new moon (Meeus, Astronomical Algorithms,
  /// ch. 49): days, power of the eccentricity factor, then the multiples of
  /// the Sun's anomaly, the Moon's anomaly and the Moon's argument of
  /// latitude. The terms left out add up to less than a minute.
  static const List<(double, int, int, int, int)> _newMoonTerms = [
    (-0.40720, 0, 0, 1, 0),
    (0.17241, 1, 1, 0, 0),
    (0.01608, 0, 0, 2, 0),
    (0.01039, 0, 0, 0, 2),
    (0.00739, 1, -1, 1, 0),
    (-0.00514, 1, 1, 1, 0),
    (0.00208, 2, 2, 0, 0),
    (-0.00111, 0, 0, 1, -2),
    (-0.00057, 0, 0, 1, 2),
    (0.00056, 1, 1, 2, 0),
    (-0.00042, 0, 0, 3, 0),
    (0.00042, 1, 1, 0, 2),
    (0.00038, 1, 1, 0, -2),
    (-0.00024, 1, -1, 2, 0),
  ];

  static DateTime _newMoon(int lunation) {
    final k = lunation.toDouble();
    final t = k / 1236.85;
    final t2 = t * t;

    final eccentricity = 1 - 0.002516 * t - 0.0000074 * t2;
    final sun = 2.5534 + 29.10535670 * k - 0.0000014 * t2;
    final moon = 201.5643 + 385.81693528 * k + 0.0107582 * t2;
    final latitude = 160.7108 + 390.67050284 * k - 0.0016118 * t2;

    var julianDay = 2451550.09766 + _synodicMonth * k + 0.00015437 * t2;
    for (final (days, power, m, mPrime, f) in _newMoonTerms) {
      final degrees = m * sun + mPrime * moon + f * latitude;
      julianDay += days *
          math.pow(eccentricity, power) *
          math.sin(degrees * math.pi / 180);
    }

    // The series runs on dynamical time, about 70 seconds ahead of UTC.
    const unixEpoch = 2440587.5;
    final seconds = (julianDay - unixEpoch) * 86400 - 70;
    return DateTime.fromMillisecondsSinceEpoch(
      (seconds * 1000).round(),
      isUtc: true,
    );
  }
}
