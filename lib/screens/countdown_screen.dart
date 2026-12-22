import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/leave_planner.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../repositories/special_days_repository.dart';
import '../widgets/live_countdown_card.dart';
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
    final asyncAll = ref.watch(visibleSpecialDaysProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Geri Sayım'),
      ),
      body: asyncAll.when(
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
                (d) => d.date.year == activePlannerYear && d.isOfficialHoliday,
              )
              .fold<double>(0, (sum, d) => sum + d.holidayDuration.dayCount);

          final leaveOpportunities = LeavePlanner.buildOpportunitiesForYear(
            allDays: allDays,
            year: activePlannerYear,
          );

          final quickTargets = upcoming.take(8).toList(growable: false);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  LiveCountdownCard(snapshot: heroSnapshot),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: quickTargets.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final item = quickTargets[index];
                        final isSelected = selectedTargetId == null
                            ? index == 0
                            : selectedTargetId == item.id;
                        return ChoiceChip(
                          label: Text(item.title),
                          selected: isSelected,
                          onSelected: (_) {
                            ref
                                .read(
                                    selectedCountdownTargetIdProvider.notifier)
                                .state = index == 0 ? null : item.id;
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Kategori Bazlı Yaklaşanlar',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cards = <Widget>[
                        if (nextOfficial != null)
                          _MilestoneTile(
                            heading: 'Sıradaki Resmî Tatil',
                            day: nextOfficial,
                            today: today,
                            category: DayCategory.publicHoliday,
                          ),
                        if (nextReligious != null)
                          _MilestoneTile(
                            heading: 'Sıradaki Dinî Gün',
                            day: nextReligious,
                            today: today,
                            category: DayCategory.religious,
                          ),
                        if (nextNational != null)
                          _MilestoneTile(
                            heading: 'Sıradaki Ulusal Gün',
                            day: nextNational,
                            today: today,
                            category: DayCategory.national,
                          ),
                        _YearlyHolidaySummaryTile(
                          year: activePlannerYear,
                          totalOfficialDays: yearOfficialDays,
                        ),
                      ];

                      final cols = constraints.maxWidth >= 680 ? 4 : 2;
                      const spacing = 12.0;
                      final itemWidth =
                          (constraints.maxWidth - spacing * (cols - 1)) / cols;

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: cards
                            .map((c) => SizedBox(width: itemWidth, child: c))
                            .toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      Icon(
                        Icons.luggage_rounded,
                        size: 20,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Yıllık İzin & Tatil Birleştirme Planlayıcı',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: SpecialDaysRepository.supportedYears.map((y) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('$y Tatil Planı'),
                            selected: activePlannerYear == y,
                            onSelected: (_) {
                              setState(() => _plannerYear = y);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (leaveOpportunities.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Text(
                          '$activePlannerYear yılı için hesaplanabilir blok resmî tatil bulunamadı.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else
                    ...leaveOpportunities.map(
                      (opp) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        opp.title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: opp.requiredLeaveDays == 0
                                            ? scheme.primaryContainer
                                            : scheme.tertiaryContainer,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        opp.requiredLeaveDays == 0
                                            ? 'İzinsiz ${opp.vacationBadge}'
                                            : '${opp.leaveBadge} → ${opp.vacationBadge}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: opp.requiredLeaveDays == 0
                                              ? scheme.onPrimaryContainer
                                              : scheme.onTertiaryContainer,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  opp.dateRangeLabel,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  opp.explanation,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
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

class _MilestoneTile extends StatelessWidget {
  final String heading;
  final SpecialDay day;
  final DateTime today;
  final DayCategory category;

  const _MilestoneTile({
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
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: palette.container,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(palette.icon, size: 16, color: palette.primary),
                  ),
                  const Spacer(),
                  Text(
                    remaining == 0 ? 'Bugün' : '$remaining gün',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: palette.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                heading,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                day.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                TurkishDateFormatter.fullDate(day.date),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _YearlyHolidaySummaryTile extends StatelessWidget {
  final int year;
  final double totalOfficialDays;

  const _YearlyHolidaySummaryTile({
    required this.year,
    required this.totalOfficialDays,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final formatted = totalOfficialDays == totalOfficialDays.roundToDouble()
        ? '${totalOfficialDays.toInt()} Gün'
        : '$totalOfficialDays Gün';

    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.calendar_month_rounded,
                size: 16,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '$year Toplam Resmî Tatil',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatted,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Arefe yarım günleri dahil',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
