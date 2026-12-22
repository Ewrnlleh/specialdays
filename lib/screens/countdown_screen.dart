import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/leave_planner.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../repositories/special_days_repository.dart';
import '../widgets/live_countdown_card.dart';
import '../widgets/modern_ui.dart';
import 'day_detail_screen.dart';

class CountdownScreen extends ConsumerStatefulWidget {
  const CountdownScreen({super.key});

  @override
  ConsumerState<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends ConsumerState<CountdownScreen> {
  int? _plannerYear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final upcoming = ref.watch(upcomingDaysProvider);
    final heroSnapshot = ref.watch(heroCountdownSnapshotProvider);
    final selectedTargetId = ref.watch(selectedCountdownTargetIdProvider);
    final today = ref.watch(todayDateProvider);
    final accent = ref.watch(
      appSettingsProvider.select((s) => s.themeAccent),
    );
    final asyncAll = ref.watch(visibleSpecialDaysProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Geri Sayım'),
      ),
      body: AmbientBackground(
        child: asyncAll.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Hata: $err')),
          data: (allDays) {
            if (upcoming.isEmpty || heroSnapshot == null) {
              return const Center(
                child: Text('Yaklaşan özel gün bulunamadı.'),
              );
            }

            final nextOfficial = _firstWhereOrNull(
              upcoming,
              (d) => d.isOfficialHoliday,
            );
            final nextReligious = _firstWhereOrNull(
              upcoming,
              (d) => d.category == DayCategory.religious,
            );
            final nextNational = _firstWhereOrNull(
              upcoming,
              (d) => d.category == DayCategory.national,
            );

            final defaultYear = upcoming.first.date.year;
            final activePlannerYear = _plannerYear ?? defaultYear;
            final yearOfficialDays = allDays
                .where(
                  (d) =>
                      d.date.year == activePlannerYear && d.isOfficialHoliday,
                )
                .fold<double>(0, (sum, d) => sum + d.holidayDuration.dayCount);

            final officialDateSet = allDays
                .where(
                  (d) =>
                      d.date.year == activePlannerYear && d.isOfficialHoliday,
                )
                .map((d) => d.normalizedDate)
                .toSet();

            final leaveOpportunities = LeavePlanner.buildOpportunitiesForYear(
              allDays: allDays,
              year: activePlannerYear,
            );

            final quickTargets = upcoming.take(8).toList(growable: false);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    LiveCountdownCard(snapshot: heroSnapshot),
                    const SizedBox(height: 14),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(quickTargets.length, (index) {
                          final item = quickTargets[index];
                          final isSelected = selectedTargetId == null
                              ? index == 0
                              : selectedTargetId == item.id;
                          final itemColor = AppTheme.paletteFor(
                            item.category,
                            theme.brightness,
                          ).primary;

                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ModernPill(
                              label: item.title,
                              selected: isSelected,
                              accentColor: itemColor,
                              onTap: () {
                                ref
                                    .read(
                                      selectedCountdownTargetIdProvider
                                          .notifier,
                                    )
                                    .state = index == 0 ? null : item.id;
                              },
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Kategori Bazlı Yaklaşanlar',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cards = <Widget>[
                          if (nextOfficial != null)
                            _BentoMilestoneTile(
                              heading: 'Sıradaki Resmî Tatil',
                              day: nextOfficial,
                              today: today,
                              category: DayCategory.publicHoliday,
                            ),
                          if (nextReligious != null)
                            _BentoMilestoneTile(
                              heading: 'Sıradaki Dinî Gün',
                              day: nextReligious,
                              today: today,
                              category: DayCategory.religious,
                            ),
                          if (nextNational != null)
                            _BentoMilestoneTile(
                              heading: 'Sıradaki Ulusal Gün',
                              day: nextNational,
                              today: today,
                              category: DayCategory.national,
                            ),
                          _YearlyHolidaySummaryTile(
                            year: activePlannerYear,
                            totalOfficialDays: yearOfficialDays,
                            accentColor: accent.vibrant,
                          ),
                        ];

                        final cols = constraints.maxWidth >= 680 ? 4 : 2;
                        const spacing = 12.0;
                        final itemWidth =
                            (constraints.maxWidth - spacing * (cols - 1)) /
                                cols;

                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: cards
                              .map((c) => SizedBox(width: itemWidth, child: c))
                              .toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        SquircleIconBadge(
                          icon: Icons.luggage_rounded,
                          color: accent.vibrant,
                          size: 34,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Yıllık İzin & Tatil Birleştirme Planlayıcı',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: SpecialDaysRepository.supportedYears.map((y) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ModernPill(
                              label: '$y Tatil Planı',
                              selected: activePlannerYear == y,
                              accentColor: accent.vibrant,
                              onTap: () => setState(() => _plannerYear = y),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (leaveOpportunities.isEmpty)
                      BentoCard(
                        child: Text(
                          '$activePlannerYear yılı için hesaplanabilir blok resmî tatil bulunamadı.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      ...leaveOpportunities.map(
                        (opp) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _LeaveOpportunityBentoCard(
                            opportunity: opp,
                            officialDates: officialDateSet,
                            accentColor: accent.vibrant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  SpecialDay? _firstWhereOrNull(
    List<SpecialDay> items,
    bool Function(SpecialDay) test,
  ) {
    for (final item in items) {
      if (test(item)) return item;
    }
    return null;
  }
}

class _LeaveOpportunityBentoCard extends StatelessWidget {
  final LeaveOpportunity opportunity;
  final Set<DateTime> officialDates;
  final Color accentColor;

  const _LeaveOpportunityBentoCard({
    required this.opportunity,
    required this.officialDates,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final spanDays = TurkishDateFormatter.daysBetween(
          opportunity.startDate,
          opportunity.endDate,
        ) +
        1;

    final daysList = List.generate(
      spanDays.clamp(1, 12),
      (i) => DateTime(
        opportunity.startDate.year,
        opportunity.startDate.month,
        opportunity.startDate.day + i,
      ),
    );

    return BentoCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      opportunity.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      opportunity.dateRangeLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: opportunity.requiredLeaveDays == 0
                      ? const Color(0xFF059669).withValues(alpha: 0.14)
                      : const Color(0xFFD97706).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  opportunity.requiredLeaveDays == 0
                      ? 'İzinsiz ${opportunity.vacationBadge}'
                      : '${opportunity.leaveBadge} → ${opportunity.vacationBadge}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: opportunity.requiredLeaveDays == 0
                        ? (isDark
                            ? const Color(0xFF34D399)
                            : const Color(0xFF047857))
                        : (isDark
                            ? const Color(0xFFFBBF24)
                            : const Color(0xFFB45309)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: daysList.map((d) {
                final isOfficial = officialDates.contains(d);
                final isWeekend = d.weekday >= DateTime.saturday;

                final Color pillBg;
                final Color pillFg;
                final String tag;
                if (isOfficial) {
                  pillBg = const Color(0xFF059669).withValues(alpha: 0.15);
                  pillFg = isDark
                      ? const Color(0xFF34D399)
                      : const Color(0xFF047857);
                  tag = 'Tatil';
                } else if (isWeekend) {
                  pillBg = isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : const Color(0xFFF1F5F9);
                  pillFg = scheme.onSurfaceVariant;
                  tag = 'H.Sonu';
                } else {
                  pillBg = const Color(0xFFF59E0B).withValues(alpha: 0.18);
                  pillFg = isDark
                      ? const Color(0xFFFBBF24)
                      : const Color(0xFFB45309);
                  tag = 'İzin';
                }

                return Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${d.day} ${TurkishDateFormatter.shortWeekdayNames[d.weekday - 1]}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: pillFg,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tag,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: pillFg.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            opportunity.explanation,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _BentoMilestoneTile extends StatelessWidget {
  final String heading;
  final SpecialDay day;
  final DateTime today;
  final DayCategory category;

  const _BentoMilestoneTile({
    required this.heading,
    required this.day,
    required this.today,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppTheme.paletteFor(category, theme.brightness);
    final remaining = TurkishDateFormatter.daysBetween(today, day.date);

    return BentoCard(
      padding: EdgeInsets.zero,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DayDetailScreen(day: day),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned(
              right: -12,
              bottom: -12,
              child: IgnorePointer(
                child: Icon(
                  palette.icon,
                  size: 72,
                  color: palette.primary.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SquircleIconBadge(
                        icon: palette.icon,
                        color: palette.primary,
                        size: 34,
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: palette.container,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          remaining == 0 ? 'Bugün' : '$remaining gün',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: palette.onContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    heading,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    day.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.22,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    TurkishDateFormatter.fullDate(day.date),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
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

class _YearlyHolidaySummaryTile extends StatelessWidget {
  final int year;
  final double totalOfficialDays;
  final Color accentColor;

  const _YearlyHolidaySummaryTile({
    required this.year,
    required this.totalOfficialDays,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatted = totalOfficialDays == totalOfficialDays.roundToDouble()
        ? '${totalOfficialDays.toInt()} Gün'
        : '$totalOfficialDays Gün';

    return BentoCard(
      padding: const EdgeInsets.all(16),
      color: accentColor.withValues(
        alpha: theme.brightness == Brightness.dark ? 0.16 : 0.08,
      ),
      border: Border.all(
        color: accentColor.withValues(alpha: 0.25),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SquircleIconBadge(
            icon: Icons.calendar_month_rounded,
            color: accentColor,
            size: 34,
          ),
          const SizedBox(height: 16),
          Text(
            '$year Toplam Resmî Tatil',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            formatted,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Arefe yarım günleri dahil',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
