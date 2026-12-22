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

    final isCurrentMonth =
        focusedMonth.year == today.year && focusedMonth.month == today.month;

    return LayoutBuilder(
      builder: (context, constraints) {
        final showInCellTitles = constraints.maxWidth >= 560;
        final cellHeight = showInCellTitles ? 104.0 : 62.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _pickMonthYear(context, ed, minYear, maxYear),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hijriSpan.toUpperCase(),
                            style: TextStyle(
                              fontFamily: ed.monoFamily,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: ed.vermilion,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  TurkishDateFormatter.monthAndYear(
                                    focusedMonth,
                                  ),
                                  style: TextStyle(
                                    fontFamily: ed.serifFamily,
                                    fontSize: showInCellTitles ? 34 : 26,
                                    fontWeight: FontWeight.w700,
                                    color: ed.ink,
                                    height: 1.1,
                                    letterSpacing: -0.6,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: ed.inkMuted,
                                size: 22,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (!isCurrentMonth || selectedDate != today) ...[
                  _HeaderActionBtn(
                    ed: ed,
                    label: 'Bugün',
                    onTap: () {
                      onChangeMonth(DateTime(today.year, today.month));
                      onSelectDate(today);
                    },
                  ),
                  const SizedBox(width: 8),
                ],
                _ArrowSquareBtn(
                  ed: ed,
                  tooltip: 'Önceki Ay',
                  icon: Icons.west_rounded,
                  onTap: canGoPrev
                      ? () => onChangeMonth(
                            DateTime(
                              focusedMonth.year,
                              focusedMonth.month - 1,
                            ),
                          )
                      : null,
                ),
                const SizedBox(width: 6),
                _ArrowSquareBtn(
                  ed: ed,
                  tooltip: 'Sonraki Ay',
                  icon: Icons.east_rounded,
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
            const SizedBox(height: 18),
            Container(
              decoration: BoxDecoration(
                color: ed.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ed.lineStrong),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: ed.surfaceMuted,
                      border: Border(bottom: BorderSide(color: ed.lineStrong)),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 11),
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
                                      .toUpperCase()
                                  : TurkishDateFormatter
                                      .shortWeekdayNames[index]
                                      .toUpperCase(),
                              textAlign: showInCellTitles
                                  ? TextAlign.left
                                  : TextAlign.center,
                              style: TextStyle(
                                fontFamily: ed.monoFamily,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color:
                                    isWeekend ? ed.vermilion : ed.inkSecondary,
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

                          if (!isValid) {
                            return Expanded(
                              child: Container(
                                height: cellHeight,
                                decoration: BoxDecoration(
                                  color:
                                      ed.surfaceMuted.withValues(alpha: 0.45),
                                  border: col < 6
                                      ? Border(
                                          right: BorderSide(color: ed.line),
                                        )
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
                          final isOfficial =
                              events.any((e) => e.isOfficialHoliday);
                          final isWeekend =
                              cellDate.weekday >= DateTime.saturday;

                          Color cellBg = ed.surface;
                          if (isSelected) {
                            cellBg = ed.surfaceMuted;
                          } else if (isOfficial) {
                            cellBg = AppTheme.paletteFor(
                              events.first.category,
                              brightness,
                            ).container.withValues(alpha: 0.38);
                          }

                          return Expanded(
                            child: Material(
                              color: cellBg,
                              child: InkWell(
                                onTap: () => onSelectDate(cellDate),
                                child: Container(
                                  height: cellHeight,
                                  padding: EdgeInsets.all(
                                    showInCellTitles ? 9 : 5,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      right: col < 6
                                          ? BorderSide(color: ed.line)
                                          : BorderSide.none,
                                      top: isSelected
                                          ? BorderSide(
                                              color: ed.ink,
                                              width: 2.5,
                                            )
                                          : BorderSide.none,
                                    ),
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
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: isToday
                                                ? BoxDecoration(
                                                    color: ed.vermilion,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      5,
                                                    ),
                                                  )
                                                : null,
                                            child: Text(
                                              dayNum.toString().padLeft(2, '0'),
                                              style: TextStyle(
                                                fontFamily: ed.monoFamily,
                                                fontSize: 13.5,
                                                fontWeight: isSelected ||
                                                        isToday ||
                                                        events.isNotEmpty
                                                    ? FontWeight.w800
                                                    : FontWeight.w500,
                                                color: isToday
                                                    ? Colors.white
                                                    : (isWeekend
                                                        ? ed.vermilion
                                                        : ed.ink),
                                              ),
                                            ),
                                          ),
                                          if (showInCellTitles && isOfficial)
                                            Text(
                                              'TATİL',
                                              style: TextStyle(
                                                fontFamily: ed.monoFamily,
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w800,
                                                color: ed.vermilion,
                                                letterSpacing: 0.5,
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
                                              horizontal: 6,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: pal.container,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              border: Border(
                                                left: BorderSide(
                                                  color: pal.primary,
                                                  width: 2.5,
                                                ),
                                              ),
                                            ),
                                            child: Text(
                                              ev.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                                color: pal.onContainer,
                                                height: 1.15,
                                              ),
                                            ),
                                          );
                                        }),
                                        if (events.length > 2)
                                          Text(
                                            '+${events.length - 2} daha',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: ed.inkMuted,
                                            ),
                                          ),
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
                                              margin:
                                                  const EdgeInsets.symmetric(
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
                ],
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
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
                  label: 'Dinî Gün & Kandil',
                  ed: ed,
                ),
                _LegendDot(
                  color: AppTheme.paletteFor(
                    DayCategory.cultural,
                    brightness,
                  ).primary,
                  label: 'Özel & Anma Günü',
                  ed: ed,
                ),
                _LegendDot(
                  color: AppTheme.paletteFor(
                    DayCategory.personal,
                    brightness,
                  ).primary,
                  label: 'Kişisel Gün',
                  ed: ed,
                ),
              ],
            ),
          ],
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
                borderRadius: BorderRadius.circular(14),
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
                          fontFamily: ed.serifFamily,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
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
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () =>
                                      setModalState(() => tempYear = y),
                                  child: Container(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 9),
                                    decoration: BoxDecoration(
                                      color: tempYear == y
                                          ? ed.ink
                                          : ed.surfaceMuted,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '$y',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: ed.monoFamily,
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
                      const SizedBox(height: 16),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 12,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 2.4,
                        ),
                        itemBuilder: (context, index) {
                          final m = index + 1;
                          final isActive = tempYear == focusedMonth.year &&
                              m == focusedMonth.month;
                          return InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () =>
                                Navigator.pop(context, DateTime(tempYear, m)),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isActive ? ed.vermilion : ed.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isActive ? ed.vermilion : ed.line,
                                ),
                              ),
                              child: Text(
                                TurkishDateFormatter.monthName(m),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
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
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: ed.inkSecondary,
          ),
        ),
      ],
    );
  }
}

class _HeaderActionBtn extends StatelessWidget {
  final EditorialStyle ed;
  final String label;
  final VoidCallback onTap;

  const _HeaderActionBtn({
    required this.ed,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ed.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: ed.lineStrong),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: ed.ink,
          ),
        ),
      ),
    );
  }
}

class _ArrowSquareBtn extends StatelessWidget {
  final EditorialStyle ed;
  final String tooltip;
  final IconData icon;
  final VoidCallback? onTap;

  const _ArrowSquareBtn({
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
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: ed.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: ed.lineStrong),
          ),
          child: Icon(
            icon,
            size: 18,
            color: onTap == null ? ed.line : ed.ink,
          ),
        ),
      ),
    );
  }
}
