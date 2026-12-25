import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/special_day.dart';

/// Colours of a tear-off calendar: a painted wall, and paper hung on it.
///
/// Red has one meaning, a day off work, and is only used on paper: on the
/// turquoise wall it would be hard to read.
@immutable
class CalendarColors extends ThemeExtension<CalendarColors> {
  final Color wall;
  final Color wallDeep;
  final Color onWall;
  final Color onWallSoft;

  final Color paper;
  final Color paperTint;
  final Color paperEdge;
  final Color line;
  final Color ink;
  final Color inkSoft;

  final Color holiday;
  final Color onHoliday;
  final Color holidayText;
  final Color religious;
  final Color cultural;
  final Color personal;

  final Color accent;
  final Color onAccent;

  /// Daylight on the prayer page's day line.
  final Color sun;

  const CalendarColors({
    required this.wall,
    required this.wallDeep,
    required this.onWall,
    required this.onWallSoft,
    required this.paper,
    required this.paperTint,
    required this.paperEdge,
    required this.line,
    required this.ink,
    required this.inkSoft,
    required this.holiday,
    required this.onHoliday,
    required this.holidayText,
    required this.religious,
    required this.cultural,
    required this.personal,
    required this.accent,
    required this.onAccent,
    required this.sun,
  });

  static const CalendarColors light = CalendarColors(
    wall: Color(0xFF0A7175),
    wallDeep: Color(0xFF075256),
    onWall: Color(0xFFFFFFFF),
    onWallSoft: Color(0xFFDDF2F1),
    paper: Color(0xFFFFFFFF),
    paperTint: Color(0xFFEEF5F4),
    paperEdge: Color(0xFFC9DCDB),
    line: Color(0xFFCFDFDE),
    ink: Color(0xFF123C40),
    inkSoft: Color(0xFF48686B),
    holiday: Color(0xFFE30A17),
    onHoliday: Color(0xFFFFFFFF),
    holidayText: Color(0xFFCE0A15),
    religious: Color(0xFF1C7539),
    cultural: Color(0xFF2447B5),
    personal: Color(0xFF7D2E9E),
    accent: Color(0xFF0A7175),
    onAccent: Color(0xFFFFFFFF),
    sun: Color(0xFFFFD66B),
  );

  static const CalendarColors dark = CalendarColors(
    wall: Color(0xFF061A1C),
    wallDeep: Color(0xFF030F10),
    onWall: Color(0xFFEAF5F4),
    onWallSoft: Color(0xFFA6C5C4),
    paper: Color(0xFF0D2D31),
    paperTint: Color(0xFF143B40),
    paperEdge: Color(0xFF1D4C51),
    line: Color(0xFF27565A),
    ink: Color(0xFFEFF8F7),
    inkSoft: Color(0xFFAECBCA),
    holiday: Color(0xFFE30A17),
    onHoliday: Color(0xFFFFFFFF),
    holidayText: Color(0xFFFF9A9A),
    religious: Color(0xFF7ED99A),
    cultural: Color(0xFFAFC1FF),
    personal: Color(0xFFE0B0F5),
    accent: Color(0xFF58CBC8),
    onAccent: Color(0xFF05282B),
    sun: Color(0xFFF5C95A),
  );

  static CalendarColors of(BuildContext context) =>
      Theme.of(context).extension<CalendarColors>()!;

  /// The colour [day] is written in: red for a day off, else by its kind.
  Color textFor(SpecialDay day) =>
      day.isOfficialHoliday ? holidayText : ofCategory(day.category);

  Color ofCategory(DayCategory category) => switch (category) {
        DayCategory.national || DayCategory.publicHoliday => holidayText,
        DayCategory.religious => religious,
        DayCategory.cultural => cultural,
        DayCategory.personal => personal,
      };

  @override
  CalendarColors copyWith() => this;

  @override
  CalendarColors lerp(CalendarColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// Two cuts of one typeface: a narrow one for numerals and headings, as on a
/// printed calendar, and a normal one for reading.
abstract final class AppType {
  static const String text = 'SofiaSans';
  static const String narrow = 'SofiaSansExtraCondensed';

  /// Digits whose box is as tall as the digits themselves, so that they can be
  /// set very large without empty space around them.
  static TextStyle numeral(double size, {Color? color}) => TextStyle(
        fontFamily: narrow,
        fontWeight: FontWeight.w800,
        fontSize: size,
        letterSpacing: 0,
        height: 0.67,
        leadingDistribution: TextLeadingDistribution.even,
        color: color,
      );

  static TextStyle heading(double size, {Color? color}) => TextStyle(
        fontFamily: narrow,
        fontWeight: FontWeight.w800,
        fontSize: size,
        letterSpacing: 0,
        height: 1.05,
        color: color,
      );

  static TextStyle label(double size, {Color? color, bool strong = false}) =>
      TextStyle(
        fontFamily: narrow,
        fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
        fontSize: size,
        letterSpacing: 0,
        height: 1.1,
        color: color,
      );

  /// Digits of equal width, for times that stand in columns.
  static TextStyle table(double size, {Color? color, bool strong = false}) =>
      label(size, color: color, strong: strong).copyWith(
        letterSpacing: -0.03 * size,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle body(double size, {Color? color, bool strong = false}) =>
      TextStyle(
        fontFamily: text,
        fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
        fontSize: size,
        letterSpacing: 0,
        height: 1.45,
        color: color,
      );
}

abstract final class AppTheme {
  /// Paper has square corners; controls are only just softened.
  static const BorderRadius corners = BorderRadius.all(Radius.circular(4));

  /// The bar of the phone or the browser continues the header.
  static SystemUiOverlayStyle systemBars(CalendarColors c) =>
      SystemUiOverlayStyle(
        statusBarColor: c.wallDeep,
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.light,
      );

  /// For buttons that hang on the wall instead of lying on paper.
  static ButtonStyle wallButton(CalendarColors c) => ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? c.onWallSoft.withValues(alpha: 0.5)
              : c.onWall,
        ),
        overlayColor: WidgetStatePropertyAll(c.onWall.withValues(alpha: 0.12)),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? BorderSide(color: c.onWall, width: 3)
              : BorderSide.none,
        ),
      );

  static final ThemeData light = _build(CalendarColors.light, Brightness.light);
  static final ThemeData dark = _build(CalendarColors.dark, Brightness.dark);

  static ThemeData _build(CalendarColors c, Brightness brightness) {
    const shape = RoundedRectangleBorder(borderRadius: corners);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.accent,
      onPrimary: c.onAccent,
      secondary: c.ink,
      onSecondary: c.paper,
      error: c.holidayText,
      onError: c.paper,
      surface: c.paper,
      onSurface: c.ink,
      onSurfaceVariant: c.inkSoft,
      surfaceContainerLowest: c.paper,
      surfaceContainerLow: c.paper,
      surfaceContainer: c.paper,
      surfaceContainerHigh: c.paper,
      surfaceContainerHighest: c.paperTint,
      outline: c.inkSoft,
      outlineVariant: c.line,
      inverseSurface: c.ink,
      onInverseSurface: c.paper,
    );

    /// A thick ring when a button is reached with the keyboard.
    WidgetStateProperty<BorderSide?> ring(BorderSide resting) =>
        WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? BorderSide(color: c.ink, width: 3)
              : resting,
        );

    final buttonText = AppType.body(15.5, strong: true).copyWith(height: 1.2);
    final field = OutlineInputBorder(
      borderRadius: corners,
      borderSide: BorderSide(color: c.inkSoft),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      extensions: [c],
      fontFamily: AppType.text,
      scaffoldBackgroundColor: c.wall,
      canvasColor: c.paper,
      dividerColor: c.line,
      appBarTheme: AppBarTheme(systemOverlayStyle: systemBars(c)),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      splashFactory: InkSparkle.splashFactory,
      textTheme: TextTheme(
        titleLarge: AppType.heading(28, color: c.ink),
        titleMedium: AppType.body(16, color: c.ink, strong: true),
        bodyLarge: AppType.body(16, color: c.ink),
        bodyMedium: AppType.body(15.5, color: c.ink),
        bodySmall: AppType.body(14, color: c.inkSoft),
        labelLarge: buttonText,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.ink,
          foregroundColor: c.paper,
          disabledBackgroundColor: c.paperTint,
          disabledForegroundColor: c.inkSoft,
          minimumSize: const Size(44, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape: shape,
          textStyle: buttonText,
        ).copyWith(
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? BorderSide(color: c.accent, width: 3)
                : null,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          minimumSize: const Size(44, 42),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: shape,
          textStyle: buttonText,
        ).copyWith(side: ring(BorderSide(color: c.inkSoft))),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.accent,
          minimumSize: const Size(44, 42),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: shape,
          textStyle: buttonText,
        ).copyWith(side: ring(BorderSide.none)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: c.ink,
          minimumSize: const Size(44, 44),
          shape: shape,
        ).copyWith(side: ring(BorderSide.none)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.paper,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        hintStyle: AppType.body(16, color: c.inkSoft),
        labelStyle: AppType.body(16, color: c.inkSoft),
        floatingLabelStyle: AppType.body(16, color: c.ink, strong: true),
        errorStyle: AppType.body(14, color: c.holidayText),
        border: field,
        enabledBorder: field,
        focusedBorder: field.copyWith(
          borderSide: BorderSide(color: c.accent, width: 2.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.paper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: shape,
        titleTextStyle: AppType.heading(30, color: c.ink),
        contentTextStyle: AppType.body(16, color: c.ink),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.ink,
        contentTextStyle: AppType.body(15.5, color: c.paper, strong: true),
        shape: shape,
        width: 340,
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 500),
        decoration: BoxDecoration(color: c.ink, borderRadius: corners),
        textStyle: AppType.body(14, color: c.paper),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.onAccent : c.inkSoft,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.accent : c.paperTint,
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        headerHelpStyle: AppType.body(15, color: c.inkSoft),
        headerHeadlineStyle: AppType.heading(32, color: c.ink),
        toggleButtonTextStyle: AppType.label(21, strong: true),
        subHeaderForegroundColor: c.ink,
        weekdayStyle: AppType.label(16, color: c.inkSoft),
        dayStyle: AppType.label(19, strong: true),
        dayShape: WidgetStatePropertyAll(shape),
        yearStyle: AppType.label(19, strong: true),
        yearShape: WidgetStatePropertyAll(shape),
        shape: shape,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.onWall),
    );
  }
}
