import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'providers/special_days_providers.dart';
import 'screens/main_shell_screen.dart';

/// The title in `web/index.html`, which the app takes over once it runs.
const String siteTitle =
    'Özel Günler — Türkiye Resmî Tatiller, Dinî Günler ve 81 İl İmsakiye';

class SpecialDaysApp extends ConsumerWidget {
  const SpecialDaysApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(
      appSettingsProvider.select((s) => s.themeMode),
    );

    return MaterialApp(
      title: siteTitle,
      debugShowCheckedModeBanner: false,
      themeAnimationDuration: Duration.zero,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: (context, page) => AnnotatedRegion(
        value: AppTheme.systemBars(CalendarColors.of(context)),
        child: page!,
      ),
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
