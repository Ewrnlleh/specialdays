import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/special_day.dart';

/// Morning above, afternoon below, with a hard line between them.
LinearGradient halfDayFill(Color morning, Color afternoon) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [morning, morning, afternoon, afternoon],
      stops: const [0, 0.5, 0.5, 1],
    );

/// A date the way the month prints it: white on red for a day off, half red
/// for a half day, otherwise with a bar in the colour of each kind of day.
class DateTile extends StatelessWidget {
  final int day;
  final HolidayDuration duration;
  final List<Color> bars;
  final double? width;
  final double height;
  final bool isToday;

  const DateTile({
    super.key,
    required this.day,
    this.duration = HolidayDuration.none,
    this.bars = const [],
    this.width,
    this.height = 46,
    this.isToday = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final off = duration == HolidayDuration.fullDay;
    final half = duration == HolidayDuration.halfDay;
    final number = DateNumber(
      day: day,
      size: 26,
      isToday: isToday,
      onRed: off,
      color: off ? c.onHoliday : c.ink,
    );
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: off ? c.holiday : null,
        gradient: half ? halfDayFill(c.paper, c.holiday) : null,
        border: half ? Border.all(color: c.holiday, width: 1.5) : null,
      ),
      // On a half day the number stays in the white half, above the red one.
      alignment: half && !isToday ? const Alignment(0, -0.84) : null,
      child: half && !isToday
          ? number
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                number,
                if (bars.isNotEmpty) ...[
                  SizedBox(height: isToday ? 3 : 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final color in bars.take(2))
                        Container(
                          width: 15,
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          color: color,
                        ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}

/// The number of a day; today's is set in a filled square.
class DateNumber extends StatelessWidget {
  final int day;
  final double size;
  final Color color;
  final bool isToday;
  final bool onRed;
  final bool faint;

  const DateNumber({
    super.key,
    required this.day,
    required this.size,
    required this.color,
    this.isToday = false,
    this.onRed = false,
    this.faint = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final (ground, ink) =
        onRed ? (c.onHoliday, c.holiday) : (c.accent, c.onAccent);
    final number = Text(
      '$day',
      textScaler: TextScaler.noScaling,
      style: AppType.numeral(size, color: isToday ? ink : color)
          .copyWith(fontWeight: faint ? FontWeight.w500 : null),
    );
    if (!isToday) return number;
    return Container(
      width: size * 1.3,
      height: size * 1.12,
      alignment: Alignment.center,
      color: ground,
      child: number,
    );
  }
}
