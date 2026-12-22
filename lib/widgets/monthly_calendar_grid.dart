import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/hijri_converter.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../repositories/special_days_repository.dart';
import 'modern_ui.dart';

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
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final isDark = brightness == Brightness.dark;
    final accent = ref.watch(
      appSettingsProvider.select((s) => s.themeAccent),
    );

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
    final totalCells = ((leadingEmptyCount + daysInMonth + 6) ~/ 7) * 7;

    final hijriStart = HijriConverter.fromGregorian(firstDayOfMonth);
    final hijriEnd = HijriConverter.fromGregorian(lastDayOfMonth);
    final hijriSpan = hijriStart.month == hijriEnd.month
        ? '${hijriStart.monthName} ${hijriStart.year}'
        : '${hijriStart.monthName} – ${hijriEnd.monthName} ${hijriEnd.year}';

    final isCurrentMonth =
        focusedMonth.year == today.year && focusedMonth.month == today.month;

    return BentoCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _NavCircleButton(
                tooltip: 'Önceki Ay',
                icon: Icons.chevron_left_rounded,
                onTap: canGoPrev
                    ? () => onChangeMonth(
                          DateTime(focusedMonth.year, focusedMonth.month - 1),
                        )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _pickMonthYear(context, minYear, maxYear),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              TurkishDateFormatter.monthAndYear(focusedMonth),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.unfold_more_rounded,
                            size: 18,
                            color: scheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hijriSpan,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent.vibrant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!isCurrentMonth || selectedDate != today) ...[
                ModernPill(
                  label: 'Bugün',
                  selected: false,
                  onTap: () {
                    onChangeMonth(DateTime(today.year, today.month));
                    onSelectDate(today);
                  },
                ),
                const SizedBox(width: 8),
              ],
              _NavCircleButton(
                tooltip: 'Sonraki Ay',
                icon: Icons.chevron_right_rounded,
                onTap: canGoNext
                    ? () => onChangeMonth(
                          DateTime(focusedMonth.year, focusedMonth.month + 1),
                        )
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 7),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.03)
                  : const Color(0xFFF6F8FC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: List.generate(7, (index) {
                final isWeekend = index >= 5;
                return Expanded(
                  child: Center(
                    child: Text(
                      TurkishDateFormatter.shortWeekdayNames[index],
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                        color: isWeekend
                            ? const Color(0xFFE11D48)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 0.94,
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
              final hasOfficialHoliday = events.any((e) => e.isOfficialHoliday);
              final isWeekend = cellDate.weekday >= DateTime.saturday;

              Color? bgColor;
              if (!isSelected) {
                if (hasOfficialHoliday) {
                  bgColor = AppTheme.paletteFor(
                    events.first.category,
                    brightness,
                  ).container.withValues(alpha: isDark ? 0.55 : 0.72);
                } else if (events.isNotEmpty) {
                  bgColor = isDark
                      ? Colors.white.withValues(alpha: 0.04)
                      : const Color(0xFFF8FAFC);
                }
              }

              Color textColor;
              if (isSelected) {
                textColor = Colors.white;
              } else if (isToday) {
                textColor = accent.vibrant;
              } else if (hasOfficialHoliday) {
                textColor = AppTheme.paletteFor(
                  events.first.category,
                  brightness,
                ).onContainer;
              } else if (isWeekend) {
                textColor =
                    isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48);
              } else {
                textColor = scheme.onSurface;
              }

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
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onSelectDate(cellDate),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      color: isSelected ? null : bgColor,
                      gradient: isSelected ? accent.gradient : null,
                      borderRadius: BorderRadius.circular(14),
                      border: isToday && !isSelected
                          ? Border.all(color: accent.vibrant, width: 2)
                          : (events.isNotEmpty && !isSelected
                              ? Border.all(
                                  color: AppTheme.paletteFor(
                                    events.first.category,
                                    brightness,
                                  ).primary.withValues(alpha: 0.22),
                                )
                              : null),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: accent.vibrant.withValues(alpha: 0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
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
                                    : FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 5),
                        SizedBox(
                          height: 6,
                          child: events.isEmpty
                              ? null
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: distinctCategories.map((cat) {
                                    final dotColor = isSelected
                                        ? Colors.white
                                        : AppTheme.paletteFor(cat, brightness)
                                            .primary;
                                    return Container(
                                      width: 6,
                                      height: 6,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 1.3,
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
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.03)
                  : const Color(0xFFF6F8FC),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Wrap(
              spacing: 14,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: DayCategory.values.map((category) {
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
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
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
                    Text(
                      'Ay ve Yıl Seçin',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    ModernSegmentedControl<int>(
                      items: [
                        for (int y = minYear; y <= maxYear; y++)
                          (value: y, label: '$y', icon: null),
                      ],
                      selected: tempYear,
                      onChanged: (y) => setModalState(() => tempYear = y),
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

class _NavCircleButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onTap;

  const _NavCircleButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : const Color(0xFFF2F5FA),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 22,
            color: onTap == null
                ? theme.disabledColor
                : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
