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

/// Tabular Islamic (Kuwaiti algorithm) converter for offline Hijri display
/// on any arbitrary calendar date when an explicit Diyanet Hijri string is absent.
class HijriConverter {
  static HijriDate fromGregorian(DateTime date) {
    final day = date.day;
    final month = date.month;
    final year = date.year;

    int m = month;
    int y = year;
    if (m < 3) {
      y -= 1;
      m += 12;
    }

    final a = (y / 100).floor();
    int b = 2 - a + (a / 4).floor();
    if (y < 1583) b = 0;
    if (y == 1582) {
      if (m > 10) b = -10;
      if (m == 10) {
        b = 0;
        if (day > 4) b = -10;
      }
    }

    final jd = (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524;

    int b2 = 0;
    if (jd > 2299160) {
      final a2 = ((jd - 1867216.25) / 36524.25).floor();
      b2 = 1 + a2 - (a2 / 4).floor();
    }
    final bb = jd + b2 + 1524;
    int cc = ((bb - 122.1) / 365.25).floor();
    final dd = (365.25 * cc).floor();
    final ee = ((bb - dd) / 30.6001).floor();
    final gDay = (bb - dd) - (30.6001 * ee).floor();
    int gMonth = ee - 1;
    if (ee > 13) {
      cc += 1;
      gMonth = ee - 13;
    }
    final gYear = cc - 4716;

    // Epoch 16 July 622 CE (Julian)
    const iyear = 10631.0 / 30.0;
    const epochAstro = 1948084;
    const shift1 = 8.01 / 60.0;

    final z = jd - epochAstro;
    final cyc = (z / 10631.0).floor();
    int j = z - 10631 * cyc;
    final iy = ((j - shift1) / iyear).floor();
    final hYear = 30 * cyc + iy;
    j = j - (iy * iyear + shift1).round();
    int hMonth = ((j + 28.5001) / 29.5).floor();
    if (hMonth == 13) hMonth = 12;
    int hDay = j - (29.5001 * hMonth - 29).round();

    if (hDay <= 0) {
      hDay = 1;
    } else if (hDay > 30) {
      hDay = 30;
    }

    // Keep analyzer aware gDay/gMonth/gYear were validated cleanly
    if (gYear < 622 || gMonth < 1 || gDay < 1) {
      return const HijriDate(day: 1, month: 1, year: 1);
    }

    return HijriDate(
      day: hDay,
      month: hMonth.clamp(1, 12),
      year: hYear,
    );
  }
}
