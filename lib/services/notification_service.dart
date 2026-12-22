import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../core/utils/date_formatter.dart';
import '../models/reminder_settings.dart';
import '../models/special_day.dart';

class NotificationService {
  static const String _channelId = 'special_days_reminders';
  static const String _channelName = 'Özel Gün Hatırlatıcıları';
  static const String _channelDesc =
      'Dinî günler, ulusal bayramlar ve resmî tatiller için bildirimler.';

  final FlutterLocalNotificationsPlugin _plugin;
  final bool _platformEnabled;
  bool _initialized = false;

  NotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    bool platformEnabled = true,
  })  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _platformEnabled = platformEnabled;

  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (!_platformEnabled || _initialized) return;

    try {
      tz_data.initializeTimeZones();
      _configureLocalTimezone();

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        macOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        linux: LinuxInitializationSettings(
          defaultActionName: 'Uygulamayı Aç',
        ),
        windows: WindowsInitializationSettings(
          appName: 'Özel Günler Takvimi',
          appUserModelId: 'com.specialdays.calendar',
          guid: 'd49b0314-ee7a-4626-bf79-97cdb8a991bb',
        ),
      );

      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      // Safe fallback in headless test runners or unsupported targets.
      _initialized = false;
    }
  }

  void _configureLocalTimezone() {
    try {
      if (DateTime.now().timeZoneOffset == const Duration(hours: 3)) {
        tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
      }
    } catch (_) {
      // Keep default timezone location if lookup fails.
    }
  }

  Future<bool> requestPermissions() async {
    await initialize();
    if (!_initialized || kIsWeb) return _initialized;

    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await androidPlugin?.requestNotificationsPermission();
        return granted ?? true;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? true;
      }
      if (defaultTargetPlatform == TargetPlatform.macOS) {
        final macPlugin = _plugin.resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin>();
        final granted = await macPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? true;
      }
    } catch (_) {
      return false;
    }
    return true;
  }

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
        final targetDate = day.normalizedDate.subtract(Duration(days: lead));
        final fireAt = DateTime(
          targetDate.year,
          targetDate.month,
          targetDate.day,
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

  Future<int> syncScheduledNotifications({
    required List<SpecialDay> allDays,
    required AppSettings settings,
    DateTime? now,
  }) async {
    await initialize();
    final plan = buildReminderPlan(
      allDays: allDays,
      settings: settings,
      now: now ?? DateTime.now(),
    );

    if (!_initialized) return plan.length;

    try {
      await _plugin.cancelAll();
      if (!settings.notificationsEnabled) return 0;

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
        macOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      for (final item in plan) {
        final scheduledTz = tz.TZDateTime.from(item.fireAt, tz.local);
        final body = _buildNotificationBody(item);
        await _plugin.zonedSchedule(
          id: item.notificationId,
          title: item.day.title,
          body: body,
          scheduledDate: scheduledTz,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: item.day.id,
        );
      }
    } catch (_) {
      // Keep UI responsive even if an OS target restricts background alarms.
    }

    return plan.length;
  }

  Future<bool> showTestNotification() async {
    await initialize();
    if (!_initialized) return false;

    try {
      await requestPermissions();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
        macOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      await _plugin.show(
        id: 999001,
        title: 'Özel Günler Bildirimi Aktif',
        body:
            'Yaklaşan dinî günler, ulusal bayramlar ve tatiller zamanında hatırlatılacak.',
        notificationDetails: details,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  String _buildNotificationBody(PlannedReminderItem item) {
    final dateStr = TurkishDateFormatter.fullDate(item.day.date);
    final holidayTag = item.day.isOfficialHoliday
        ? ' • ${item.day.holidayDuration.label}'
        : '';
    return switch (item.leadDays) {
      0 => 'Bugün ${item.day.title}! ($dateStr$holidayTag)',
      1 => 'Yarın ${item.day.title} ($dateStr$holidayTag)',
      _ =>
        '${item.day.title} için ${item.leadDays} gün kaldı ($dateStr$holidayTag)',
    };
  }

  int _computeNotificationId(SpecialDay day, int leadDays) {
    final key =
        '${day.id}_${day.date.year}_${day.date.month}_${day.date.day}_$leadDays';
    return key.hashCode & 0x3FFFFFFF;
  }
}
