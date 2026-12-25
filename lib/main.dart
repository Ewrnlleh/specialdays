import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'providers/special_days_providers.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    UncontrolledProviderScope(
      container: await loadSite(),
      child: const SpecialDaysApp(),
    ),
  );
}

/// What the first picture needs. Until it is there the opening page stays up.
Future<ProviderContainer> loadSite() async {
  final prefs = await SharedPreferences.getInstance();
  final notificationService = NotificationService();
  await notificationService.initialize();

  final site = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      notificationServiceProvider.overrideWithValue(notificationService),
    ],
  );
  try {
    await site.read(allSpecialDaysProvider.future);
  } catch (_) {
    // The site says so itself and offers to try again.
  }
  return site;
}
