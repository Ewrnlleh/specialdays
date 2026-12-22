import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/date_formatter.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../repositories/special_days_repository.dart';
import '../widgets/add_personal_day_sheet.dart';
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
    final asyncAll = ref.watch(visibleSpecialDaysProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tarih Listesi'),
        actions: [
          PopupMenuButton<ListSortOption>(
            tooltip: 'Sıralama',
            icon: const Icon(Icons.sort_rounded),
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
      body: asyncAll.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Hata: $err')),
        data: (_) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) {
                        ref.read(searchQueryProvider.notifier).state = val;
                      },
                      decoration: InputDecoration(
                        hintText:
                            'Bayram, kandil, resmî tatil, ay veya Hicrî ay ara...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: searchQuery.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Temizle',
                                onPressed: () {
                                  _searchController.clear();
                                  ref.read(searchQueryProvider.notifier).state =
                                      '';
                                },
                                icon: const Icon(Icons.close_rounded),
                              ),
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Yaklaşanlar'),
                          selected: selectedYear == null,
                          onSelected: (_) {
                            ref.read(selectedListYearProvider.notifier).state =
                                null;
                          },
                        ),
                        const SizedBox(width: 8),
                        for (final year
                            in SpecialDaysRepository.supportedYears) ...[
                          ChoiceChip(
                            label: Text('$year'),
                            selected: selectedYear == year,
                            onSelected: (_) {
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
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        ...DayFilter.values.map((filter) {
                          final isSelected = selectedFilter == filter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(filter.label),
                              selected: isSelected,
                              onSelected: (_) {
                                ref
                                    .read(selectedDayFilterProvider.notifier)
                                    .state = filter;
                              },
                            ),
                          );
                        }),
                        FilterChip(
                          avatar:
                              const Icon(Icons.work_outline_rounded, size: 16),
                          label: const Text('Sadece Hafta İçi'),
                          selected: onlyWeekdays,
                          onSelected: (val) {
                            ref
                                .read(onlyWeekdayHolidaysProvider.notifier)
                                .state = val;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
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
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          sortOption.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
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
                              ref.read(searchQueryProvider.notifier).state = '';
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
                            groupByMonth: sortOption != ListSortOption.titleAsc,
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
}

class _GroupedDaysList extends StatelessWidget {
  final List<SpecialDay> days;
  final bool groupByMonth;

  const _GroupedDaysList({
    required this.days,
    required this.groupByMonth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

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
                  top: index == 0 ? 4 : 14,
                  bottom: 10,
                  left: 4,
                ),
                child: Text(
                  TurkishDateFormatter.monthAndYear(day.date),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                    letterSpacing: 0.2,
                  ),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_busy_rounded,
              size: 52,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 12),
            Text(
              'Eşleşen özel gün bulunamadı',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Arama terimini veya kategori filtresini sıfırlayarak tüm listeyi görebilirsiniz.',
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
    );
  }
}
