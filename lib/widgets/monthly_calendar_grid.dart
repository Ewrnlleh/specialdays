import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/hijri_converter.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../repositories/special_days_repository.dart';

class MonthlyCalendarGrid extends ConsumerWidget {
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final DateTime today;
  final Map<DateTime, List<SpecialDay>> eventsByDate;
  final ValueChanged<DateTime> onSelectDate;
  final ValueChanged<DateTime> onChangeMonth;

  const MonthlyCalendarGrid({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.today,
    required this.eventsByDate,
    required this.onSelectDate,
    required this.onChangeMonth,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final isDark = brightness == Brightness.dark;
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);

    final minYear = SpecialDaysRepository.supportedYears.first;
    final maxYear = SpecialDaysRepository.supportedYears.last;
    final canGoPrev = focusedMonth.year > minYear || focusedMonth.month > 1;
    final canGoNext = focusedMonth.year < maxYear || focusedMonth.month < 12;

    final firstDayOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final lastDayOfMonth =
        DateTime(focusedMonth.year, focusedMonth.month, daysInMonth);
    final leadingEmptyCount = firstDayOfMonth.weekday - 1;
    final rowCount = (leadingEmptyCount + daysInMonth + 6) ~/ 7;

    final hijriStart = HijriConverter.fromGregorian(firstDayOfMonth);
    final hijriEnd = HijriConverter.fromGregorian(lastDayOfMonth);
    final hijriSpan = hijriStart.month == hijriEnd.month
        ? '${hijriStart.monthName} ${hijriStart.year}'
        : '${hijriStart.monthName} – ${hijriEnd.monthName} ${hijriEnd.year}';

    final isOnToday = focusedMonth.year == today.year &&
        focusedMonth.month == today.month &&
        selectedDate == today;

    return LayoutBuilder(
      builder: (context, constraints) {
        final showInCellTitles = constraints.maxWidth >= 560;
        final cellHeight = showInCellTitles ? 122.0 : 66.0;

        return Container(
          decoration: BoxDecoration(
            color: ed.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ed.line),
            boxShadow: AppTheme.softShadow(brightness),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: showInCellTitles ? 22 : 14,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            _pickMonthYear(context, ed, minYear, maxYear),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 6,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      TurkishDateFormatter.monthAndYear(
                                        focusedMonth,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: showInCellTitles ? 28 : 22,
                                        fontWeight: FontWeight.w800,
                                        color: ed.ink,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.unfold_more_rounded,
                                    color: ed.inkMuted,
                                    size: 20,
                                  ),
                                ],
                              ),
                              if (showInCellTitles)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ed.track,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    hijriSpan,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: ed.inkSecondary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: ed.track,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: ed.line),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _NavIconBtn(
                            ed: ed,
                            tooltip: 'Önceki Ay',
                            icon: Icons.chevron_left_rounded,
                            onTap: canGoPrev
                                ? () => onChangeMonth(
                                      DateTime(
                                        focusedMonth.year,
                                        focusedMonth.month - 1,
                                      ),
                                    )
                                : null,
                          ),
                          Container(width: 1, height: 22, color: ed.line),
                          InkWell(
                            onTap: isOnToday
                                ? null
                                : () {
                                    onChangeMonth(
                                      DateTime(today.year, today.month),
                                    );
                                    onSelectDate(today);
                                  },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 9,
                              ),
                              child: Text(
                                'Bugün',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: isOnToday ? ed.inkMuted : ed.ink,
                                ),
                              ),
                            ),
                          ),
                          Container(width: 1, height: 22, color: ed.line),
                          _NavIconBtn(
                            ed: ed,
                            tooltip: 'Sonraki Ay',
                            icon: Icons.chevron_right_rounded,
                            onTap: canGoNext
                                ? () => onChangeMonth(
                                      DateTime(
                                        focusedMonth.year,
                                        focusedMonth.month + 1,
                                      ),
                                    )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: ed.surfaceMuted,
                  border: Border.symmetric(
                    horizontal: BorderSide(color: ed.line),
                  ),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: List.generate(7, (index) {
                    final isWeekend = index >= 5;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: showInCellTitles ? 12 : 0,
                        ),
                        child: Text(
                          showInCellTitles
                              ? TurkishDateFormatter.weekdayNames[index]
                              : TurkishDateFormatter.shortWeekdayNames[index],
                          textAlign: showInCellTitles
                              ? TextAlign.left
                              : TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isWeekend ? ed.vermilion : ed.inkMuted,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              for (int row = 0; row < rowCount; row++)
                Container(
                  decoration: BoxDecoration(
                    border: row < rowCount - 1
                        ? Border(bottom: BorderSide(color: ed.line))
                        : null,
                  ),
                  child: Row(
                    children: List.generate(7, (col) {
                      final index = row * 7 + col;
                      final dayNum = index - leadingEmptyCount + 1;
                      final isValid = dayNum >= 1 && dayNum <= daysInMonth;
                      final isWeekendCol = col >= 5;

                      final weekendBg = isDark
                          ? const Color(0xFF0E1420)
                          : const Color(0xFFFAFBFD);

                      if (!isValid) {
                        return Expanded(
                          child: Container(
                            height: cellHeight,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF0C111B)
                                  : const Color(0xFFF6F8FB),
                              border: col < 6
                                  ? Border(right: BorderSide(color: ed.line))
                                  : null,
                            ),
                          ),
                        );
                      }

                      final cellDate = DateTime(
                        focusedMonth.year,
                        focusedMonth.month,
                        dayNum,
                      );
                      final events = eventsByDate[cellDate] ?? const [];
                      final isSelected = cellDate == selectedDate;
                      final isToday = cellDate == today;
                      final isOfficial = events.any((e) => e.isOfficialHoliday);

                      Color cellBg = isWeekendCol ? weekendBg : ed.surface;
                      if (isOfficial) {
                        cellBg = AppTheme.paletteFor(
                          events.first.category,
                          brightness,
                        ).container.withValues(alpha: isDark ? 0.45 : 0.65);
                      }
                      if (isSelected) {
                        cellBg = isDark
                            ? const Color(0xFF1A2436)
                            : const Color(0xFFF1F5F9);
                      }

                      return Expanded(
                        child: Material(
                          color: cellBg,
                          child: InkWell(
                            onTap: () => onSelectDate(cellDate),
                            child: Container(
                              height: cellHeight,
                              padding: EdgeInsets.all(
                                showInCellTitles ? 10 : 5,
                              ),
                              foregroundDecoration: isSelected
                                  ? BoxDecoration(
                                      border: Border.all(
                                        color: ed.ink,
                                        width: 2,
                                      ),
                                    )
                                  : null,
                              decoration: BoxDecoration(
                                border: col < 6
                                    ? Border(right: BorderSide(color: ed.line))
                                    : null,
                              ),
                              child: Column(
                                crossAxisAlignment: showInCellTitles
                                    ? CrossAxisAlignment.start
                                    : CrossAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisAlignment: showInCellTitles
                                        ? MainAxisAlignment.spaceBetween
                                        : MainAxisAlignment.center,
                                    children: [
                                      Flexible(
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal:
                                                showInCellTitles ? 7 : 3,
                                            vertical: 2.5,
                                          ),
                                          decoration: isToday
                                              ? BoxDecoration(
                                                  color: ed.vermilion,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                )
                                              : null,
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              '$dayNum',
                                              style: TextStyle(
                                                fontFamily: ed.monoFamily,
                                                fontSize: showInCellTitles
                                                    ? 15
                                                    : 13.5,
                                                fontWeight: isSelected ||
                                                        isToday ||
                                                        events.isNotEmpty
                                                    ? FontWeight.w800
                                                    : FontWeight.w600,
                                                color: isToday
                                                    ? Colors.white
                                                    : (isWeekendCol
                                                        ? ed.vermilion
                                                        : ed.ink),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (showInCellTitles && isOfficial)
                                        Flexible(
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              left: 4,
                                            ),
                                            child: Text(
                                              'Tatil',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w800,
                                                color: ed.vermilion,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (showInCellTitles &&
                                      events.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    ...events.take(2).map((ev) {
                                      final pal = AppTheme.paletteFor(
                                        ev.category,
                                        brightness,
                                      );
                                      return Container(
                                        width: double.infinity,
                                        margin: const EdgeInsets.only(
                                          bottom: 4,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: pal.container,
                                          borderRadius:
                                              BorderRadius.circular(5),
                                          border: Border(
                                            left: BorderSide(
                                              color: pal.primary,
                                              width: 3,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          ev.title,
                                          maxLines: events.length == 1 ? 2 : 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: pal.onContainer,
                                            height: 1.22,
                                          ),
                                        ),
                                      );
                                    }),
                                  ] else if (!showInCellTitles &&
                                      events.isNotEmpty) ...[
                                    const Spacer(),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: events.take(3).map((ev) {
                                        final pal = AppTheme.paletteFor(
                                          ev.category,
                                          brightness,
                                        );
                                        return Container(
                                          width: 6,
                                          height: 6,
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 1.2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: pal.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: showInCellTitles ? 22 : 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: ed.surfaceMuted,
                  border: Border(top: BorderSide(color: ed.line)),
                ),
                child: Wrap(
                  spacing: 20,
                  runSpacing: 8,
                  children: [
                    _LegendDot(
                      color: AppTheme.paletteFor(
                        DayCategory.national,
                        brightness,
                      ).primary,
                      label: 'Ulusal Bayram',
                      ed: ed,
                    ),
                    _LegendDot(
                      color: AppTheme.paletteFor(
                        DayCategory.publicHoliday,
                        brightness,
                      ).primary,
                      label: 'Resmî Tatil',
                      ed: ed,
                    ),
                    _LegendDot(
                      color: AppTheme.paletteFor(
                        DayCategory.religious,
                        brightness,
                      ).primary,
                      label: 'Dinî Gün',
                      ed: ed,
                    ),
                    _LegendDot(
                      color: AppTheme.paletteFor(
                        DayCategory.personal,
                        brightness,
                      ).primary,
                      label: 'Kişisel',
                      ed: ed,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickMonthYear(
    BuildContext context,
    EditorialStyle ed,
    int minYear,
    int maxYear,
  ) async {
    int tempYear = focusedMonth.year;
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              backgroundColor: ed.surface,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: ed.lineStrong),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ay ve Yıl Seçin',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: ed.ink,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          for (int y = minYear; y <= maxYear; y++)
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: y < maxYear ? 6 : 0,
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(9),
                                  onTap: () =>
                                      setModalState(() => tempYear = y),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: tempYear == y ? ed.ink : ed.track,
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Text(
                                      '$y',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: ed.monoFamily,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: tempYear == y
                                            ? ed.paper
                                            : ed.inkSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 12,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 2.35,
                        ),
                        itemBuilder: (context, index) {
                          final m = index + 1;
                          final isActive = tempYear == focusedMonth.year &&
                              m == focusedMonth.month;
                          return InkWell(
                            borderRadius: BorderRadius.circular(9),
                            onTap: () =>
                                Navigator.pop(context, DateTime(tempYear, m)),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isActive ? ed.vermilion : ed.surface,
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: isActive ? ed.vermilion : ed.line,
                                ),
                              ),
                              child: Text(
                                TurkishDateFormatter.monthName(m),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: isActive ? Colors.white : ed.ink,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (picked != null) {
      onChangeMonth(picked);
    }
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final EditorialStyle ed;

  const _LegendDot({
    required this.color,
    required this.label,
    required this.ed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ed.inkSecondary,
          ),
        ),
      ],
    );
  }
}

class _NavIconBtn extends StatelessWidget {
  final EditorialStyle ed;
  final String tooltip;
  final IconData icon;
  final VoidCallback? onTap;

  const _NavIconBtn({
    required this.ed,
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 20,
            color: onTap == null ? ed.inkMuted.withValues(alpha: 0.4) : ed.ink,
          ),
        ),
      ),
    );
  }
}
