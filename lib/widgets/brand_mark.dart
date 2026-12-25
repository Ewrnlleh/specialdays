import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/special_day.dart';
import 'leaf.dart';

/// The site's sign: a small leaf with today's date, red on a day off.
class BrandMark extends StatelessWidget {
  final int day;
  final HolidayDuration duration;

  const BrandMark({super.key, required this.day, required this.duration});

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    return Container(
      width: 32,
      height: 38,
      padding: const EdgeInsets.only(top: 4),
      decoration: ShapeDecoration(color: c.paper, shape: const TornPaper()),
      alignment: Alignment.center,
      child: LeafNumeral(day: day, size: 25, duration: duration),
    );
  }
}
