import 'dart:math' as math;
import '../models/prayer_times.dart';

/// Offline astronomical prayer times calculator calibrated to
/// Diyanet İşleri Başkanlığı solar parameters (Fajr 18°, Isha 17° + temkin).
class PrayerTimesService {
  static final Map<int, ({DateTime start, int days})> ramadanRanges = {
    2025: (start: DateTime(2025, 3, 1), days: 29),
    2026: (start: DateTime(2026, 2, 19), days: 29),
    2027: (start: DateTime(2027, 2, 8), days: 29),
    2028: (start: DateTime(2028, 1, 28), days: 29),
    2029: (start: DateTime(2029, 1, 16), days: 30),
    2030: (start: DateTime(2030, 1, 5), days: 30),
  };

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
    final transit = 12.0 + timeZoneHours - (city.longitude / 15.0) - eqt;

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

    final imsakHours = transit - hourAngle(-18.0) - (2.0 / 60.0);
    final gunesHours = transit - hourAngle(-0.833) - (7.0 / 60.0);
    final ogleHours = transit + (5.0 / 60.0);
    final ikindiHours = transit + hourAngle(asrAltDeg) + (4.0 / 60.0);
    final aksamHours = transit + hourAngle(-0.833) + (7.0 / 60.0);
    final yatsiHours = transit + hourAngle(-17.0) + (2.0 / 60.0);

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

  List<DailyPrayerTimes> buildRamadanImsakiye({
    required TurkishCity city,
    required int year,
    DateTime? ramadanStartOverride,
    int? daysOverride,
  }) {
    final info = ramadanStartOverride != null
        ? (start: ramadanStartOverride, days: daysOverride ?? 29)
        : (ramadanRanges[year] ?? _approximateRamadanForYear(year));
    return List.generate(info.days, (index) {
      final d = DateTime(
        info.start.year,
        info.start.month,
        info.start.day + index,
      );
      return calculateForDate(city: city, date: d);
    });
  }

  ({DateTime start, int days}) _approximateRamadanForYear(int year) {
    final anchor = ramadanRanges[2030]!;
    final yearDiff = year - 2030;
    final approxStart = anchor.start.subtract(
      Duration(days: (yearDiff * 10.875).round()),
    );
    return (start: approxStart, days: 29);
  }

  DateTime _hoursToDateTime(DateTime baseDate, double fractionalHours) {
    final totalMinutes = (fractionalHours * 60.0).round();
    final hours = (totalMinutes ~/ 60).clamp(0, 23);
    final minutes = (totalMinutes % 60).clamp(0, 59);
    return DateTime(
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
