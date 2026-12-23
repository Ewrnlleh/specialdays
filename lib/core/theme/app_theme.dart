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

/// High-contrast AAA legibility tokens using bundled native font weights.
class EditorialStyle {
  static const String kSansFamily = 'PlusJakartaSans';
  static const String kMonoFamily = 'JetBrainsMono';

  final Color paper;
  final Color surface;
  final Color surfaceMuted;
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
        paper: const Color(0xFF0B0F17),
        surface: const Color(0xFF131A26),
        surfaceMuted: const Color(0xFF1C2636),
        ink: const Color(0xFFF8FAFC),
        inkSecondary: const Color(0xFFE2E8F0),
        inkMuted: const Color(0xFFA3B1C6),
        line: const Color(0xFF283449),
        lineStrong: const Color(0xFF3B4B66),
        vermilion: const Color(0xFFF87171),
        cypress: const Color(0xFF34D399),
        serifFamily: sans,
        sansFamily: sans,
        monoFamily: mono,
      );
    }

    return EditorialStyle(
      paper: const Color(0xFFF6F8FB),
      surface: const Color(0xFFFFFFFF),
      surfaceMuted: const Color(0xFFEDF2F7),
      ink: const Color(0xFF0F172A),
      inkSecondary: const Color(0xFF1E293B),
      inkMuted: const Color(0xFF475569),
      line: const Color(0xFFD8E1EC),
      lineStrong: const Color(0xFFBAC7D8),
      vermilion: const Color(0xFFB91C1C),
      cypress: const Color(0xFF047857),
      serifFamily: sans,
      sansFamily: sans,
      monoFamily: mono,
    );
  }
}

class AppTheme {
  static List<BoxShadow> softShadow(Brightness brightness, {Color? tint}) {
    if (brightness == Brightness.dark) return const [];
    return [
      BoxShadow(
        color: (tint ?? const Color(0xFF0F172A)).withValues(alpha: 0.04),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ];
  }

  static ThemeData light({
    ThemeAccent accent = ThemeAccent.emerald,
    bool useGoogleFonts = true,
  }) {
    final fontFamily = useGoogleFonts ? EditorialStyle.kSansFamily : null;
    const ink = Color(0xFF0F172A);
    const vermilion = Color(0xFFB91C1C);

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
      scaffoldBackgroundColor: const Color(0xFFF6F8FB),
      dividerColor: const Color(0xFFD8E1EC),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFFF6F8FB),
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
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFD8E1EC)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        hintStyle: const TextStyle(
          color: Color(0xFF475569),
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        labelStyle: const TextStyle(
          color: Color(0xFF334155),
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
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
      onPrimary: const Color(0xFF0B0F17),
      secondary: vermilion,
      surface: const Color(0xFF131A26),
      onSurface: chalk,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: const Color(0xFF0B0F17),
      dividerColor: const Color(0xFF283449),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFF0B0F17),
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
        color: const Color(0xFF131A26),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF283449)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF131A26),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        hintStyle: const TextStyle(
          color: Color(0xFFA3B1C6),
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        labelStyle: const TextStyle(
          color: Color(0xFFCBD5E1),
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF3B4B66)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF3B4B66)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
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
          primary: isDark ? const Color(0xFFF87171) : const Color(0xFFB91C1C),
          secondary: isDark ? const Color(0xFFDC2626) : const Color(0xFF7F1D1D),
          container: isDark ? const Color(0xFF3B1518) : const Color(0xFFFEE2E2),
          onContainer:
              isDark ? const Color(0xFFFECACA) : const Color(0xFF7F1D1D),
          icon: Icons.flag_rounded,
        ),
      DayCategory.religious => CategoryPalette(
          primary: isDark ? const Color(0xFF34D399) : const Color(0xFF047857),
          secondary: isDark ? const Color(0xFF059669) : const Color(0xFF064E3B),
          container: isDark ? const Color(0xFF0D2E25) : const Color(0xFFD1FAE5),
          onContainer:
              isDark ? const Color(0xFFA7F3D0) : const Color(0xFF064E3B),
          icon: Icons.nights_stay_rounded,
        ),
      DayCategory.publicHoliday => CategoryPalette(
          primary: isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
          secondary: isDark ? const Color(0xFFD97706) : const Color(0xFF78350F),
          container: isDark ? const Color(0xFF36240D) : const Color(0xFFFEF3C7),
          onContainer:
              isDark ? const Color(0xFFFDE68A) : const Color(0xFF78350F),
          icon: Icons.event_available_rounded,
        ),
      DayCategory.cultural => CategoryPalette(
          primary: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8),
          secondary: isDark ? const Color(0xFF3B82F6) : const Color(0xFF1E3A8A),
          container: isDark ? const Color(0xFF172544) : const Color(0xFFDBEAFE),
          onContainer:
              isDark ? const Color(0xFFDBEAFE) : const Color(0xFF1E3A8A),
          icon: Icons.bookmark_border_rounded,
        ),
      DayCategory.personal => CategoryPalette(
          primary: isDark ? const Color(0xFFF0ABFC) : const Color(0xFF86198F),
          secondary: isDark ? const Color(0xFFC026D3) : const Color(0xFF701A75),
          container: isDark ? const Color(0xFF331638) : const Color(0xFFFAE8FF),
          onContainer:
              isDark ? const Color(0xFFF5D0FE) : const Color(0xFF701A75),
          icon: Icons.person_outline_rounded,
        ),
    };
  }
}
