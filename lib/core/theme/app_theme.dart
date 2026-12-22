import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/special_day.dart';

enum ThemeAccent {
  emerald(
    'emerald',
    'Zümrüt',
    Color(0xFF0D9488),
    Color(0xFF0F766E),
    Color(0xFF115E59),
  ),
  crimson(
    'crimson',
    'Anadolu',
    Color(0xFFE11D48),
    Color(0xFFBE123C),
    Color(0xFF881337),
  ),
  ocean(
    'ocean',
    'Okyanus',
    Color(0xFF2563EB),
    Color(0xFF1D4ED8),
    Color(0xFF1E3A8A),
  ),
  royal(
    'royal',
    'Mor',
    Color(0xFF7C3AED),
    Color(0xFF6D28D9),
    Color(0xFF4C1D95),
  ),
  amber(
    'amber',
    'Kehribar',
    Color(0xFFD97706),
    Color(0xFFB45309),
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

class AppTheme {
  static List<BoxShadow> softShadow(Brightness brightness, {Color? tint}) {
    if (brightness == Brightness.dark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.32),
          blurRadius: 22,
          offset: const Offset(0, 8),
        ),
      ];
    }
    return [
      BoxShadow(
        color: (tint ?? const Color(0xFF0F172A)).withValues(alpha: 0.055),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: (tint ?? const Color(0xFF0F172A)).withValues(alpha: 0.025),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ];
  }

  static ThemeData light({
    ThemeAccent accent = ThemeAccent.emerald,
    bool useGoogleFonts = true,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent.seedColor,
      primary: accent.seedColor,
      brightness: Brightness.light,
      surface: const Color(0xFFFFFFFF),
    );

    final fontFamily =
        useGoogleFonts ? GoogleFonts.plusJakartaSans().fontFamily : null;

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: const Color(0xFFF2F5FA),
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: const Color(0xFF0F172A),
        titleTextStyle:
            (useGoogleFonts ? GoogleFonts.plusJakartaSans() : const TextStyle())
                .copyWith(
          color: const Color(0xFF0F172A),
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFE4E9F2), width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        hintStyle: const TextStyle(
          color: Color(0xFF94A3B8),
          fontWeight: FontWeight.w500,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: accent.vibrant, width: 1.8),
        ),
      ),
    );
  }

  static ThemeData dark({
    ThemeAccent accent = ThemeAccent.emerald,
    bool useGoogleFonts = true,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent.seedColor,
      brightness: Brightness.dark,
      surface: const Color(0xFF111827),
    );

    final fontFamily =
        useGoogleFonts ? GoogleFonts.plusJakartaSans().fontFamily : null;

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: const Color(0xFF070B14),
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: const Color(0xFFF8FAFC),
        titleTextStyle:
            (useGoogleFonts ? GoogleFonts.plusJakartaSans() : const TextStyle())
                .copyWith(
          color: const Color(0xFFF8FAFC),
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF101726),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF101726),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        hintStyle: const TextStyle(
          color: Color(0xFF64748B),
          fontWeight: FontWeight.w500,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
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
          primary: isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48),
          secondary: isDark ? const Color(0xFFBE123C) : const Color(0xFF9F1239),
          container: isDark ? const Color(0xFF3B0E1D) : const Color(0xFFFFE4E6),
          onContainer:
              isDark ? const Color(0xFFFECDD3) : const Color(0xFF9F1239),
          icon: Icons.flag_rounded,
        ),
      DayCategory.religious => CategoryPalette(
          primary: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
          secondary: isDark ? const Color(0xFF047857) : const Color(0xFF064E3B),
          container: isDark ? const Color(0xFF063225) : const Color(0xFFD1FAE5),
          onContainer:
              isDark ? const Color(0xFFA7F3D0) : const Color(0xFF065F46),
          icon: Icons.mosque_rounded,
        ),
      DayCategory.publicHoliday => CategoryPalette(
          primary: isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
          secondary: isDark ? const Color(0xFFB45309) : const Color(0xFF92400E),
          container: isDark ? const Color(0xFF3A2207) : const Color(0xFFFEF3C7),
          onContainer:
              isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
          icon: Icons.event_available_rounded,
        ),
      DayCategory.cultural => CategoryPalette(
          primary: isDark ? const Color(0xFFA78BFA) : const Color(0xFF6D28D9),
          secondary: isDark ? const Color(0xFF5B21B6) : const Color(0xFF4C1D95),
          container: isDark ? const Color(0xFF23154B) : const Color(0xFFEDE9FE),
          onContainer:
              isDark ? const Color(0xFFDDD6FE) : const Color(0xFF4C1D95),
          icon: Icons.auto_awesome_rounded,
        ),
      DayCategory.personal => CategoryPalette(
          primary: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7),
          secondary: isDark ? const Color(0xFF0369A1) : const Color(0xFF075985),
          container: isDark ? const Color(0xFF0B2942) : const Color(0xFFE0F2FE),
          onContainer:
              isDark ? const Color(0xFFBAE6FD) : const Color(0xFF075985),
          icon: Icons.bookmark_added_rounded,
        ),
    };
  }
}
