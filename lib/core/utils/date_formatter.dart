import 'package:intl/intl.dart';

class TurkishDateFormatter {
  static const List<String> monthNames = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  static const List<String> shortMonthNames = [
    'Oca',
    'Şub',
    'Mar',
    'Nis',
    'May',
    'Haz',
    'Tem',
    'Ağu',
    'Eyl',
    'Eki',
    'Kas',
    'Ara',
  ];

  static const List<String> weekdayNames = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];

  static const List<String> shortWeekdayNames = [
    'Pzt',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static String monthName(int month) => monthNames[(month - 1).clamp(0, 11)];

  static String shortMonthName(int month) =>
      shortMonthNames[(month - 1).clamp(0, 11)];

  static String weekdayName(DateTime date) =>
      weekdayNames[(date.weekday - 1).clamp(0, 6)];

  static String fullDate(DateTime date) =>
      '${date.day} ${monthName(date.month)} ${date.year}';

  static String fullDateWithWeekday(DateTime date) =>
      '${date.day} ${monthName(date.month)} ${date.year}, ${weekdayName(date)}';

  static String monthAndYear(DateTime date) =>
      '${monthName(date.month)} ${date.year}';

  static String formatTime(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static int daysBetween(DateTime from, DateTime to) {
    final start = DateTime.utc(from.year, from.month, from.day);
    final end = DateTime.utc(to.year, to.month, to.day);
    return end.difference(start).inDays;
  }

  static String relativeDayLabel(DateTime target, {DateTime? reference}) {
    final now = reference ?? DateTime.now();
    final diff = daysBetween(now, target);
    if (diff == 0) return 'Bugün';
    if (diff == 1) return 'Yarın';
    if (diff == -1) return 'Dün';
    if (diff > 1) return '$diff gün kaldı';
    return '${diff.abs()} gün geçti';
  }

  static String? bridgeHolidayTip(DateTime date,
      {required bool isFullHoliday}) {
    if (!isFullHoliday) return null;
    return switch (date.weekday) {
      DateTime.monday =>
        'Pazartesi gününe denk geliyor; hafta sonuyla birleşen 3 günlük tatil fırsatı.',
      DateTime.tuesday =>
        'Salı gününe denk geliyor; Pazartesi 1 gün izinle 4 günlük köprü tatil yapılabilir.',
      DateTime.thursday =>
        'Perşembe gününe denk geliyor; Cuma 1 gün izinle 4 günlük köprü tatil yapılabilir.',
      DateTime.friday =>
        'Cuma gününe denk geliyor; hafta sonuyla birleşen 3 günlük tatil fırsatı.',
      _ => null,
    };
  }

  static String syncTimestamp(DateTime timestamp) {
    try {
      return DateFormat('dd.MM.yyyy HH:mm', 'tr_TR').format(timestamp);
    } catch (_) {
      final d = timestamp.day.toString().padLeft(2, '0');
      final m = timestamp.month.toString().padLeft(2, '0');
      final t = formatTime(timestamp.hour, timestamp.minute);
      return '$d.$m.${timestamp.year} $t';
    }
  }
}
