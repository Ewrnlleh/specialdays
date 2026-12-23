import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'providers/special_days_providers.dart';
import 'screens/main_shell_screen.dart';

class SpecialDaysApp extends ConsumerWidget {
  const SpecialDaysApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(
      appSettingsProvider.select((s) => s.themeMode),
    );
    final themeAccent = ref.watch(
      appSettingsProvider.select((s) => s.themeAccent),
    );
    final useGoogleFonts = ref.watch(useGoogleFontsProvider);

    return MaterialApp(
      title: 'Özel Günler — Türkiye Takvimi',
      debugShowCheckedModeBanner: false,
      themeAnimationDuration: Duration.zero,
      theme: AppTheme.light(
        accent: themeAccent,
        useGoogleFonts: useGoogleFonts,
      ),
      darkTheme: AppTheme.dark(
        accent: themeAccent,
        useGoogleFonts: useGoogleFonts,
      ),
      themeMode: themeMode,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [
        Locale('tr', 'TR'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const MainShellScreen(),
    );
  }
}
