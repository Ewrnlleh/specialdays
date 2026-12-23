import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/leave_planner.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../widgets/live_countdown_card.dart';
import '../widgets/modern_ui.dart';
import 'day_detail_screen.dart';

class CountdownScreen extends ConsumerWidget {
  const CountdownScreen({super.key});

  static const List<DayFilter> _cleanFilters = [
    DayFilter.all,
    DayFilter.officialHolidays,
    DayFilter.national,
    DayFilter.religious,
    DayFilter.personal,
  ];

  void _openDayModal(BuildContext context, SpecialDay day) {
    if (MediaQuery.sizeOf(context).width >= 820) {
      showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              child: DayEditorialInspectorCard(
                day: day,
                onDeleted: () => Navigator.of(ctx).pop(),
              ),
            ),
          ),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DayDetailScreen(day: day),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);

    final upcoming = ref.watch(upcomingDaysProvider);
    final heroSnapshot = ref.watch(heroCountdownSnapshotProvider);
    final selectedTargetId = ref.watch(selectedCountdownTargetIdProvider);
    final selectedYear = ref.watch(selectedListYearProvider);
    final selectedFilter = ref.watch(selectedDayFilterProvider);
    final filteredDays = ref.watch(filteredListDaysProvider);
    final today = ref.watch(todayDateProvider);
    final availableYears = ref.watch(availableYearsProvider);
    final asyncAll = ref.watch(visibleSpecialDaysProvider);

    return asyncAll.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Hata: $err')),
      data: (allDays) {
        final quickTargets = upcoming.take(8).toList(growable: false);
        int activeTargetIdx = 0;
        if (selectedTargetId != null) {
          final found =
              quickTargets.indexWhere((d) => d.id == selectedTargetId);
          if (found >= 0) activeTargetIdx = found;
        }

        final defaultPlannerYear = selectedYear ??
            (today.month >= 11 && availableYears.contains(today.year + 1)
                ? today.year + 1
                : (availableYears.contains(today.year)
                    ? today.year
                    : availableYears.last));

        final yearOfficialTotal = allDays
            .where(
              (d) => d.date.year == defaultPlannerYear && d.isOfficialHoliday,
            )
            .fold<double>(0, (sum, d) => sum + d.holidayDuration.dayCount);
        final formattedOfficialTotal =
            yearOfficialTotal == yearOfficialTotal.roundToDouble()
                ? '${yearOfficialTotal.toInt()} gün'
                : '$yearOfficialTotal gün';

        final officialDateSet = allDays
            .where(
              (d) => d.date.year == defaultPlannerYear && d.isOfficialHoliday,
            )
            .map((d) => d.normalizedDate)
            .toSet();

        final allLeaveOpportunities = LeavePlanner.buildOpportunitiesForYear(
          allDays: allDays,
          year: defaultPlannerYear,
        );
        final leaveOpportunities = allLeaveOpportunities.where((opp) {
          final lower = opp.title.toLowerCase();
          final isReligiousOpp =
              lower.contains('ramazan') || lower.contains('kurban');
          return switch (selectedFilter) {
            DayFilter.personal || DayFilter.cultural => false,
            DayFilter.religious => isReligiousOpp,
            DayFilter.national => !isReligiousOpp && !lower.contains('yılbaşı'),
            _ => true,
          };
        }).toList(growable: false);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 48),
              children: [
                if (heroSnapshot != null) ...[
                  LiveCountdownCard(
                    snapshot: heroSnapshot,
                    onTap: () => _openDayModal(context, heroSnapshot.targetDay),
                    targetPositionLabel: quickTargets.length > 1
                        ? '${activeTargetIdx + 1}/${quickTargets.length}'
                        : null,
                    onPrevTarget: activeTargetIdx > 0
                        ? () {
                            final prevIdx = activeTargetIdx - 1;
                            ref
                                    .read(selectedCountdownTargetIdProvider
                                        .notifier)
                                    .state =
                                prevIdx == 0 ? null : quickTargets[prevIdx].id;
                          }
                        : null,
                    onNextTarget: activeTargetIdx < quickTargets.length - 1
                        ? () {
                            final nextIdx = activeTargetIdx + 1;
                            ref
                                .read(
                                    selectedCountdownTargetIdProvider.notifier)
                                .state = quickTargets[nextIdx].id;
                          }
                        : null,
                  ),
                  const SizedBox(height: 24),
                ],
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SegmentedPillBar<int?>(
                        dense: true,
                        selected: selectedYear,
                        onSelected: (yr) => ref
                            .read(selectedListYearProvider.notifier)
                            .state = yr,
                        items: [
                          (value: null, label: 'Yaklaşan'),
                          for (final y in availableYears)
                            (value: y, label: '$y'),
                        ],
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _cleanFilters.map((filter) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: EditorialPill(
                              label: filter.label,
                              compact: true,
                              selected: selectedFilter == filter,
                              dotColor: _dotForFilter(filter, theme.brightness),
                              onTap: () {
                                ref
                                    .read(selectedDayFilterProvider.notifier)
                                    .state = filter;
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
                if (leaveOpportunities.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$defaultPlannerYear • Toplam $formattedOfficialTotal Resmî Tatil',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: ed.vermilion,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Yıllık İzin & Köprü Tatil Fırsatları',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: ed.ink,
                                letterSpacing: -0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 860 ? 2 : 1;
                      const gap = 16.0;
                      final width =
                          (constraints.maxWidth - gap * (cols - 1)) / cols;

                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: leaveOpportunities.map((opp) {
                          return SizedBox(
                            width: width,
                            child: _LeaveBlockCard(
                              opportunity: opp,
                              officialDates: officialDateSet,
                              ed: ed,
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
                const SizedBox(height: 36),
                Text(
                  'Tarih Listesi',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: ed.ink,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 16),
                if (filteredDays.isEmpty)
                  EditorialBox(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Text(
                          'Seçili filtreye uygun kayıt bulunamadı.',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: ed.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        EditorialPill(
                          label: 'Tümünü Göster',
                          selected: true,
                          compact: true,
                          onTap: () {
                            ref.read(searchQueryProvider.notifier).state = '';
                            ref.read(selectedDayFilterProvider.notifier).state =
                                DayFilter.all;
                          },
                        ),
                      ],
                    ),
                  )
                else
                  _EditorialTimelineTable(
                    days: filteredDays,
                    today: today,
                    ed: ed,
                    onTapDay: (day) => _openDayModal(context, day),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color? _dotForFilter(DayFilter filter, Brightness brightness) {
    return switch (filter) {
      DayFilter.all => null,
      DayFilter.officialHolidays =>
        AppTheme.paletteFor(DayCategory.publicHoliday, brightness).primary,
      DayFilter.religious =>
        AppTheme.paletteFor(DayCategory.religious, brightness).primary,
      DayFilter.national =>
        AppTheme.paletteFor(DayCategory.national, brightness).primary,
      DayFilter.cultural =>
        AppTheme.paletteFor(DayCategory.cultural, brightness).primary,
      DayFilter.personal =>
        AppTheme.paletteFor(DayCategory.personal, brightness).primary,
      DayFilter.favorites => const Color(0xFFDC2626),
    };
  }
}

class _LeaveBlockCard extends StatelessWidget {
  final LeaveOpportunity opportunity;
  final Set<DateTime> officialDates;
  final EditorialStyle ed;

  const _LeaveBlockCard({
    required this.opportunity,
    required this.officialDates,
    required this.ed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final holidayPal =
        AppTheme.paletteFor(DayCategory.religious, theme.brightness);
    final leavePal =
        AppTheme.paletteFor(DayCategory.national, theme.brightness);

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

    return EditorialBox(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  opportunity.title,
                  style: TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    color: ed.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              EditorialBadge(
                text: opportunity.requiredLeaveDays == 0
                    ? 'İzinsiz ${opportunity.vacationBadge}'
                    : '${opportunity.leaveBadge} → ${opportunity.vacationBadge}',
                background: opportunity.requiredLeaveDays == 0
                    ? holidayPal.container
                    : leavePal.container,
                foreground: opportunity.requiredLeaveDays == 0
                    ? holidayPal.onContainer
                    : leavePal.onContainer,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            opportunity.dateRangeLabel,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: ed.inkMuted,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: daysList.map((d) {
              final isOfficial = officialDates.contains(d);
              final isWeekend = d.weekday >= DateTime.saturday;

              final Color bg;
              final Color fg;
              final String tag;
              if (isOfficial) {
                bg = holidayPal.container;
                fg = holidayPal.onContainer;
                tag = 'Tatil';
              } else if (isWeekend) {
                bg = ed.track;
                fg = ed.inkSecondary;
                tag = 'H.Sonu';
              } else {
                bg = leavePal.container;
                fg = leavePal.onContainer;
                tag = 'İzin';
              }

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      '${d.day.toString().padLeft(2, '0')} ${TurkishDateFormatter.shortWeekdayNames[d.weekday - 1]}',
                      style: TextStyle(
                        fontFamily: ed.monoFamily,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: fg,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tag,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Text(
            opportunity.explanation,
            style: TextStyle(
              fontSize: 14.5,
              color: ed.inkSecondary,
              fontWeight: FontWeight.w500,
              height: 1.48,
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorialTimelineTable extends StatelessWidget {
  final List<SpecialDay> days;
  final DateTime today;
  final EditorialStyle ed;
  final ValueChanged<SpecialDay> onTapDay;

  const _EditorialTimelineTable({
    required this.days,
    required this.today,
    required this.ed,
    required this.onTapDay,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final groups = <({DateTime month, List<SpecialDay> items})>[];
    for (final day in days) {
      final m = DateTime(day.date.year, day.date.month);
      if (groups.isEmpty || groups.last.month != m) {
        groups.add((month: m, items: [day]));
      } else {
        groups.last.items.add(day);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: groups.map((group) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 10, left: 4),
                child: Text(
                  TurkishDateFormatter.monthAndYear(group.month),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: ed.ink,
                  ),
                ),
              ),
              EditorialBox(
                padding: EdgeInsets.zero,
                child: Column(
                  children: List.generate(group.items.length, (i) {
                    final day = group.items[i];
                    final palette =
                        AppTheme.paletteFor(day.category, theme.brightness);
                    final rel = TurkishDateFormatter.relativeDayLabel(
                      day.date,
                      reference: today,
                    );

                    return Column(
                      children: [
                        InkWell(
                          onTap: () => onTapDay(day),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                            child: LayoutBuilder(
                              builder: (context, rowConstraints) {
                                final isWideRow =
                                    rowConstraints.maxWidth >= 640;

                                return Row(
                                  children: [
                                    Container(
                                      width: 58,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.container,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            day.date.day
                                                .toString()
                                                .padLeft(2, '0'),
                                            style: TextStyle(
                                              fontFamily: ed.monoFamily,
                                              fontSize: 17,
                                              fontWeight: FontWeight.w800,
                                              height: 1.05,
                                              color: palette.onContainer,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            TurkishDateFormatter.shortMonthName(
                                              day.date.month,
                                            ),
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: palette.onContainer,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            day.title,
                                            style: TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w700,
                                              color: ed.ink,
                                              letterSpacing: -0.2,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${TurkishDateFormatter.weekdayName(day.date)}  •  Hicrî ${day.effectiveHijriLabel}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              color: ed.inkMuted,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isWideRow) ...[
                                      const SizedBox(width: 12),
                                      EditorialBadge(
                                        text: day.holidayDuration.isOfficial
                                            ? day.holidayDuration.label
                                            : day.category.label,
                                        background: palette.container,
                                        foreground: palette.onContainer,
                                      ),
                                      const SizedBox(width: 16),
                                      SizedBox(
                                        width: 100,
                                        child: Text(
                                          rel,
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontFamily: ed.monoFamily,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: ed.inkSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 20,
                                      color: ed.inkMuted,
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                        if (i < group.items.length - 1)
                          Divider(height: 1, color: ed.line),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
