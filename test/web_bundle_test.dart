import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:specialdays/models/reminder_settings.dart';
import 'package:specialdays/models/special_day.dart';
import 'package:specialdays/services/notification_service_web.dart';

void main() {
  test('only the native apps load notifications and the time zone database',
      () {
    final heavy = RegExp(
      "import 'package:(flutter_local_notifications|timezone|intl)/",
    );
    final importers = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && heavy.hasMatch(file.readAsStringSync()))
          file.uri.pathSegments.last,
    ];
    expect(importers, equals(['notification_service_io.dart']));
  });

  test('no font comes from another site', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final manifest = jsonDecode(
      await rootBundle.loadString('FontManifest.json'),
    ) as List<dynamic>;
    expect(
      [
        for (final entry in manifest.cast<Map<String, dynamic>>())
          entry['family']
      ],
      contains('Roboto'),
      reason: 'Flutter fetches a family of this name from Google if it is '
          'not declared.',
    );
  });

  test('the site opens without waiting for a notification service', () async {
    final service = NotificationService();
    await service.initialize();
    expect(service.isInitialized, isFalse);
    expect(await service.requestPermissions(), isFalse);

    final reminders = await service.syncScheduledNotifications(
      allDays: [
        SpecialDay(
          id: 'd1',
          title: 'Yılbaşı',
          description: 'Resmî tatil',
          date: DateTime(2027),
          category: DayCategory.publicHoliday,
        ),
      ],
      settings: const AppSettings(reminderLeadDays: [0, 1]),
      now: DateTime(2026, 12, 25, 10),
    );
    expect(reminders, equals(2));
  });
}
