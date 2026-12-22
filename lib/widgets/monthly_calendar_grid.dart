import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../models/special_day.dart';
import '../repositories/special_days_repository.dart';

class MonthlyCalendarGrid extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;

    final minYear = SpecialDaysRepository.supportedYears.first;
    final maxYear = SpecialDaysRepository.supportedYears.last;
    final canGoPrev = focusedMonth.year > minYear || focusedMonth.month > 1;
    final canGoNext = focusedMonth.year < maxYear || focusedMonth.month < 12;

    final firstDayOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final leadingEmptyCount = firstDayOfMonth.weekday - 1; // Monday = 0
    final totalCells = ((leadingEmptyCount + daysInMonth + 6) ~/ 7) * 7;

    final isCurrentMonth =
        focusedMonth.year == today.year && focusedMonth.month == today.month;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton.filledTonal(
                  tooltip: 'Önceki Ay',
                  onPressed: canGoPrev
                      ? () => onChangeMonth(
                            DateTime(
                              focusedMonth.year,
                              focusedMonth.month - 1,
                            ),
                          )
                      : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _pickMonthYear(context, minYear, maxYear),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            TurkishDateFormatter.monthAndYear(focusedMonth),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
                if (!isCurrentMonth || selectedDate != today) ...[
                  TextButton(
                    onPressed: () {
                      onChangeMonth(DateTime(today.year, today.month));
                      onSelectDate(today);
                    },
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: const Text('Bugün'),
                  ),
                ],
                IconButton.filledTonal(
                  tooltip: 'Sonraki Ay',
                  onPressed: canGoNext
                      ? () => onChangeMonth(
                            DateTime(
                              focusedMonth.year,
                              focusedMonth.month + 1,
                            ),
                          )
                      : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: List.generate(7, (index) {
                final isWeekend = index >= 5;
                return Expanded(
                  child: Center(
                    child: Text(
                      TurkishDateFormatter.shortWeekdayNames[index],
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isWeekend
                            ? scheme.error.withValues(alpha: 0.85)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                childAspectRatio: 0.92,
              ),
              itemBuilder: (context, index) {
                final dayOffset = index - leadingEmptyCount + 1;
                if (dayOffset < 1 || dayOffset > daysInMonth) {
                  return const SizedBox.shrink();
                }

                final cellDate = DateTime(
                  focusedMonth.year,
                  focusedMonth.month,
                  dayOffset,
                );
                final events = eventsByDate[cellDate] ?? const [];
                final isSelected = cellDate == selectedDate;
                final isToday = cellDate == today;
                final hasOfficialHoliday =
                    events.any((e) => e.isOfficialHoliday);
                final isWeekend = cellDate.weekday >= DateTime.saturday;

                Color? bgColor;
                if (isSelected) {
                  bgColor = scheme.primary;
                } else if (hasOfficialHoliday) {
                  bgColor = AppTheme.paletteFor(
                    events.first.category,
                    brightness,
                  ).container.withValues(alpha: 0.65);
                }

                Color textColor;
                if (isSelected) {
                  textColor = scheme.onPrimary;
                } else if (isToday) {
                  textColor = scheme.primary;
                } else if (isWeekend) {
                  textColor = scheme.error.withValues(alpha: 0.9);
                } else {
                  textColor = scheme.onSurface;
                }

                // Unique category dots (up to 3)
                final distinctCategories = <DayCategory>[];
                for (final e in events) {
                  if (!distinctCategories.contains(e.category)) {
                    distinctCategories.add(e.category);
                  }
                  if (distinctCategories.length == 3) break;
                }

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onSelectDate(cellDate),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(12),
                        border: isToday && !isSelected
                            ? Border.all(color: scheme.primary, width: 1.8)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dayOffset',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight:
                                  isSelected || isToday || events.isNotEmpty
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 6,
                            child: events.isEmpty
                                ? null
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: distinctCategories.map((cat) {
                                      final dotColor = isSelected
                                          ? scheme.onPrimary
                                          : AppTheme.paletteFor(cat, brightness)
                                              .primary;
                                      return Container(
                                        width: 5.5,
                                        height: 5.5,
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 1.2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: dotColor,
                                          shape: BoxShape.circle,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                DayCategory.national,
                DayCategory.religious,
                DayCategory.publicHoliday,
                DayCategory.cultural,
                DayCategory.personal,
              ].map((category) {
                final palette = AppTheme.paletteFor(category, brightness);
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: palette.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      category.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickMonthYear(
    BuildContext context,
    int minYear,
    int maxYear,
  ) async {
    int tempYear = focusedMonth.year;
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Ay ve Yıl Seçin',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        SegmentedButton<int>(
                          showSelectedIcon: false,
                          segments: [
                            for (int y = minYear; y <= maxYear; y++)
                              ButtonSegment(value: y, label: Text('$y')),
                          ],
                          selected: {tempYear},
                          onSelectionChanged: (selection) {
                            setModalState(() => tempYear = selection.first);
                          },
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
                        childAspectRatio: 2.5,
                      ),
                      itemBuilder: (context, index) {
                        final m = index + 1;
                        final isActive = tempYear == focusedMonth.year &&
                            m == focusedMonth.month;
                        return FilledButton.tonal(
                          style: isActive
                              ? FilledButton.styleFrom(
                                  backgroundColor:
                                      Theme.of(context).colorScheme.primary,
                                  foregroundColor:
                                      Theme.of(context).colorScheme.onPrimary,
                                )
                              : null,
                          onPressed: () =>
                              Navigator.pop(context, DateTime(tempYear, m)),
                          child: Text(TurkishDateFormatter.monthName(m)),
                        );
                      },
                    ),
                  ],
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
