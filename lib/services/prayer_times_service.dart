import 'dart:math' as math;
import '../core/utils/hijri_converter.dart';
import '../models/prayer_times.dart';

/// Offline prayer times that follow Diyanet's published timetable: Fajr at
/// 18 degrees, Isha at 17 degrees, and Diyanet's safety margins (temkin) of
/// 7, 5, 4 and 7 minutes for sunrise, noon, afternoon and sunset. İmsak and
/// Yatsı carry no margin.
class PrayerTimesService {
  /// Shift, in hours, that brings all six times closest to the published
  /// minutes; about 3.6 seconds. Measured over 20 provinces and 373 days.
  static const double _calibration = 0.06 / 60.0;

  DailyPrayerTimes calculateForDate({
    required TurkishCity city,
    required DateTime date,
    double timeZoneHours = 3.0,
  }) {
    final cleanDate = DateTime(date.year, date.month, date.day);
    final jd = _julianDay(cleanDate.year, cleanDate.month, cleanDate.day);
    final d = jd - 2451545.0;

    final g = _degToRad(_normalizeDeg(357.529 + 0.98560028 * d));
    final q = _normalizeDeg(280.459 + 0.98564736 * d);
    final l = _degToRad(
      _normalizeDeg(q + 1.915 * math.sin(g) + 0.020 * math.sin(2 * g)),
    );
    final e = _degToRad(23.439 - 0.00000036 * d);

    final decl = math.asin(math.sin(e) * math.sin(l));
    final raDeg = _normalizeDeg(
      _radToDeg(math.atan2(math.cos(e) * math.sin(l), math.cos(l))),
    );
    final raHours = raDeg / 15.0;

    double eqt = (q / 15.0) - raHours;
    if (eqt > 12.0) eqt -= 24.0;
    if (eqt < -12.0) eqt += 24.0;

    final latRad = _degToRad(city.latitude);
    final transit =
        12.0 + timeZoneHours - (city.longitude / 15.0) - eqt + _calibration;

    double hourAngle(double altitudeDeg) {
      final altRad = _degToRad(altitudeDeg);
      final num = math.sin(altRad) - math.sin(latRad) * math.sin(decl);
      final den = math.cos(latRad) * math.cos(decl);
      final cosH = (num / den).clamp(-1.0, 1.0);
      return _radToDeg(math.acos(cosH)) / 15.0;
    }

    final asrAltDeg = _radToDeg(
      math.atan(1.0 / (1.0 + math.tan((latRad - decl).abs()))),
    );

    final imsakHours = transit - hourAngle(-18.0);
    final gunesHours = transit - hourAngle(-0.833) - (7.0 / 60.0);
    final ogleHours = transit + (5.0 / 60.0);
    final ikindiHours = transit + hourAngle(asrAltDeg) + (4.0 / 60.0);
    final aksamHours = transit + hourAngle(-0.833) + (7.0 / 60.0);
    final yatsiHours = transit + hourAngle(-17.0);

    return DailyPrayerTimes(
      date: cleanDate,
      city: city,
      imsak: _hoursToDateTime(cleanDate, imsakHours),
      gunes: _hoursToDateTime(cleanDate, gunesHours),
      ogle: _hoursToDateTime(cleanDate, ogleHours),
      ikindi: _hoursToDateTime(cleanDate, ikindiHours),
      aksam: _hoursToDateTime(cleanDate, aksamHours),
      yatsi: _hoursToDateTime(cleanDate, yatsiHours),
    );
  }

  /// The first prayer time after [now], a wall-clock time in Türkiye (see
  /// `TurkeyTime`). After Yatsı that is the next morning's İmsak.
  ({String label, DateTime time}) nextPrayer({
    required TurkishCity city,
    required DateTime now,
  }) {
    final today = calculateForDate(city: city, date: now);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return today.nextPrayerAfter(now) ??
        (
          label: 'İmsak',
          time: calculateForDate(city: city, date: tomorrow).imsak,
        );
  }

  /// Prayer times for each day of the Ramadan that starts in [year].
  List<DailyPrayerTimes> buildRamadanImsakiye({
    required TurkishCity city,
    required int year,
  }) {
    final (:start, :days) = HijriConverter.ramadanOf(year);
    return List.generate(
      days,
      (index) => calculateForDate(
        city: city,
        date: DateTime(start.year, start.month, start.day + index),
      ),
    );
  }

  DateTime _hoursToDateTime(DateTime baseDate, double fractionalHours) {
    final totalMinutes = (fractionalHours * 60.0).round();
    final hours = (totalMinutes ~/ 60).clamp(0, 23);
    final minutes = (totalMinutes % 60).clamp(0, 59);
    return DateTime.utc(
      baseDate.year,
      baseDate.month,
      baseDate.day,
      hours,
      minutes,
    );
  }

  double _julianDay(int year, int month, int day) {
    int y = year;
    int m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  double _normalizeDeg(double deg) {
    final mod = deg % 360.0;
    return mod < 0 ? mod + 360.0 : mod;
  }

  double _degToRad(double deg) => deg * math.pi / 180.0;
  double _radToDeg(double rad) => rad * 180.0 / math.pi;
}
