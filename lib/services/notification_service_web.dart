import '../models/reminder_settings.dart';
import '../models/special_day.dart';
import 'reminder_planner.dart';

/// A browser cannot show a reminder on a later day, so the site does without
/// the plugin and its time zone database.
class NotificationService extends ReminderPlanner {
  NotificationService({bool platformEnabled = true});

  bool get isInitialized => false;

  Future<void> initialize() async {}

  Future<bool> requestPermissions() async => false;

  Future<int> syncScheduledNotifications({
    required List<SpecialDay> allDays,
    required AppSettings settings,
    DateTime? now,
  }) async =>
      buildReminderPlan(
        allDays: allDays,
        settings: settings,
        now: now ?? DateTime.now(),
      ).length;

  Future<bool> showTestNotification() async => false;
}
