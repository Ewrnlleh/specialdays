import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../screens/day_detail_screen.dart';

class SpecialDayCard extends ConsumerWidget {
  final SpecialDay day;
  final bool compact;

  const SpecialDayCard({
    super.key,
    required this.day,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppTheme.paletteFor(day.category, theme.brightness);

    final isFavorite = ref.watch(
      favoritesProvider.select((favs) => favs.contains(day.id)),
    );
    final isPinnedReminder = ref.watch(
      appSettingsProvider.select(
        (s) => s.pinnedReminderIds.contains(day.id),
      ),
    );
    final today = ref.watch(todayDateProvider);
    final relativeText =
        TurkishDateFormatter.relativeDayLabel(day.date, reference: today);
    final daysDiff = TurkishDateFormatter.daysBetween(today, day.date);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DayDetailScreen(day: day),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.all(compact ? 12 : 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: palette.container,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${day.date.day}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: palette.onContainer,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      TurkishDateFormatter.shortMonthName(day.date.month)
                          .toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: palette.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            day.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _RelativePill(
                          label: relativeText,
                          isToday: daysDiff == 0,
                          isUpcomingSoon: daysDiff > 0 && daysDiff <= 7,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${TurkishDateFormatter.weekdayName(day.date)}'
                      '${day.category == DayCategory.religious || day.hijriLabel != null ? ' • ${day.effectiveHijriLabel}' : ''}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 6),
                      Text(
                        day.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _CategoryBadge(
                                icon: palette.icon,
                                label: day.category.label,
                                background: palette.container,
                                foreground: palette.onContainer,
                              ),
                              if (day.holidayDuration.isOfficial)
                                _CategoryBadge(
                                  icon: Icons.verified_rounded,
                                  label: day.holidayDuration ==
                                          HolidayDuration.halfDay
                                      ? 'Yarım Gün Tatil'
                                      : 'Resmî Tatil',
                                  background: AppTheme.paletteFor(
                                    DayCategory.publicHoliday,
                                    theme.brightness,
                                  ).container,
                                  foreground: AppTheme.paletteFor(
                                    DayCategory.publicHoliday,
                                    theme.brightness,
                                  ).onContainer,
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: isPinnedReminder
                              ? 'Özel hatırlatıcı aktif'
                              : 'Özel hatırlatıcı ekle',
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            ref
                                .read(appSettingsProvider.notifier)
                                .togglePinnedReminder(day.id);
                          },
                          icon: Icon(
                            isPinnedReminder
                                ? Icons.notifications_active_rounded
                                : Icons.notifications_none_rounded,
                            size: 20,
                            color: isPinnedReminder
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                        IconButton(
                          tooltip: isFavorite
                              ? 'Favorilerden çıkar'
                              : 'Favorilere ekle',
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            ref
                                .read(favoritesProvider.notifier)
                                .toggleFavorite(day.id);
                          },
                          icon: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 20,
                            color: isFavorite
                                ? Colors.redAccent
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  const _CategoryBadge({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _RelativePill extends StatelessWidget {
  final String label;
  final bool isToday;
  final bool isUpcomingSoon;

  const _RelativePill({
    required this.label,
    required this.isToday,
    required this.isUpcomingSoon,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = isToday
        ? scheme.primary
        : (isUpcomingSoon
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest);
    final fg = isToday
        ? scheme.onPrimary
        : (isUpcomingSoon
            ? scheme.onPrimaryContainer
            : scheme.onSurfaceVariant);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
