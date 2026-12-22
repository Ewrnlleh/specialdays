import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../screens/day_detail_screen.dart';
import 'modern_ui.dart';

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
    final isDark = theme.brightness == Brightness.dark;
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

    return BentoCard(
      padding: EdgeInsets.all(compact ? 12 : 15),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DayDetailScreen(day: day),
          ),
        );
      },
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                gradient: palette.gradient,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 58,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              decoration: BoxDecoration(
                color: palette.container.withValues(alpha: isDark ? 0.7 : 0.85),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: palette.primary.withValues(alpha: 0.18),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${day.date.day}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: palette.onContainer,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    TurkishDateFormatter.shortMonthName(day.date.month)
                        .toUpperCase(),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: palette.primary,
                      letterSpacing: 0.6,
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
                            letterSpacing: -0.2,
                            height: 1.22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _RelativePill(
                        label: relativeText,
                        isToday: daysDiff == 0,
                        isUpcomingSoon: daysDiff > 0 && daysDiff <= 7,
                        accentColor: palette.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        Icons.event_rounded,
                        size: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${TurkishDateFormatter.weekdayName(day.date)}'
                          ' • ${day.effectiveHijriLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 7),
                    Text(
                      day.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.9),
                        height: 1.4,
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
                            _MicroBadge(
                              icon: palette.icon,
                              label: day.category.label,
                              background: palette.container,
                              foreground: palette.onContainer,
                            ),
                            if (day.holidayDuration.isOfficial)
                              _MicroBadge(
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
                      _QuickActionIcon(
                        tooltip: isPinnedReminder
                            ? 'Özel hatırlatıcı aktif'
                            : 'Özel hatırlatıcı ekle',
                        icon: isPinnedReminder
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_none_rounded,
                        active: isPinnedReminder,
                        activeColor: scheme.primary,
                        onTap: () {
                          ref
                              .read(appSettingsProvider.notifier)
                              .togglePinnedReminder(day.id);
                        },
                      ),
                      const SizedBox(width: 4),
                      _QuickActionIcon(
                        tooltip: isFavorite
                            ? 'Favorilerden çıkar'
                            : 'Favorilere ekle',
                        icon: isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        active: isFavorite,
                        activeColor: const Color(0xFFE11D48),
                        onTap: () {
                          ref
                              .read(favoritesProvider.notifier)
                              .toggleFavorite(day.id);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionIcon extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _QuickActionIcon({
    required this.tooltip,
    required this.icon,
    required this.active,
    required this.activeColor,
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
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: active
                ? activeColor.withValues(alpha: 0.14)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : const Color(0xFFF4F7FB)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 17,
            color: active ? activeColor : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _MicroBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  const _MicroBadge({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: foreground),
          const SizedBox(width: 4.5),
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
  final Color accentColor;

  const _RelativePill({
    required this.label,
    required this.isToday,
    required this.isUpcomingSoon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = isToday
        ? accentColor
        : (isUpcomingSoon
            ? accentColor.withValues(alpha: 0.14)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.65));
    final fg = isToday
        ? Colors.white
        : (isUpcomingSoon ? accentColor : scheme.onSurfaceVariant);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}
