import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../repositories/special_days_repository.dart';
import '../widgets/add_personal_day_sheet.dart';
import '../widgets/modern_ui.dart';
import '../widgets/special_day_card.dart';

class ListScreen extends ConsumerStatefulWidget {
  const ListScreen({super.key});

  @override
  ConsumerState<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends ConsumerState<ListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedYear = ref.watch(selectedListYearProvider);
    final selectedFilter = ref.watch(selectedDayFilterProvider);
    final sortOption = ref.watch(listSortOptionProvider);
    final onlyWeekdays = ref.watch(onlyWeekdayHolidaysProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final filteredDays = ref.watch(filteredListDaysProvider);
    final accent = ref.watch(
      appSettingsProvider.select((s) => s.themeAccent),
    );
    final asyncAll = ref.watch(visibleSpecialDaysProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tarih Listesi'),
        actions: [
          PopupMenuButton<ListSortOption>(
            tooltip: 'Sıralama',
            icon: const Icon(Icons.swap_vert_rounded),
            initialValue: sortOption,
            onSelected: (val) {
              ref.read(listSortOptionProvider.notifier).state = val;
            },
            itemBuilder: (context) => ListSortOption.values
                .map(
                  (opt) => CheckedPopupMenuItem<ListSortOption>(
                    value: opt,
                    checked: opt == sortOption,
                    child: Text(opt.label),
                  ),
                )
                .toList(),
          ),
          IconButton(
            tooltip: 'Kişisel Gün Ekle',
            onPressed: () => AddPersonalDaySheet.show(context),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AmbientBackground(
        child: asyncAll.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Hata: $err')),
          data: (_) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: AppTheme.softShadow(theme.brightness),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) {
                            ref.read(searchQueryProvider.notifier).state = val;
                          },
                          decoration: InputDecoration(
                            hintText:
                                'Bayram, kandil, resmî tatil veya Hicrî ay ara...',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: accent.vibrant,
                            ),
                            suffixIcon: searchQuery.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Temizle',
                                    onPressed: () {
                                      _searchController.clear();
                                      ref
                                          .read(searchQueryProvider.notifier)
                                          .state = '';
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                          ),
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          ModernPill(
                            label: 'Yaklaşanlar',
                            icon: Icons.bolt_rounded,
                            selected: selectedYear == null,
                            accentColor: accent.vibrant,
                            onTap: () {
                              ref
                                  .read(selectedListYearProvider.notifier)
                                  .state = null;
                            },
                          ),
                          const SizedBox(width: 8),
                          for (final year
                              in SpecialDaysRepository.supportedYears) ...[
                            ModernPill(
                              label: '$year',
                              selected: selectedYear == year,
                              accentColor: accent.vibrant,
                              onTap: () {
                                ref
                                    .read(selectedListYearProvider.notifier)
                                    .state = year;
                              },
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          ...DayFilter.values.map((filter) {
                            final isSelected = selectedFilter == filter;
                            final color = _colorForFilter(
                              filter,
                              theme.brightness,
                              accent.vibrant,
                            );
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ModernPill(
                                label: filter.label,
                                icon: _iconForFilter(filter),
                                selected: isSelected,
                                accentColor: color,
                                onTap: () {
                                  ref
                                      .read(selectedDayFilterProvider.notifier)
                                      .state = filter;
                                },
                              ),
                            );
                          }),
                          ModernPill(
                            label: 'Sadece Hafta İçi',
                            icon: Icons.work_outline_rounded,
                            selected: onlyWeekdays,
                            accentColor: accent.vibrant,
                            onTap: () {
                              ref
                                  .read(onlyWeekdayHolidaysProvider.notifier)
                                  .state = !onlyWeekdays;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${filteredDays.length} özel gün listeleniyor',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            sortOption.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: accent.vibrant,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filteredDays.isEmpty
                          ? _EmptyListState(
                              onReset: () {
                                _searchController.clear();
                                ref.read(searchQueryProvider.notifier).state =
                                    '';
                                ref
                                    .read(selectedDayFilterProvider.notifier)
                                    .state = DayFilter.all;
                                ref
                                    .read(onlyWeekdayHolidaysProvider.notifier)
                                    .state = false;
                              },
                            )
                          : _GroupedDaysList(
                              days: filteredDays,
                              accentColor: accent.vibrant,
                              groupByMonth:
                                  sortOption != ListSortOption.titleAsc,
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

  IconData _iconForFilter(DayFilter filter) {
    return switch (filter) {
      DayFilter.all => Icons.grid_view_rounded,
      DayFilter.officialHolidays => Icons.verified_rounded,
      DayFilter.religious => Icons.mosque_rounded,
      DayFilter.national => Icons.flag_rounded,
      DayFilter.cultural => Icons.auto_awesome_rounded,
      DayFilter.personal => Icons.bookmark_added_rounded,
      DayFilter.favorites => Icons.favorite_rounded,
    };
  }

  Color _colorForFilter(
    DayFilter filter,
    Brightness brightness,
    Color defaultAccent,
  ) {
    return switch (filter) {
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
      DayFilter.favorites => const Color(0xFFE11D48),
      DayFilter.all => defaultAccent,
    };
  }
}

class _GroupedDaysList extends StatelessWidget {
  final List<SpecialDay> days;
  final Color accentColor;
  final bool groupByMonth;

  const _GroupedDaysList({
    required this.days,
    required this.accentColor,
    required this.groupByMonth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final prev = index > 0 ? days[index - 1] : null;
        final showMonthHeader = groupByMonth &&
            (prev == null ||
                prev.date.year != day.date.year ||
                prev.date.month != day.date.month);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showMonthHeader)
              Padding(
                padding: EdgeInsets.only(
                  top: index == 0 ? 6 : 16,
                  bottom: 10,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        TurkishDateFormatter.monthAndYear(day.date),
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Divider(
                        color: theme.colorScheme.outlineVariant
                            .withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SpecialDayCard(day: day),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyListState extends StatelessWidget {
  final VoidCallback onReset;

  const _EmptyListState({required this.onReset});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: BentoCard(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SquircleIconBadge(
                icon: Icons.search_off_rounded,
                color: scheme.primary,
                size: 54,
              ),
              const SizedBox(height: 14),
              Text(
                'Eşleşen özel gün bulunamadı',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Arama terimini veya seçili filtreyi sıfırlayarak tüm takvimi görüntüleyebilirsiniz.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: onReset,
                child: const Text('Filtreleri Sıfırla'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
