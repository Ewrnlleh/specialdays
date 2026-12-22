import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'special_day.dart';

class AppSettings {
  final bool notificationsEnabled;
  final List<int> reminderLeadDays;
  final int notificationHour;
  final int notificationMinute;
  final Set<DayCategory> notifiedCategories;
  final Set<DayCategory> visibleCategories;
  final Set<String> pinnedReminderIds;
  final ThemeMode themeMode;
  final ThemeAccent themeAccent;
  final String selectedCityId;
  final String selectedCountryCode;

  const AppSettings({
    this.notificationsEnabled = true,
    this.reminderLeadDays = const [0, 1],
    this.notificationHour = 9,
    this.notificationMinute = 0,
    this.notifiedCategories = const {
      DayCategory.national,
      DayCategory.religious,
      DayCategory.publicHoliday,
      DayCategory.personal,
    },
    this.visibleCategories = const {
      DayCategory.national,
      DayCategory.religious,
      DayCategory.publicHoliday,
      DayCategory.cultural,
      DayCategory.personal,
    },
    this.pinnedReminderIds = const {},
    this.themeMode = ThemeMode.system,
    this.themeAccent = ThemeAccent.emerald,
    this.selectedCityId = 'istanbul',
    this.selectedCountryCode = 'TR',
  });

  AppSettings copyWith({
    bool? notificationsEnabled,
    List<int>? reminderLeadDays,
    int? notificationHour,
    int? notificationMinute,
    Set<DayCategory>? notifiedCategories,
    Set<DayCategory>? visibleCategories,
    Set<String>? pinnedReminderIds,
    ThemeMode? themeMode,
    ThemeAccent? themeAccent,
    String? selectedCityId,
    String? selectedCountryCode,
  }) {
    return AppSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderLeadDays: reminderLeadDays ?? this.reminderLeadDays,
      notificationHour: notificationHour ?? this.notificationHour,
      notificationMinute: notificationMinute ?? this.notificationMinute,
      notifiedCategories: notifiedCategories ?? this.notifiedCategories,
      visibleCategories: visibleCategories ?? this.visibleCategories,
      pinnedReminderIds: pinnedReminderIds ?? this.pinnedReminderIds,
      themeMode: themeMode ?? this.themeMode,
      themeAccent: themeAccent ?? this.themeAccent,
      selectedCityId: selectedCityId ?? this.selectedCityId,
      selectedCountryCode: selectedCountryCode ?? this.selectedCountryCode,
    );
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawLead = json['reminderLeadDays'];
    final leadDays =
        rawLead is List ? rawLead.whereType<int>().toList() : const <int>[0, 1];

    Set<DayCategory> parseCategorySet(Object? raw, Set<DayCategory> fallback) {
      if (raw is! List) return fallback;
      final parsed = raw.whereType<String>().map(DayCategory.fromKey).toSet();
      return parsed.isEmpty ? fallback : parsed;
    }

    final rawPinned = json['pinnedReminderIds'];
    final pinned = rawPinned is List
        ? rawPinned.whereType<String>().toSet()
        : const <String>{};

    final rawTheme = json['themeMode'] as String? ?? 'system';
    final themeMode = switch (rawTheme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return AppSettings(
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      reminderLeadDays: leadDays.isEmpty ? const [0] : (leadDays..sort()),
      notificationHour: (json['notificationHour'] as int? ?? 9).clamp(0, 23),
      notificationMinute:
          (json['notificationMinute'] as int? ?? 0).clamp(0, 59),
      notifiedCategories: parseCategorySet(
        json['notifiedCategories'],
        const {
          DayCategory.national,
          DayCategory.religious,
          DayCategory.publicHoliday,
          DayCategory.personal,
        },
      ),
      visibleCategories: parseCategorySet(
        json['visibleCategories'],
        DayCategory.values.toSet(),
      ),
      pinnedReminderIds: pinned,
      themeMode: themeMode,
      themeAccent: ThemeAccent.fromKey(json['themeAccent'] as String?),
      selectedCityId: json['selectedCityId'] as String? ?? 'istanbul',
      selectedCountryCode: json['selectedCountryCode'] as String? ?? 'TR',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notificationsEnabled': notificationsEnabled,
      'reminderLeadDays': reminderLeadDays,
      'notificationHour': notificationHour,
      'notificationMinute': notificationMinute,
      'notifiedCategories': notifiedCategories.map((c) => c.key).toList(),
      'visibleCategories': visibleCategories.map((c) => c.key).toList(),
      'pinnedReminderIds': pinnedReminderIds.toList(),
      'themeMode': switch (themeMode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      },
      'themeAccent': themeAccent.key,
      'selectedCityId': selectedCityId,
      'selectedCountryCode': selectedCountryCode,
    };
  }
}

class PlannedReminderItem {
  final int notificationId;
  final SpecialDay day;
  final DateTime fireAt;
  final int leadDays;

  const PlannedReminderItem({
    required this.notificationId,
    required this.day,
    required this.fireAt,
    required this.leadDays,
  });

  String get leadLabel => switch (leadDays) {
        0 => 'Gününde',
        1 => '1 gün önce',
        _ => '$leadDays gün önce',
      };
}
