import 'package:flutter/material.dart';
import '../../models/special_day.dart';

enum ThemeAccent {
  emerald('emerald', 'Zümrüt', Color(0xFF0F766E)),
  crimson('crimson', 'Anadolu', Color(0xFFB91C1C)),
  ocean('ocean', 'Okyanus', Color(0xFF1D4ED8)),
  royal('royal', 'Mor', Color(0xFF6D28D9)),
  amber('amber', 'Kehribar', Color(0xFFB45309));

  final String key;
  final String label;
  final Color seedColor;

  const ThemeAccent(this.key, this.label, this.seedColor);

  static ThemeAccent fromKey(String? key) {
    for (final accent in ThemeAccent.values) {
      if (accent.key == key) return accent;
    }
    return ThemeAccent.emerald;
  }
}

class CategoryPalette {
  final Color primary;
  final Color container;
  final Color onContainer;
  final IconData icon;

  const CategoryPalette({
    required this.primary,
    required this.container,
    required this.onContainer,
    required this.icon,
  });
}

class AppTheme {
  static ThemeData light({ThemeAccent accent = ThemeAccent.emerald}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent.seedColor,
      brightness: Brightness.light,
      surface: const Color(0xFFF8FAFC),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF4F7F9),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: const Color(0xFFF4F7F9),
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side:
              BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        elevation: 2,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
    );
  }

  static ThemeData dark({ThemeAccent accent = ThemeAccent.emerald}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent.seedColor,
      brightness: Brightness.dark,
      surface: const Color(0xFF0F172A),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF090E1A),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: const Color(0xFF090E1A),
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF131C2E),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.3)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF111827),
        elevation: 2,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF131C2E),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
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
          container: isDark ? const Color(0xFF451A1A) : const Color(0xFFFEE2E2),
          onContainer:
              isDark ? const Color(0xFFFECACA) : const Color(0xFF991B1B),
          icon: Icons.flag_rounded,
        ),
      DayCategory.religious => CategoryPalette(
          primary: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
          container: isDark ? const Color(0xFF063B2B) : const Color(0xFFD1FAE5),
          onContainer:
              isDark ? const Color(0xFFA7F3D0) : const Color(0xFF065F46),
          icon: Icons.mosque_rounded,
        ),
      DayCategory.publicHoliday => CategoryPalette(
          primary: isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
          container: isDark ? const Color(0xFF422806) : const Color(0xFFFEF3C7),
          onContainer:
              isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
          icon: Icons.event_available_rounded,
        ),
      DayCategory.cultural => CategoryPalette(
          primary: isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5),
          container: isDark ? const Color(0xFF1E1B4B) : const Color(0xFFE0E7FF),
          onContainer:
              isDark ? const Color(0xFFC7D2FE) : const Color(0xFF3730A3),
          icon: Icons.auto_awesome_rounded,
        ),
      DayCategory.personal => CategoryPalette(
          primary: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7),
          container: isDark ? const Color(0xFF0C2D48) : const Color(0xFFE0F2FE),
          onContainer:
              isDark ? const Color(0xFFBAE6FD) : const Color(0xFF075985),
          icon: Icons.bookmark_added_rounded,
        ),
    };
  }
}
