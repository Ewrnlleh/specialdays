import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/special_day.dart';

enum ThemeAccent {
  emerald(
    'emerald',
    'Klasik Mürekkep',
    Color(0xFFC83A2B),
    Color(0xFF141413),
    Color(0xFF141413),
  ),
  crimson(
    'crimson',
    'Anadolu',
    Color(0xFFC83A2B),
    Color(0xFF9F2A1D),
    Color(0xFF7A1D13),
  ),
  ocean(
    'ocean',
    'Okyanus',
    Color(0xFF294E95),
    Color(0xFF1E3A73),
    Color(0xFF172B56),
  ),
  royal(
    'royal',
    'Mor',
    Color(0xFF6D3B8E),
    Color(0xFF562C73),
    Color(0xFF3E1E54),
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

/// Swiss-Editorial surface & typography tokens for high-contrast readability.
class EditorialStyle {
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
    final serif =
        useGoogleFonts ? GoogleFonts.playfairDisplay().fontFamily : null;
    final sans =
        useGoogleFonts ? GoogleFonts.plusJakartaSans().fontFamily : null;
    final mono = useGoogleFonts ? GoogleFonts.jetBrainsMono().fontFamily : null;

    if (isDark) {
      return EditorialStyle(
        paper: const Color(0xFF0D0E11),
        surface: const Color(0xFF15171C),
        surfaceMuted: const Color(0xFF1C1F26),
        ink: const Color(0xFFF5F3EE),
        inkSecondary: const Color(0xFFC5C2B8),
        inkMuted: const Color(0xFF8A8880),
        line: const Color(0xFF262932),
        lineStrong: const Color(0xFF3A3E4B),
        vermilion: const Color(0xFFF06453),
        cypress: const Color(0xFF38B28B),
        serifFamily: serif,
        sansFamily: sans,
        monoFamily: mono,
      );
    }

    return EditorialStyle(
      paper: const Color(0xFFFAF8F4),
      surface: const Color(0xFFFFFFFF),
      surfaceMuted: const Color(0xFFF2EFE9),
      ink: const Color(0xFF141413),
      inkSecondary: const Color(0xFF47443F),
      inkMuted: const Color(0xFF757068),
      line: const Color(0xFFE5E0D6),
      lineStrong: const Color(0xFFC9C2B5),
      vermilion: const Color(0xFFC83A2B),
      cypress: const Color(0xFF16654E),
      serifFamily: serif,
      sansFamily: sans,
      monoFamily: mono,
    );
  }
}

class AppTheme {
  static List<BoxShadow> softShadow(Brightness brightness, {Color? tint}) {
    if (brightness == Brightness.dark) {
      return const [];
    }
    return [
      BoxShadow(
        color: (tint ?? const Color(0xFF141413)).withValues(alpha: 0.03),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ];
  }

  static ThemeData light({
    ThemeAccent accent = ThemeAccent.emerald,
    bool useGoogleFonts = true,
  }) {
    final fontFamily =
        useGoogleFonts ? GoogleFonts.plusJakartaSans().fontFamily : null;
    const ink = Color(0xFF141413);
    const vermilion = Color(0xFFC83A2B);

    final scheme = ColorScheme.fromSeed(
      seedColor: vermilion,
      brightness: Brightness.light,
      primary: ink,
      onPrimary: const Color(0xFFFAF8F4),
      secondary: vermilion,
      surface: Colors.white,
      onSurface: ink,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: const Color(0xFFFAF8F4),
      dividerColor: const Color(0xFFE5E0D6),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFFFAF8F4),
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: ink,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFE5E0D6)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(
          color: Color(0xFF757068),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE5E0D6)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE5E0D6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ink, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData dark({
    ThemeAccent accent = ThemeAccent.emerald,
    bool useGoogleFonts = true,
  }) {
    final fontFamily =
        useGoogleFonts ? GoogleFonts.plusJakartaSans().fontFamily : null;
    const chalk = Color(0xFFF5F3EE);
    const vermilion = Color(0xFFF06453);

    final scheme = ColorScheme.fromSeed(
      seedColor: vermilion,
      brightness: Brightness.dark,
      primary: chalk,
      onPrimary: const Color(0xFF0D0E11),
      secondary: vermilion,
      surface: const Color(0xFF15171C),
      onSurface: chalk,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: const Color(0xFF0D0E11),
      dividerColor: const Color(0xFF262932),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFF0D0E11),
        surfaceTintColor: Colors.transparent,
        foregroundColor: chalk,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: chalk,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF15171C),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF262932)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF15171C),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(
          color: Color(0xFF8A8880),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF262932)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF262932)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: chalk, width: 1.5),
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
          primary: isDark ? const Color(0xFFF06453) : const Color(0xFFC83A2B),
          secondary: isDark ? const Color(0xFFC83A2B) : const Color(0xFF992418),
          container: isDark ? const Color(0xFF2E1614) : const Color(0xFFFCECE9),
          onContainer:
              isDark ? const Color(0xFFFAB7AE) : const Color(0xFF8F2216),
          icon: Icons.flag_rounded,
        ),
      DayCategory.religious => CategoryPalette(
          primary: isDark ? const Color(0xFF38B28B) : const Color(0xFF16654E),
          secondary: isDark ? const Color(0xFF16654E) : const Color(0xFF0E4535),
          container: isDark ? const Color(0xFF102A22) : const Color(0xFFE6F3EE),
          onContainer:
              isDark ? const Color(0xFFA2E4CD) : const Color(0xFF0F4A39),
          icon: Icons.nights_stay_rounded,
        ),
      DayCategory.publicHoliday => CategoryPalette(
          primary: isDark ? const Color(0xFFE69D35) : const Color(0xFFB45B0A),
          secondary: isDark ? const Color(0xFFB45B0A) : const Color(0xFF854105),
          container: isDark ? const Color(0xFF2B2010) : const Color(0xFFFCF1E1),
          onContainer:
              isDark ? const Color(0xFFF7D49C) : const Color(0xFF7C3D06),
          icon: Icons.event_available_rounded,
        ),
      DayCategory.cultural => CategoryPalette(
          primary: isDark ? const Color(0xFF789CEB) : const Color(0xFF294E95),
          secondary: isDark ? const Color(0xFF294E95) : const Color(0xFF1B366B),
          container: isDark ? const Color(0xFF162038) : const Color(0xFFEAF0FA),
          onContainer:
              isDark ? const Color(0xFFC3D4FA) : const Color(0xFF1E3B73),
          icon: Icons.bookmark_border_rounded,
        ),
      DayCategory.personal => CategoryPalette(
          primary: isDark ? const Color(0xFFD67BA8) : const Color(0xFF863B62),
          secondary: isDark ? const Color(0xFF863B62) : const Color(0xFF612845),
          container: isDark ? const Color(0xFF2D1723) : const Color(0xFFF9ECF3),
          onContainer:
              isDark ? const Color(0xFFF2C2DA) : const Color(0xFF692B4B),
          icon: Icons.person_outline_rounded,
        ),
    };
  }
}
