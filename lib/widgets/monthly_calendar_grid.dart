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
        ? 'Hicrî: ${hijriStart.monthName} ${hijriStart.year}'
        : 'Hicrî: ${hijriStart.monthName} – ${hijriEnd.monthName} ${hijriEnd.year}';

    final isCurrentMonth =
        focusedMonth.year == today.year && focusedMonth.month == today.month;

    return LayoutBuilder(
      builder: (context, constraints) {
        final showInCellTitles = constraints.maxWidth >= 560;
        final cellHeight = showInCellTitles ? 124.0 : 68.0;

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
                            hijriSpan,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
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
                                    fontSize: showInCellTitles ? 34 : 26,
                                    fontWeight: FontWeight.w800,
                                    color: ed.ink,
                                    height: 1.15,
                                    letterSpacing: -0.6,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: ed.inkSecondary,
                                size: 26,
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
                    padding: const EdgeInsets.symmetric(vertical: 12),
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
                                  : TurkishDateFormatter
                                      .shortWeekdayNames[index],
                              textAlign: showInCellTitles
                                  ? TextAlign.left
                                  : TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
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
                                  color: ed.surfaceMuted.withValues(alpha: 0.5),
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
                            ).container.withValues(alpha: 0.42);
                          }

                          return Expanded(
                            child: Material(
                              color: cellBg,
                              child: InkWell(
                                onTap: () => onSelectDate(cellDate),
                                child: Container(
                                  height: cellHeight,
                                  padding: EdgeInsets.all(
                                    showInCellTitles ? 10 : 6,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      right: col < 6
                                          ? BorderSide(color: ed.line)
                                          : BorderSide.none,
                                      top: isSelected
                                          ? BorderSide(
                                              color: ed.ink,
                                              width: 3,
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
                                                          BorderRadius.circular(
                                                        6,
                                                      ),
                                                    )
                                                  : null,
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Text(
                                                  '$dayNum',
                                                  style: TextStyle(
                                                    fontFamily: ed.monoFamily,
                                                    fontSize: showInCellTitles
                                                        ? 15.5
                                                        : 14,
                                                    fontWeight: isSelected ||
                                                            isToday ||
                                                            events.isNotEmpty
                                                        ? FontWeight.w800
                                                        : FontWeight.w600,
                                                    color: isToday
                                                        ? Colors.white
                                                        : (isWeekend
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
                                                  overflow:
                                                      TextOverflow.ellipsis,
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
                                        const SizedBox(height: 7),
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
                                              maxLines:
                                                  events.length == 1 ? 2 : 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w700,
                                                color: pal.onContainer,
                                                height: 1.25,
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
                                              width: 7,
                                              height: 7,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 1.3,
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
            const SizedBox(height: 16),
            Wrap(
              spacing: 22,
              runSpacing: 10,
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
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ay ve Yıl Seçin',
                        style: TextStyle(
                          fontSize: 22,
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
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () =>
                                      setModalState(() => tempYear = y),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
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
                                        fontSize: 15,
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
                          childAspectRatio: 2.3,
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
                                  color:
                                      isActive ? ed.vermilion : ed.lineStrong,
                                ),
                              ),
                              child: Text(
                                TurkishDateFormatter.monthName(m),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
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
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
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
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ed.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: ed.lineStrong),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.5,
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
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: ed.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: ed.lineStrong),
          ),
          child: Icon(
            icon,
            size: 20,
            color: onTap == null ? ed.line : ed.ink,
          ),
        ),
      ),
    );
  }
}
