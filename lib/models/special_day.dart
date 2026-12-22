import '../core/utils/date_formatter.dart';
import '../core/utils/hijri_converter.dart';

enum DayCategory {
  national('national', 'Ulusal Bayram'),
  religious('religious', 'Dinî Gün'),
  publicHoliday('public_holiday', 'Resmî Tatil'),
  cultural('cultural', 'Özel & Anma'),
  personal('personal', 'Kişisel');

  final String key;
  final String label;
  const DayCategory(this.key, this.label);

  static DayCategory fromKey(String key) {
    for (final value in DayCategory.values) {
      if (value.key == key) return value;
    }
    return DayCategory.cultural;
  }
}

enum HolidayDuration {
  none('none', 'Tatil Değil'),
  halfDay('half_day', 'Yarım Gün Resmî Tatil'),
  fullDay('full_day', 'Resmî Tatil');

  final String key;
  final String label;
  const HolidayDuration(this.key, this.label);

  bool get isOfficial => this != HolidayDuration.none;

  double get dayCount => switch (this) {
        HolidayDuration.none => 0,
        HolidayDuration.halfDay => 0.5,
        HolidayDuration.fullDay => 1.0,
      };

  static HolidayDuration fromKey(String key) {
    for (final value in HolidayDuration.values) {
      if (value.key == key) return value;
    }
    return HolidayDuration.none;
  }
}

enum DayFilter {
  all('Tümü'),
  officialHolidays('Resmî Tatiller'),
  religious('Dinî Günler'),
  national('Ulusal Günler'),
  cultural('Özel & Anma'),
  personal('Kişisel'),
  favorites('Favoriler');

  final String label;
  const DayFilter(this.label);
}

enum CalendarViewMode {
  monthly('Aylık'),
  weekly('Haftalık'),
  agenda('Ajanda');

  final String label;
  const CalendarViewMode(this.label);
}

enum ListSortOption {
  dateAsc('Yakın Tarih Önce'),
  dateDesc('Uzak Tarih Önce'),
  titleAsc('İsme Göre (A-Z)');

  final String label;
  const ListSortOption(this.label);
}

class SpecialDay {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final DayCategory category;
  final HolidayDuration holidayDuration;
  final String? hijriLabel;
  final List<String> traditions;
  final bool isRecurringYearly;
  final bool isCustom;
  final String countryCode;

  const SpecialDay({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.category,
    this.holidayDuration = HolidayDuration.none,
    this.hijriLabel,
    this.traditions = const [],
    this.isRecurringYearly = false,
    this.isCustom = false,
    this.countryCode = 'TR',
  });

  bool get isOfficialHoliday =>
      holidayDuration.isOfficial || category == DayCategory.publicHoliday;

  DateTime get normalizedDate => TurkishDateFormatter.dateOnly(date);

  String get effectiveHijriLabel =>
      hijriLabel ?? HijriConverter.fromGregorian(date).format();

  int daysUntil({DateTime? from}) =>
      TurkishDateFormatter.daysBetween(from ?? DateTime.now(), date);

  SpecialDay projectToYear(int targetYear) {
    if (!isRecurringYearly || date.year == targetYear) return this;
    final maxDay = DateTime(targetYear, date.month + 1, 0).day;
    final safeDay = date.day <= maxDay ? date.day : maxDay;
    return copyWith(
      date: DateTime(targetYear, date.month, safeDay),
    );
  }

  SpecialDay copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? date,
    DayCategory? category,
    HolidayDuration? holidayDuration,
    String? hijriLabel,
    List<String>? traditions,
    bool? isRecurringYearly,
    bool? isCustom,
    String? countryCode,
  }) {
    return SpecialDay(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      category: category ?? this.category,
      holidayDuration: holidayDuration ?? this.holidayDuration,
      hijriLabel: hijriLabel ?? this.hijriLabel,
      traditions: traditions ?? this.traditions,
      isRecurringYearly: isRecurringYearly ?? this.isRecurringYearly,
      isCustom: isCustom ?? this.isCustom,
      countryCode: countryCode ?? this.countryCode,
    );
  }

  factory SpecialDay.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final rawTitle = json['title'];
    final rawDescription = json['description'];
    final rawDate = json['date'];
    if (rawId is! String ||
        rawTitle is! String ||
        rawDescription is! String ||
        rawDate is! String) {
      throw const FormatException('Invalid SpecialDay JSON payload.');
    }

    final parsedDate = DateTime.parse(rawDate);
    final rawTraditions = json['traditions'];
    final traditions = rawTraditions is List
        ? rawTraditions.whereType<String>().toList(growable: false)
        : const <String>[];

    return SpecialDay(
      id: rawId,
      title: rawTitle,
      description: rawDescription,
      date: DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
      category: DayCategory.fromKey(json['category'] as String? ?? 'cultural'),
      holidayDuration: HolidayDuration.fromKey(
        json['holidayDuration'] as String? ?? 'none',
      ),
      hijriLabel: json['hijriLabel'] as String?,
      traditions: traditions,
      isRecurringYearly: json['isRecurringYearly'] as bool? ?? false,
      isCustom: json['isCustom'] as bool? ?? false,
      countryCode: json['countryCode'] as String? ?? 'TR',
    );
  }

  Map<String, dynamic> toJson() {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': '$y-$m-$d',
      'category': category.key,
      'holidayDuration': holidayDuration.key,
      if (hijriLabel != null) 'hijriLabel': hijriLabel,
      'traditions': traditions,
      'isRecurringYearly': isRecurringYearly,
      'isCustom': isCustom,
      'countryCode': countryCode,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpecialDay &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          date == other.date;

  @override
  int get hashCode => Object.hash(id, date);
}
