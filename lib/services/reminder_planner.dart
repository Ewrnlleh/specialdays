import '../models/reminder_settings.dart';
import '../models/special_day.dart';

/// Works out which reminders are due, on every platform alike.
class ReminderPlanner {
  /// Pure deterministic planner so the UI and unit tests can inspect
  /// exact upcoming notification dates without platform channel side effects.
  List<PlannedReminderItem> buildReminderPlan({
    required List<SpecialDay> allDays,
    required AppSettings settings,
    required DateTime now,
    int maxScheduled = 48,
  }) {
    if (!settings.notificationsEnabled) return const [];

    final leadDays = settings.reminderLeadDays.isEmpty
        ? const <int>[0]
        : settings.reminderLeadDays;

    final candidates = <PlannedReminderItem>[];

    for (final day in allDays) {
      final isCategoryEnabled = settings.notifiedCategories
              .contains(day.category) ||
          (day.isOfficialHoliday &&
              settings.notifiedCategories.contains(DayCategory.publicHoliday));
      final isPinned = settings.pinnedReminderIds.contains(day.id);

      if (!isCategoryEnabled && !isPinned) continue;

      for (final lead in leadDays) {
        // Counting in calendar days stays right when the clocks change.
        final fireAt = DateTime(
          day.date.year,
          day.date.month,
          day.date.day - lead,
          settings.notificationHour,
          settings.notificationMinute,
        );

        if (!fireAt.isAfter(now)) continue;

        final stableId = _computeNotificationId(day, lead);
        candidates.add(
          PlannedReminderItem(
            notificationId: stableId,
            day: day,
            fireAt: fireAt,
            leadDays: lead,
          ),
        );
      }
    }

    candidates.sort((a, b) => a.fireAt.compareTo(b.fireAt));
    if (candidates.length > maxScheduled) {
      return candidates.sublist(0, maxScheduled);
    }
    return candidates;
  }

  int _computeNotificationId(SpecialDay day, int leadDays) {
    final key =
        '${day.id}_${day.date.year}_${day.date.month}_${day.date.day}_$leadDays';
    return key.hashCode & 0x3FFFFFFF;
  }
}
