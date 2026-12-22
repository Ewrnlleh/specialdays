import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/hijri_converter.dart';
import '../models/country_catalog.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../widgets/add_personal_day_sheet.dart';
import '../widgets/monthly_calendar_grid.dart';
import '../widgets/special_day_card.dart';

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewMode = ref.watch(calendarViewModeProvider);
    final focusedMonth = ref.watch(focusedMonthProvider);
    final selectedDate = ref.watch(selectedCalendarDateProvider);
    final today = ref.watch(todayDateProvider);
    final eventsByDate = ref.watch(daysByDateMapProvider);
    final selectedEvents = ref.watch(selectedDateEventsProvider);
    final countryCode = ref.watch(
      appSettingsProvider.select((s) => s.selectedCountryCode),
    );
    final country = SupportedCountry.byCode(countryCode);
    final asyncDays = ref.watch(visibleSpecialDaysProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Flexible(
              child: Text(
                'Takvim',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                country.badge,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
        actions: [
          FilledButton.tonalIcon(
            onPressed: () => AddPersonalDaySheet.show(
              context,
              initialDate: selectedDate,
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Özel Gün Ekle'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: asyncDays.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Veriler yüklenirken hata oluştu: $err'),
          ),
        ),
        data: (allDays) {
          final monthEvents = allDays
              .where(
                (d) =>
                    d.date.year == focusedMonth.year &&
                    d.date.month == focusedMonth.month,
              )
              .toList(growable: false);

          final viewSwitcher = SegmentedButton<CalendarViewMode>(
            segments: const [
              ButtonSegment(
                value: CalendarViewMode.monthly,
                icon: Icon(Icons.calendar_view_month_rounded, size: 18),
                label: Text('Aylık'),
              ),
              ButtonSegment(
                value: CalendarViewMode.weekly,
                icon: Icon(Icons.view_week_rounded, size: 18),
                label: Text('Haftalık'),
              ),
              ButtonSegment(
                value: CalendarViewMode.agenda,
                icon: Icon(Icons.view_agenda_rounded, size: 18),
                label: Text('Ajanda'),
              ),
            ],
            selected: {viewMode},
            onSelectionChanged: (s) {
              ref.read(calendarViewModeProvider.notifier).state = s.first;
            },
          );

          if (viewMode == CalendarViewMode.weekly) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  children: [
                    viewSwitcher,
                    const SizedBox(height: 14),
                    _WeeklyCalendarSection(
                      selectedDate: selectedDate,
                      today: today,
                      eventsByDate: eventsByDate,
                      onSelectDate: (date) {
                        ref.read(selectedCalendarDateProvider.notifier).state =
                            date;
                        ref.read(focusedMonthProvider.notifier).state =
                            DateTime(date.year, date.month);
                      },
                    ),
                  ],
                ),
              ),
            );
          }

          if (viewMode == CalendarViewMode.agenda) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  children: [
                    viewSwitcher,
                    const SizedBox(height: 14),
                    _AgendaMonthSection(
                      focusedMonth: focusedMonth,
                      monthEvents: monthEvents,
                      onChangeMonth: (month) {
                        ref.read(focusedMonthProvider.notifier).state = month;
                      },
                    ),
                  ],
                ),
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final calendarGrid = MonthlyCalendarGrid(
                focusedMonth: focusedMonth,
                selectedDate: selectedDate,
                today: today,
                eventsByDate: eventsByDate,
                onSelectDate: (date) {
                  ref.read(selectedCalendarDateProvider.notifier).state = date;
                },
                onChangeMonth: (month) {
                  ref.read(focusedMonthProvider.notifier).state = month;
                  final firstOfMonth = DateTime(month.year, month.month, 1);
                  if (selectedDate.year != month.year ||
                      selectedDate.month != month.month) {
                    ref.read(selectedCalendarDateProvider.notifier).state =
                        month.year == today.year && month.month == today.month
                            ? today
                            : firstOfMonth;
                  }
                },
              );

              if (constraints.maxWidth >= 860) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 420,
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  viewSwitcher,
                                  const SizedBox(height: 14),
                                  calendarGrid,
                                  const SizedBox(height: 14),
                                  _MonthSummaryBanner(
                                    focusedMonth: focusedMonth,
                                    monthEvents: monthEvents,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: ListView(
                              children: [
                                _SelectedDateSection(
                                  selectedDate: selectedDate,
                                  selectedEvents: selectedEvents,
                                  monthEvents: monthEvents,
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

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                children: [
                  viewSwitcher,
                  const SizedBox(height: 12),
                  calendarGrid,
                  const SizedBox(height: 14),
                  _MonthSummaryBanner(
                    focusedMonth: focusedMonth,
                    monthEvents: monthEvents,
                  ),
                  const SizedBox(height: 18),
                  _SelectedDateSection(
                    selectedDate: selectedDate,
                    selectedEvents: selectedEvents,
                    monthEvents: monthEvents,
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _WeeklyCalendarSection extends StatelessWidget {
  final DateTime selectedDate;
  final DateTime today;
  final Map<DateTime, List<SpecialDay>> eventsByDate;
  final ValueChanged<DateTime> onSelectDate;

  const _WeeklyCalendarSection({
    required this.selectedDate,
    required this.today,
    required this.eventsByDate,
    required this.onSelectDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final monday = selectedDate.subtract(
      Duration(days: selectedDate.weekday - 1),
    );
    final weekDays = List.generate(
      7,
      (i) => DateTime(monday.year, monday.month, monday.day + i),
    );
    final sunday = weekDays.last;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton.filledTonal(
                      tooltip: 'Önceki Hafta',
                      onPressed: () => onSelectDate(
                        selectedDate.subtract(const Duration(days: 7)),
                      ),
                      icon: const Icon(Icons.chevron_left_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                    Expanded(
                      child: Text(
                        '${monday.day} ${TurkishDateFormatter.shortMonthName(monday.month)} – '
                        '${sunday.day} ${TurkishDateFormatter.shortMonthName(sunday.month)} ${sunday.year}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Sonraki Hafta',
                      onPressed: () => onSelectDate(
                        selectedDate.add(const Duration(days: 7)),
                      ),
                      icon: const Icon(Icons.chevron_right_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: weekDays.map((day) {
                    final isSelected = day == selectedDate;
                    final isToday = day == today;
                    final dayEvents = eventsByDate[day] ?? const [];
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => onSelectDate(day),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? scheme.primary
                                  : (dayEvents.isNotEmpty
                                      ? scheme.primaryContainer
                                          .withValues(alpha: 0.45)
                                      : null),
                              borderRadius: BorderRadius.circular(14),
                              border: isToday && !isSelected
                                  ? Border.all(
                                      color: scheme.primary,
                                      width: 1.6,
                                    )
                                  : null,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  TurkishDateFormatter
                                      .shortWeekdayNames[day.weekday - 1],
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: isSelected
                                        ? scheme.onPrimary
                                        : scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${day.day}',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: isSelected
                                        ? scheme.onPrimary
                                        : scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: dayEvents.isEmpty
                                        ? Colors.transparent
                                        : (isSelected
                                            ? scheme.onPrimary
                                            : AppTheme.paletteFor(
                                                dayEvents.first.category,
                                                theme.brightness,
                                              ).primary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...weekDays.map((day) {
          final events = eventsByDate[day] ?? const [];
          final hijri = HijriConverter.fromGregorian(day).format();
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            TurkishDateFormatter.fullDateWithWeekday(day),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: day == today ? scheme.primary : null,
                            ),
                          ),
                        ),
                        Text(
                          hijri,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    if (events.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Kayıtlı özel gün yok',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else ...[
                      const SizedBox(height: 10),
                      ...events.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SpecialDayCard(day: e, compact: true),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _AgendaMonthSection extends StatelessWidget {
  final DateTime focusedMonth;
  final List<SpecialDay> monthEvents;
  final ValueChanged<DateTime> onChangeMonth;

  const _AgendaMonthSection({
    required this.focusedMonth,
    required this.monthEvents,
    required this.onChangeMonth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                IconButton.filledTonal(
                  tooltip: 'Önceki Ay',
                  onPressed: () => onChangeMonth(
                    DateTime(focusedMonth.year, focusedMonth.month - 1),
                  ),
                  icon: const Icon(Icons.chevron_left_rounded),
                  visualDensity: VisualDensity.compact,
                ),
                Expanded(
                  child: Text(
                    '${TurkishDateFormatter.monthAndYear(focusedMonth)} Ajandası (${monthEvents.length})',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Sonraki Ay',
                  onPressed: () => onChangeMonth(
                    DateTime(focusedMonth.year, focusedMonth.month + 1),
                  ),
                  icon: const Icon(Icons.chevron_right_rounded),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (monthEvents.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Bu ayda kayıtlı özel gün veya tatil bulunmuyor.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          )
        else
          ...monthEvents.map(
            (day) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SpecialDayCard(day: day),
            ),
          ),
      ],
    );
  }
}

class _MonthSummaryBanner extends StatelessWidget {
  final DateTime focusedMonth;
  final List<SpecialDay> monthEvents;

  const _MonthSummaryBanner({
    required this.focusedMonth,
    required this.monthEvents,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final officialCount = monthEvents
        .where((e) => e.isOfficialHoliday)
        .fold<double>(0, (sum, e) => sum + e.holidayDuration.dayCount);
    final religiousCount =
        monthEvents.where((e) => e.category == DayCategory.religious).length;

    final officialText = officialCount == officialCount.roundToDouble()
        ? '${officialCount.toInt()} gün'
        : '$officialCount gün';

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.insights_rounded, color: scheme.primary, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${TurkishDateFormatter.monthName(focusedMonth.month)} ayında '
                '${monthEvents.length} kayıt • $officialText resmî tatil • $religiousCount dinî gün',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedDateSection extends StatelessWidget {
  final DateTime selectedDate;
  final List<SpecialDay> selectedEvents;
  final List<SpecialDay> monthEvents;

  const _SelectedDateSection({
    required this.selectedDate,
    required this.selectedEvents,
    required this.monthEvents,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hijri = HijriConverter.fromGregorian(selectedDate).format();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    TurkishDateFormatter.fullDateWithWeekday(selectedDate),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Hicrî: $hijri',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Bu tarihe kişisel gün ekle',
              onPressed: () => AddPersonalDaySheet.show(
                context,
                initialDate: selectedDate,
              ),
              icon: const Icon(Icons.edit_calendar_rounded, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (selectedEvents.isNotEmpty)
          ...selectedEvents.map(
            (day) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SpecialDayCard(day: day),
            ),
          )
        else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.event_note_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Seçilen tarihte kayıtlı resmî veya dinî özel gün bulunmuyor. İsterseniz sağ üstten kişisel hatırlatıcı ekleyebilirsiniz.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (monthEvents.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Bu Ayın Özel Günleri',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            ...monthEvents.map(
              (day) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SpecialDayCard(day: day, compact: true),
              ),
            ),
          ],
        ],
      ],
    );
  }
}
