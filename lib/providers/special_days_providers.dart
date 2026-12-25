import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/leave_planner.dart';
import '../core/utils/turkey_time.dart';
import '../models/countdown_snapshot.dart';
import '../models/prayer_times.dart';
import '../models/reminder_settings.dart';
import '../models/special_day.dart';
import '../repositories/special_days_repository.dart';
import '../services/local_asset_service.dart';
import '../services/notification_service.dart';
import '../services/prayer_times_service.dart';
import '../services/remote_holiday_service.dart';
import '../services/storage_service.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
      'sharedPreferencesProvider must be overridden in main.');
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(ref.watch(sharedPreferencesProvider));
});

final localAssetServiceProvider = Provider<LocalAssetService>((ref) {
  return LocalAssetService();
});

final remoteHolidayServiceProvider = Provider<RemoteHolidayService>((ref) {
  return RemoteHolidayService();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final prayerTimesServiceProvider = Provider<PrayerTimesService>((ref) {
  return PrayerTimesService();
});

final specialDaysRepositoryProvider = Provider<SpecialDaysRepository>((ref) {
  return SpecialDaysRepository(
    localAssetService: ref.watch(localAssetServiceProvider),
    remoteHolidayService: ref.watch(remoteHolidayServiceProvider),
    storageService: ref.watch(storageServiceProvider),
  );
});

final liveNowProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream<DateTime>.periodic(
    const Duration(seconds: 1),
    (_) => DateTime.now(),
  );
});

final currentDateTimeProvider = Provider<DateTime>((ref) {
  return ref.watch(liveNowProvider).valueOrNull ?? DateTime.now();
});

/// The time in Türkiye, to the minute. Prayer times are compared with it.
final turkeyMinuteProvider = Provider<DateTime>((ref) {
  final now = TurkeyTime.wallClock(ref.watch(currentDateTimeProvider));
  return DateTime.utc(now.year, now.month, now.day, now.hour, now.minute);
});

final todayDateProvider = Provider<DateTime>((ref) {
  final now = ref.watch(currentDateTimeProvider);
  return TurkishDateFormatter.dateOnly(now);
});

class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    return ref.watch(storageServiceProvider).loadSettings();
  }

  Future<void> _persistAndReschedule(AppSettings updated) async {
    state = updated;
    await ref.read(storageServiceProvider).saveSettings(updated);
    await _rescheduleIfLoaded(updated);
  }

  Future<void> _rescheduleIfLoaded(AppSettings settings) async {
    final days = ref.read(allSpecialDaysProvider).valueOrNull;
    if (days == null) return;
    await ref.read(notificationServiceProvider).syncScheduledNotifications(
          allDays: days,
          settings: settings,
        );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(storageServiceProvider).saveSettings(state);
  }

  Future<void> setSelectedCity(String cityId) async {
    state = state.copyWith(selectedCityId: cityId);
    await ref.read(storageServiceProvider).saveSettings(state);
  }

  Future<void> setSelectedCountry(String countryCode) async {
    state = state.copyWith(selectedCountryCode: countryCode.toUpperCase());
    await ref.read(storageServiceProvider).saveSettings(state);
  }

  Future<void> toggleNotifications(bool enabled) async {
    if (enabled) {
      await ref.read(notificationServiceProvider).requestPermissions();
    }
    await _persistAndReschedule(state.copyWith(notificationsEnabled: enabled));
  }

  Future<void> toggleLeadDay(int leadDay) async {
    final current = [...state.reminderLeadDays];
    if (current.contains(leadDay)) {
      if (current.length == 1) return;
      current.remove(leadDay);
    } else {
      current.add(leadDay);
      current.sort();
    }
    await _persistAndReschedule(state.copyWith(reminderLeadDays: current));
  }

  Future<void> setNotificationTime(TimeOfDay time) async {
    await _persistAndReschedule(
      state.copyWith(
        notificationHour: time.hour,
        notificationMinute: time.minute,
      ),
    );
  }

  Future<void> toggleNotifiedCategory(DayCategory category) async {
    final updated = {...state.notifiedCategories};
    if (updated.contains(category)) {
      updated.remove(category);
    } else {
      updated.add(category);
    }
    await _persistAndReschedule(state.copyWith(notifiedCategories: updated));
  }

  Future<void> toggleVisibleCategory(DayCategory category) async {
    final updated = {...state.visibleCategories};
    if (updated.contains(category)) {
      if (updated.length == 1) return;
      updated.remove(category);
    } else {
      updated.add(category);
    }
    state = state.copyWith(visibleCategories: updated);
    await ref.read(storageServiceProvider).saveSettings(state);
  }

  Future<void> togglePinnedReminder(String dayId) async {
    final updated = {...state.pinnedReminderIds};
    if (updated.contains(dayId)) {
      updated.remove(dayId);
    } else {
      updated.add(dayId);
    }
    await _persistAndReschedule(state.copyWith(pinnedReminderIds: updated));
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettings>(AppSettingsNotifier.new);

class FavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    return ref.watch(storageServiceProvider).loadFavoriteIds();
  }

  Future<void> toggleFavorite(String dayId) async {
    final updated = {...state};
    if (updated.contains(dayId)) {
      updated.remove(dayId);
    } else {
      updated.add(dayId);
    }
    state = updated;
    await ref.read(storageServiceProvider).saveFavoriteIds(updated);
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, Set<String>>(FavoritesNotifier.new);

class CustomDaysNotifier extends Notifier<List<SpecialDay>> {
  /// Stands in for a note the user left empty.
  static const String emptyNote = 'Kişisel özel gün hatırlatıcısı.';

  @override
  List<SpecialDay> build() {
    return ref.watch(storageServiceProvider).loadCustomDays();
  }

  Future<String> addCustomDay({
    required String title,
    required String description,
    required DateTime date,
    required bool isRecurringYearly,
  }) async {
    final id = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    final newDay = SpecialDay(
      id: id,
      title: title.trim(),
      description: description.trim().isEmpty ? emptyNote : description.trim(),
      date: TurkishDateFormatter.dateOnly(date),
      category: DayCategory.personal,
      holidayDuration: HolidayDuration.none,
      isRecurringYearly: isRecurringYearly,
      isCustom: true,
      traditions: const ['Kullanıcı tarafından eklenen kişisel özel gün.'],
    );

    final updated = [...state, newDay];
    state = updated;
    await ref.read(storageServiceProvider).saveCustomDays(updated);
    return id;
  }

  Future<void> updateCustomDay({
    required String id,
    required String title,
    required String description,
    required DateTime date,
    required bool isRecurringYearly,
  }) async {
    final updated = state.map((day) {
      if (day.id != id) return day;
      return day.copyWith(
        title: title.trim(),
        description:
            description.trim().isEmpty ? emptyNote : description.trim(),
        date: TurkishDateFormatter.dateOnly(date),
        isRecurringYearly: isRecurringYearly,
      );
    }).toList(growable: false);

    state = updated;
    await ref.read(storageServiceProvider).saveCustomDays(updated);
  }

  Future<void> removeCustomDay(String id) async {
    final updated = state.where((d) => d.id != id).toList(growable: false);
    state = updated;
    await ref.read(storageServiceProvider).saveCustomDays(updated);
  }
}

final customDaysProvider =
    NotifierProvider<CustomDaysNotifier, List<SpecialDay>>(
  CustomDaysNotifier.new,
);

final remoteSyncRevisionProvider = StateProvider<int>((ref) => 0);

final autoRemoteRefreshEnabledProvider = Provider<bool>((ref) => true);

final _didAttemptAutoRefreshProvider = StateProvider<bool>((ref) => false);

final lastRemoteSyncProvider = StateProvider<DateTime?>((ref) {
  return ref.watch(storageServiceProvider).loadLastSyncTime();
});

final specialDaysCatalogProvider = FutureProvider<
    ({List<SpecialDay> days, List<int> supportedYears, String version})>((
  ref,
) async {
  ref.watch(remoteSyncRevisionProvider);
  final countryCode = ref.watch(
    appSettingsProvider.select((s) => s.selectedCountryCode),
  );
  final customDays = ref.watch(customDaysProvider);
  final repo = ref.watch(specialDaysRepositoryProvider);
  final catalog = await repo.loadCatalog(
    countryCode: countryCode,
    customDaysOverride: customDays,
  );

  final settings = ref.read(appSettingsProvider);
  unawaited(
    ref.read(notificationServiceProvider).syncScheduledNotifications(
          allDays: catalog.days,
          settings: settings,
        ),
  );

  final autoRefresh = ref.read(autoRemoteRefreshEnabledProvider);
  final attempted = ref.read(_didAttemptAutoRefreshProvider);
  if (autoRefresh && !attempted) {
    Future<void>.microtask(() async {
      ref.read(_didAttemptAutoRefreshProvider.notifier).state = true;
      try {
        final changed = await repo.refreshRemoteDatasetIfNeeded();
        if (changed) {
          ref.read(lastRemoteSyncProvider.notifier).state =
              ref.read(storageServiceProvider).loadLastSyncTime();
          ref.read(remoteSyncRevisionProvider.notifier).state++;
        }
      } catch (_) {
        // Silent background check: offline clients continue with cached/bundled JSON.
      }
    });
  }

  return catalog;
});

final availableYearsProvider = Provider<List<int>>((ref) {
  return ref.watch(specialDaysCatalogProvider).valueOrNull?.supportedYears ??
      SpecialDaysRepository.supportedYears;
});

final allSpecialDaysProvider = FutureProvider<List<SpecialDay>>((ref) async {
  final catalog = await ref.watch(specialDaysCatalogProvider.future);
  return catalog.days;
});

final visibleSpecialDaysProvider =
    Provider<AsyncValue<List<SpecialDay>>>((ref) {
  final all = ref.watch(allSpecialDaysProvider);
  final visibleCategories = ref.watch(
    appSettingsProvider.select((s) => s.visibleCategories),
  );

  // While the days are read anew, the ones already there stay on show.
  final days = all.valueOrNull;
  if (days == null) return all;
  return AsyncData([
    for (final day in days)
      if (visibleCategories.contains(day.category)) day,
  ]);
});

final daysByDateMapProvider = Provider<Map<DateTime, List<SpecialDay>>>((ref) {
  final days = ref.watch(visibleSpecialDaysProvider).valueOrNull ?? const [];
  final map = <DateTime, List<SpecialDay>>{};
  for (final day in days) {
    final key = day.normalizedDate;
    (map[key] ??= <SpecialDay>[]).add(day);
  }
  return map;
});

final calendarViewModeProvider =
    StateProvider<CalendarViewMode>((ref) => CalendarViewMode.monthly);

final focusedMonthProvider = StateProvider<DateTime>((ref) {
  final today = ref.read(todayDateProvider);
  return DateTime(today.year, today.month);
});

final selectedCalendarDateProvider = StateProvider<DateTime>((ref) {
  return ref.read(todayDateProvider);
});

final selectedListYearProvider = StateProvider<int?>((ref) => null);

final selectedDayFilterProvider =
    StateProvider<DayFilter>((ref) => DayFilter.all);

final listSortOptionProvider =
    StateProvider<ListSortOption>((ref) => ListSortOption.dateAsc);

final onlyWeekdayHolidaysProvider = StateProvider<bool>((ref) => false);

final filteredListDaysProvider = Provider<List<SpecialDay>>((ref) {
  final days = ref.watch(visibleSpecialDaysProvider).valueOrNull ?? const [];
  final year = ref.watch(selectedListYearProvider);
  final filter = ref.watch(selectedDayFilterProvider);
  final sortOption = ref.watch(listSortOptionProvider);
  final onlyWeekdays = ref.watch(onlyWeekdayHolidaysProvider);
  final favorites = ref.watch(favoritesProvider);
  final today = ref.watch(todayDateProvider);

  final filtered = days.where((day) {
    if (year == null) {
      if (day.normalizedDate.isBefore(today)) return false;
    } else if (day.date.year != year) {
      return false;
    }

    if (onlyWeekdays && day.date.weekday >= DateTime.saturday) {
      return false;
    }

    return switch (filter) {
      DayFilter.all => true,
      DayFilter.officialHolidays => day.isOfficialHoliday,
      DayFilter.religious => day.category == DayCategory.religious,
      DayFilter.national => day.category == DayCategory.national,
      DayFilter.cultural => day.category == DayCategory.cultural,
      DayFilter.personal => day.category == DayCategory.personal,
      DayFilter.favorites => favorites.contains(day.id),
    };
  }).toList();

  switch (sortOption) {
    case ListSortOption.dateAsc:
      filtered.sort((a, b) => a.normalizedDate.compareTo(b.normalizedDate));
    case ListSortOption.dateDesc:
      filtered.sort((a, b) => b.normalizedDate.compareTo(a.normalizedDate));
    case ListSortOption.titleAsc:
      filtered.sort((a, b) => a.title.compareTo(b.title));
  }

  return filtered;
});

/// The first special day after a date.
final nextDayAfterProvider = Provider.family<SpecialDay?, DateTime>((
  ref,
  date,
) {
  final days = ref.watch(visibleSpecialDaysProvider).valueOrNull ?? const [];
  for (final day in days) {
    if (day.normalizedDate.isAfter(date)) return day;
  }
  return null;
});

/// The long break that a date is part of, if there is one.
final leavePlanAroundProvider = Provider.family<LeaveOpportunity?, DateTime>((
  ref,
  date,
) {
  return LeavePlanner.opportunityAround(
    allDays: ref.watch(visibleSpecialDaysProvider).valueOrNull ?? const [],
    date: date,
  );
});

typedef LeaveYear = ({
  int year,
  double officialDays,
  List<LeaveOpportunity> plans,
});

/// The breaks of the year chosen on the holidays page. Without a year, the
/// ones still ahead: this year's, or next year's once none is left.
final leaveYearProvider = Provider<LeaveYear>((ref) {
  final days = ref.watch(visibleSpecialDaysProvider).valueOrNull ?? const [];
  final today = ref.watch(todayDateProvider);
  final chosen = ref.watch(selectedListYearProvider);

  LeaveYear inYear(int year, {required bool ahead}) => (
        year: year,
        officialDays: LeavePlanner.officialDaysOff(days, year),
        plans: LeavePlanner.buildOpportunitiesForYear(allDays: days, year: year)
            .where((plan) => !ahead || !plan.endDate.isBefore(today))
            .toList(growable: false),
      );

  if (chosen != null) return inYear(chosen, ahead: false);
  final thisYear = inYear(today.year, ahead: true);
  if (thisYear.plans.isNotEmpty) return thisYear;
  final nextYear = inYear(today.year + 1, ahead: true);
  return nextYear.plans.isEmpty ? thisYear : nextYear;
});

final selectedCityProvider = Provider<TurkishCity>((ref) {
  return TurkishCity.byId(
    ref.watch(appSettingsProvider.select((s) => s.selectedCityId)),
  );
});

extension CalendarNavigation on WidgetRef {
  /// Selects [date] in the calendar and turns to its month.
  void showDate(DateTime date) {
    read(focusedMonthProvider.notifier).state = DateTime(date.year, date.month);
    read(selectedCalendarDateProvider.notifier).state =
        TurkishDateFormatter.dateOnly(date);
  }

  /// Turns to [month] and selects today if it falls in it, else the 1st.
  void showMonth(DateTime month) {
    final today = read(todayDateProvider);
    final hasToday = month.year == today.year && month.month == today.month;
    showDate(hasToday ? today : DateTime(month.year, month.month));
  }
}

final upcomingDaysProvider = Provider<List<SpecialDay>>((ref) {
  final days = ref.watch(visibleSpecialDaysProvider).valueOrNull ?? const [];
  final today = ref.watch(todayDateProvider);
  return days
      .where((d) => !d.normalizedDate.isBefore(today))
      .toList(growable: false);
});

final selectedCountdownTargetIdProvider = StateProvider<String?>((ref) => null);

final heroCountdownSnapshotProvider = Provider<CountdownSnapshot?>((ref) {
  final upcoming = ref.watch(upcomingDaysProvider);
  if (upcoming.isEmpty) return null;

  final customTargetId = ref.watch(selectedCountdownTargetIdProvider);
  final now = ref.watch(currentDateTimeProvider);

  SpecialDay? target;
  if (customTargetId != null) {
    for (final day in upcoming) {
      if (day.id == customTargetId) {
        target = day;
        break;
      }
    }
  }
  target ??= upcoming.first;

  return CountdownSnapshot.calculate(targetDay: target, now: now);
});

final plannedRemindersProvider = Provider<List<PlannedReminderItem>>((ref) {
  final days = ref.watch(allSpecialDaysProvider).valueOrNull ?? const [];
  final settings = ref.watch(appSettingsProvider);
  final today = ref.watch(todayDateProvider);
  final clock = ref.read(currentDateTimeProvider);
  final refNow = DateTime(
    today.year,
    today.month,
    today.day,
    clock.hour,
    clock.minute,
  );

  return ref.watch(notificationServiceProvider).buildReminderPlan(
        allDays: days,
        settings: settings,
        now: refNow,
      );
});
