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
  final TextEditingController _filterSearchCtrl = TextEditingController();
  int? _plannerYear;

  @override
  void dispose() {
    _filterSearchCtrl.dispose();
    super.dispose();
  }

  void _openDayModal(BuildContext context, SpecialDay day) {
    if (MediaQuery.sizeOf(context).width >= 820) {
      showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);

    final upcoming = ref.watch(upcomingDaysProvider);
    final heroSnapshot = ref.watch(heroCountdownSnapshotProvider);
    final selectedTargetId = ref.watch(selectedCountdownTargetIdProvider);
    final selectedYear = ref.watch(selectedListYearProvider);
    final selectedFilter = ref.watch(selectedDayFilterProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final filteredDays = ref.watch(filteredListDaysProvider);
    final favorites = ref.watch(favoritesProvider);
    final today = ref.watch(todayDateProvider);
    final asyncAll = ref.watch(visibleSpecialDaysProvider);

    return asyncAll.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Hata: $err')),
      data: (allDays) {
        final defaultYear =
            upcoming.isNotEmpty ? upcoming.first.date.year : today.year;
        final activePlannerYear = _plannerYear ?? defaultYear;

        final yearOfficialTotal = allDays
            .where(
              (d) => d.date.year == activePlannerYear && d.isOfficialHoliday,
            )
            .fold<double>(0, (sum, d) => sum + d.holidayDuration.dayCount);
        final formattedOfficialTotal =
            yearOfficialTotal == yearOfficialTotal.roundToDouble()
                ? '${yearOfficialTotal.toInt()} gün'
                : '$yearOfficialTotal gün';

        final officialDateSet = allDays
            .where(
              (d) => d.date.year == activePlannerYear && d.isOfficialHoliday,
            )
            .map((d) => d.normalizedDate)
            .toSet();

        final leaveOpportunities = LeavePlanner.buildOpportunitiesForYear(
          allDays: allDays,
          year: activePlannerYear,
        );

        final quickTargets = upcoming.take(6).toList(growable: false);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1340),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
              children: [
                if (heroSnapshot != null) ...[
                  LiveCountdownCard(
                    snapshot: heroSnapshot,
                    onTap: () => _openDayModal(context, heroSnapshot.targetDay),
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Text(
                          'Sayaç Hedefi:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: ed.inkSecondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        for (int i = 0; i < quickTargets.length; i++) ...[
                          EditorialPill(
                            label: quickTargets[i].title,
                            selected: selectedTargetId == null
                                ? i == 0
                                : selectedTargetId == quickTargets[i].id,
                            onTap: () {
                              ref
                                  .read(
                                    selectedCountdownTargetIdProvider.notifier,
                                  )
                                  .state = i == 0 ? null : quickTargets[i].id;
                            },
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$activePlannerYear Tatil Planı • Toplam $formattedOfficialTotal Resmî Tatil',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: ed.vermilion,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Yıllık İzin & Köprü Tatil Fırsatları',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: ed.ink,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 6,
                      children: SpecialDaysRepository.supportedYears.map((y) {
                        return EditorialPill(
                          label: '$y',
                          selected: activePlannerYear == y,
                          onTap: () => setState(() => _plannerYear = y),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (leaveOpportunities.isNotEmpty)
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
                const SizedBox(height: 46),
                Text(
                  'Tüm Tarihler ve Filtreleme',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ed.vermilion,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tarih Listesi',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: ed.ink,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWideBar = constraints.maxWidth >= 840;
                    final searchBox = SizedBox(
                      width: isWideBar ? 340 : double.infinity,
                      child: TextField(
                        controller: _filterSearchCtrl,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: ed.ink,
                        ),
                        onChanged: (val) =>
                            ref.read(searchQueryProvider.notifier).state = val,
                        decoration: InputDecoration(
                          hintText: 'Listede ara (örn. Cumhuriyet, Kandil)...',
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: ed.inkSecondary,
                          ),
                          suffixIcon: searchQuery.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Temizle',
                                  onPressed: () {
                                    _filterSearchCtrl.clear();
                                    ref
                                        .read(searchQueryProvider.notifier)
                                        .state = '';
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                      ),
                    );

                    final yearRow = Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        EditorialPill(
                          label: 'Yaklaşanlar',
                          selected: selectedYear == null,
                          onTap: () => ref
                              .read(selectedListYearProvider.notifier)
                              .state = null,
                        ),
                        for (final y in SpecialDaysRepository.supportedYears)
                          EditorialPill(
                            label: '$y',
                            selected: selectedYear == y,
                            onTap: () => ref
                                .read(selectedListYearProvider.notifier)
                                .state = y,
                          ),
                      ],
                    );

                    if (isWideBar) {
                      return Row(
                        children: [
                          Expanded(child: yearRow),
                          const SizedBox(width: 16),
                          searchBox,
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        searchBox,
                        const SizedBox(height: 12),
                        yearRow,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: DayFilter.values.map((filter) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: EditorialPill(
                          label: filter.label,
                          selected: selectedFilter == filter,
                          dotColor: _dotForFilter(filter, theme.brightness),
                          onTap: () {
                            ref.read(selectedDayFilterProvider.notifier).state =
                                filter;
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
                if (filteredDays.isEmpty)
                  EditorialBox(
                    padding: const EdgeInsets.all(36),
                    child: Column(
                      children: [
                        Text(
                          'Seçili filtrelere uygun özel gün bulunamadı.',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w600,
                            color: ed.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        EditorialPill(
                          label: 'Filtreleri Sıfırla',
                          selected: true,
                          onTap: () {
                            _filterSearchCtrl.clear();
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
                    favorites: favorites,
                    today: today,
                    ed: ed,
                    onTapDay: (day) => _openDayModal(context, day),
                    onToggleFavorite: (id) {
                      ref.read(favoritesProvider.notifier).toggleFavorite(id);
                    },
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
      DayFilter.favorites => const Color(0xFFB91C1C),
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
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                opportunity.title,
                style: TextStyle(
                  fontSize: 18.5,
                  fontWeight: FontWeight.w800,
                  color: ed.ink,
                ),
              ),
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
          const SizedBox(height: 6),
          Text(
            opportunity.dateRangeLabel,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: ed.inkMuted,
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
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
                  bg = ed.surfaceMuted;
                  fg = ed.inkSecondary;
                  tag = 'H.Sonu';
                } else {
                  bg = leavePal.container;
                  fg = leavePal.onContainer;
                  tag = 'İzin';
                }

                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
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
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: fg,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        tag,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: fg,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            opportunity.explanation,
            style: TextStyle(
              fontSize: 15,
              color: ed.inkSecondary,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorialTimelineTable extends StatelessWidget {
  final List<SpecialDay> days;
  final Set<String> favorites;
  final DateTime today;
  final EditorialStyle ed;
  final ValueChanged<SpecialDay> onTapDay;
  final ValueChanged<String> onToggleFavorite;

  const _EditorialTimelineTable({
    required this.days,
    required this.favorites,
    required this.today,
    required this.ed,
    required this.onTapDay,
    required this.onToggleFavorite,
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
          padding: const EdgeInsets.only(bottom: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12, left: 2),
                child: Row(
                  children: [
                    Text(
                      TurkishDateFormatter.monthAndYear(group.month),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: ed.ink,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Divider(height: 1, color: ed.lineStrong)),
                  ],
                ),
              ),
              EditorialBox(
                padding: EdgeInsets.zero,
                child: Column(
                  children: List.generate(group.items.length, (i) {
                    final day = group.items[i];
                    final palette =
                        AppTheme.paletteFor(day.category, theme.brightness);
                    final isFav = favorites.contains(day.id);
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
                              horizontal: 22,
                              vertical: 18,
                            ),
                            child: LayoutBuilder(
                              builder: (context, rowConstraints) {
                                final isWideRow =
                                    rowConstraints.maxWidth >= 660;

                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: isWideRow ? 126 : 86,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${day.date.day.toString().padLeft(2, '0')} '
                                            '${TurkishDateFormatter.shortMonthName(day.date.month)}',
                                            style: TextStyle(
                                              fontFamily: ed.monoFamily,
                                              fontSize: 17,
                                              fontWeight: FontWeight.w800,
                                              color: ed.ink,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            TurkishDateFormatter.weekdayName(
                                              day.date,
                                            ),
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: ed.inkMuted,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            day.title,
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: ed.ink,
                                              letterSpacing: -0.2,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            isWideRow
                                                ? 'Hicrî: ${day.effectiveHijriLabel}  •  ${day.description}'
                                                : 'Hicrî: ${day.effectiveHijriLabel}',
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              height: 1.45,
                                              color: ed.inkSecondary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    if (isWideRow) ...[
                                      EditorialBadge(
                                        text: day.holidayDuration.isOfficial
                                            ? day.holidayDuration.label
                                            : day.category.label,
                                        background: palette.container,
                                        foreground: palette.onContainer,
                                      ),
                                      const SizedBox(width: 16),
                                      SizedBox(
                                        width: 108,
                                        child: Text(
                                          rel,
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: ed.inkSecondary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    IconButton(
                                      tooltip: isFav
                                          ? 'Favorilerden çıkar'
                                          : 'Favorilere ekle',
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => onToggleFavorite(day.id),
                                      icon: Icon(
                                        isFav
                                            ? Icons.favorite_rounded
                                            : Icons.favorite_border_rounded,
                                        size: 21,
                                        color: isFav
                                            ? ed.vermilion
                                            : ed.inkSecondary,
                                      ),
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
