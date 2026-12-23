import 'package:flutter/material.dart';
import '../../models/special_day.dart';

enum ThemeAccent {
  emerald(
    'emerald',
    'Klasik Mürekkep',
    Color(0xFFC81E1E),
    Color(0xFF0F172A),
    Color(0xFF0F172A),
  ),
  crimson(
    'crimson',
    'Anadolu',
    Color(0xFFC81E1E),
    Color(0xFF991B1B),
    Color(0xFF7F1D1D),
  ),
  ocean(
    'ocean',
    'Okyanus',
    Color(0xFF1D4ED8),
    Color(0xFF1E40AF),
    Color(0xFF1E3A8A),
  ),
  royal(
    'royal',
    'Mor',
    Color(0xFF6D28D9),
    Color(0xFF5B21B6),
    Color(0xFF4C1D95),
  ),
  amber(
    'amber',
    'Kehribar',
    Color(0xFFB45309),
    Color(0xFF92400E),
    Color(0xFF78350F),
  );

  final String key;
  final String label;
  final Color vibrant;
  final Color seedColor;
  final Color deep;

  const ThemeAccent(
    this.key,
    this.label,
    this.vibrant,
    this.seedColor,
    this.deep,
  );

  LinearGradient get gradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [vibrant, deep],
      );

  static ThemeAccent fromKey(String? key) {
    for (final accent in ThemeAccent.values) {
      if (accent.key == key) return accent;
    }
    return ThemeAccent.emerald;
  }
}

class CategoryPalette {
  final Color primary;
  final Color secondary;
  final Color container;
  final Color onContainer;
  final IconData icon;

  const CategoryPalette({
    required this.primary,
    required this.secondary,
    required this.container,
    required this.onContainer,
    required this.icon,
  });

  LinearGradient get gradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primary, secondary],
      );
}

class EditorialStyle {
  static const String kSansFamily = 'PlusJakartaSans';
  static const String kMonoFamily = 'JetBrainsMono';

  final Color paper;
  final Color surface;
  final Color surfaceMuted;
  final Color track;
  final Color ink;
  final Color inkSecondary;
  final Color inkMuted;
  final Color line;
  final Color lineStrong;
  final Color vermilion;
  final Color cypress;
  final String? serifFamily;
  final String? sansFamily;
  final String? monoFamily;

  const EditorialStyle({
    required this.paper,
    required this.surface,
    required this.surfaceMuted,
    required this.track,
    required this.ink,
    required this.inkSecondary,
    required this.inkMuted,
    required this.line,
    required this.lineStrong,
    required this.vermilion,
    required this.cypress,
    this.serifFamily,
    this.sansFamily,
    this.monoFamily,
  });

  static EditorialStyle of(BuildContext context, {bool useGoogleFonts = true}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sans = useGoogleFonts ? kSansFamily : null;
    final mono = useGoogleFonts ? kMonoFamily : null;

    if (isDark) {
      return EditorialStyle(
        paper: const Color(0xFF090D14),
        surface: const Color(0xFF111723),
        surfaceMuted: const Color(0xFF172030),
        track: const Color(0xFF0D121C),
        ink: const Color(0xFFF8FAFC),
        inkSecondary: const Color(0xFFCBD5E1),
        inkMuted: const Color(0xFF94A3B8),
        line: const Color(0xFF1E293B),
        lineStrong: const Color(0xFF2E3C54),
        vermilion: const Color(0xFFF87171),
        cypress: const Color(0xFF34D399),
        serifFamily: sans,
        sansFamily: sans,
        monoFamily: mono,
      );
    }

    return EditorialStyle(
      paper: const Color(0xFFF4F6F9),
      surface: const Color(0xFFFFFFFF),
      surfaceMuted: const Color(0xFFF8FAFC),
      track: const Color(0xFFEBEEF4),
      ink: const Color(0xFF0F172A),
      inkSecondary: const Color(0xFF334155),
      inkMuted: const Color(0xFF64748B),
      line: const Color(0xFFE2E8F0),
      lineStrong: const Color(0xFFCBD5E1),
      vermilion: const Color(0xFFDC2626),
      cypress: const Color(0xFF059669),
      serifFamily: sans,
      sansFamily: sans,
      monoFamily: mono,
    );
  }
}

class AppTheme {
  static List<BoxShadow> softShadow(Brightness brightness, {Color? tint}) {
    if (brightness == Brightness.dark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.28),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ];
    }
    final base = tint ?? const Color(0xFF0F172A);
    return [
      BoxShadow(
        color: base.withValues(alpha: 0.03),
        blurRadius: 3,
        offset: const Offset(0, 1),
      ),
      BoxShadow(
        color: base.withValues(alpha: 0.045),
        blurRadius: 18,
        offset: const Offset(0, 8),
      ),
    ];
  }

  static ThemeData light({
    ThemeAccent accent = ThemeAccent.emerald,
    bool useGoogleFonts = true,
  }) {
    final fontFamily = useGoogleFonts ? EditorialStyle.kSansFamily : null;
    const ink = Color(0xFF0F172A);
    const vermilion = Color(0xFFDC2626);

    final scheme = ColorScheme.fromSeed(
      seedColor: vermilion,
      brightness: Brightness.light,
      primary: ink,
      onPrimary: Colors.white,
      secondary: vermilion,
      surface: Colors.white,
      onSurface: ink,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: const Color(0xFFF4F6F9),
      dividerColor: const Color(0xFFE2E8F0),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFFF4F6F9),
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: ink,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        hintStyle: const TextStyle(
          color: Color(0xFF64748B),
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        labelStyle: const TextStyle(
          color: Color(0xFF334155),
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ink, width: 1.8),
        ),
      ),
    );
  }

  static ThemeData dark({
    ThemeAccent accent = ThemeAccent.emerald,
    bool useGoogleFonts = true,
  }) {
    final fontFamily = useGoogleFonts ? EditorialStyle.kSansFamily : null;
    const chalk = Color(0xFFF8FAFC);
    const vermilion = Color(0xFFF87171);

    final scheme = ColorScheme.fromSeed(
      seedColor: vermilion,
      brightness: Brightness.dark,
      primary: chalk,
      onPrimary: const Color(0xFF090D14),
      secondary: vermilion,
      surface: const Color(0xFF111723),
      onSurface: chalk,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: const Color(0xFF090D14),
      dividerColor: const Color(0xFF1E293B),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFF090D14),
        surfaceTintColor: Colors.transparent,
        foregroundColor: chalk,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: chalk,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF111723),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF1E293B)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF172030),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        hintStyle: const TextStyle(
          color: Color(0xFF94A3B8),
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        labelStyle: const TextStyle(
          color: Color(0xFFCBD5E1),
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2E3C54)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2E3C54)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: chalk, width: 1.8),
        ),
      ),
    );
  }

  static CategoryPalette paletteFor(
    DayCategory category,
    Brightness brightness,
  ) {
    final isDark = brightness == Brightness.dark;
    return switch (category) {
      DayCategory.national => CategoryPalette(
          primary: isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626),
          secondary: isDark ? const Color(0xFFEF4444) : const Color(0xFF991B1B),
          container: isDark ? const Color(0xFF35161B) : const Color(0xFFFEF2F2),
          onContainer:
              isDark ? const Color(0xFFFECACA) : const Color(0xFF991B1B),
          icon: Icons.flag_rounded,
        ),
      DayCategory.religious => CategoryPalette(
          primary: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
          secondary: isDark ? const Color(0xFF10B981) : const Color(0xFF065F46),
          container: isDark ? const Color(0xFF0E2D24) : const Color(0xFFECFDF5),
          onContainer:
              isDark ? const Color(0xFFA7F3D0) : const Color(0xFF065F46),
          icon: Icons.nights_stay_rounded,
        ),
      DayCategory.publicHoliday => CategoryPalette(
          primary: isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
          secondary: isDark ? const Color(0xFFF59E0B) : const Color(0xFF92400E),
          container: isDark ? const Color(0xFF33220C) : const Color(0xFFFFFBEB),
          onContainer:
              isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
          icon: Icons.event_available_rounded,
        ),
      DayCategory.cultural => CategoryPalette(
          primary: isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
          secondary: isDark ? const Color(0xFF3B82F6) : const Color(0xFF1E40AF),
          container: isDark ? const Color(0xFF152542) : const Color(0xFFEFF6FF),
          onContainer:
              isDark ? const Color(0xFFDBEAFE) : const Color(0xFF1E40AF),
          icon: Icons.bookmark_border_rounded,
        ),
      DayCategory.personal => CategoryPalette(
          primary: isDark ? const Color(0xFFE879F9) : const Color(0xFF9333EA),
          secondary: isDark ? const Color(0xFFC026D3) : const Color(0xFF6B21A8),
          container: isDark ? const Color(0xFF2F1638) : const Color(0xFFFAF5FF),
          onContainer:
              isDark ? const Color(0xFFF5D0FE) : const Color(0xFF6B21A8),
          icon: Icons.person_outline_rounded,
        ),
    };
  }
}
