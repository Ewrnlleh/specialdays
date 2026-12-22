import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/hijri_converter.dart';
import '../models/country_catalog.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../widgets/add_personal_day_sheet.dart';
import '../widgets/modern_ui.dart';
import '../widgets/monthly_calendar_grid.dart';
import '../widgets/special_day_card.dart';

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final viewMode = ref.watch(calendarViewModeProvider);
    final focusedMonth = ref.watch(focusedMonthProvider);
    final selectedDate = ref.watch(selectedCalendarDateProvider);
    final today = ref.watch(todayDateProvider);
    final eventsByDate = ref.watch(daysByDateMapProvider);
    final selectedEvents = ref.watch(selectedDateEventsProvider);
    final settings = ref.watch(appSettingsProvider);
    final accent = settings.themeAccent;
    final country = SupportedCountry.byCode(settings.selectedCountryCode);
    final asyncDays = ref.watch(visibleSpecialDaysProvider);
    final isDesktopShell = MediaQuery.sizeOf(context).width >= 820;

    return Scaffold(
      extendBodyBehindAppBar: false,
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
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: accent.vibrant.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                country.badge,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: accent.vibrant,
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (!isDesktopShell) ...[
            ModernPill(
              label: 'Özel Gün Ekle',
              icon: Icons.add_rounded,
              selected: true,
              accentColor: accent.vibrant,
              onTap: () => AddPersonalDaySheet.show(
                context,
                initialDate: selectedDate,
              ),
            ),
            const SizedBox(width: 12),
          ],
        ],
      ),
      body: AmbientBackground(
        child: asyncDays.when(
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

            final viewSwitcher = ModernSegmentedControl<CalendarViewMode>(
              items: const [
                (
                  value: CalendarViewMode.monthly,
                  label: 'Aylık',
                  icon: Icons.calendar_view_month_rounded,
                ),
                (
                  value: CalendarViewMode.weekly,
                  label: 'Haftalık',
                  icon: Icons.view_week_rounded,
                ),
                (
                  value: CalendarViewMode.agenda,
                  label: 'Ajanda',
                  icon: Icons.view_agenda_rounded,
                ),
              ],
              selected: viewMode,
              onChanged: (mode) {
                ref.read(calendarViewModeProvider.notifier).state = mode;
              },
            );

            if (viewMode == CalendarViewMode.weekly) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                    children: [
                      viewSwitcher,
                      const SizedBox(height: 16),
                      _WeeklyCalendarSection(
                        selectedDate: selectedDate,
                        today: today,
                        accent: accent,
                        eventsByDate: eventsByDate,
                        onSelectDate: (date) {
                          ref
                              .read(selectedCalendarDateProvider.notifier)
                              .state = date;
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
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                    children: [
                      viewSwitcher,
                      const SizedBox(height: 16),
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
                    ref.read(selectedCalendarDateProvider.notifier).state =
                        date;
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

                if (constraints.maxWidth >= 820) {
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 430,
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    viewSwitcher,
                                    const SizedBox(height: 16),
                                    calendarGrid,
                                    const SizedBox(height: 14),
                                    _MonthStatsStrip(monthEvents: monthEvents),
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
                                    theme: theme,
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
                    const SizedBox(height: 14),
                    calendarGrid,
                    const SizedBox(height: 12),
                    _MonthStatsStrip(monthEvents: monthEvents),
                    const SizedBox(height: 18),
                    _SelectedDateSection(
                      selectedDate: selectedDate,
                      selectedEvents: selectedEvents,
                      monthEvents: monthEvents,
                      theme: theme,
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _MonthStatsStrip extends StatelessWidget {
  final List<SpecialDay> monthEvents;

  const _MonthStatsStrip({required this.monthEvents});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final officialCount = monthEvents
        .where((e) => e.isOfficialHoliday)
        .fold<double>(0, (sum, e) => sum + e.holidayDuration.dayCount);
    final religiousCount =
        monthEvents.where((e) => e.category == DayCategory.religious).length;

    final officialText = officialCount == officialCount.roundToDouble()
        ? '${officialCount.toInt()} Gün'
        : '$officialCount Gün';

    return Row(
      children: [
        Expanded(
          child: _MiniStatCard(
            label: 'Bu Ay Kayıt',
            value: '${monthEvents.length}',
            color: theme.colorScheme.primary,
            icon: Icons.event_note_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStatCard(
            label: 'Resmî Tatil',
            value: officialText,
            color: AppTheme.paletteFor(
              DayCategory.publicHoliday,
              theme.brightness,
            ).primary,
            icon: Icons.beach_access_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStatCard(
            label: 'Dinî Gün',
            value: '$religiousCount',
            color: AppTheme.paletteFor(
              DayCategory.religious,
              theme.brightness,
            ).primary,
            icon: Icons.mosque_rounded,
          ),
        ),
      ],
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _MiniStatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BentoCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      borderRadius: 18,
      child: Row(
        children: [
          SquircleIconBadge(icon: icon, color: color, size: 32),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyCalendarSection extends StatelessWidget {
  final DateTime selectedDate;
  final DateTime today;
  final ThemeAccent accent;
  final Map<DateTime, List<SpecialDay>> eventsByDate;
  final ValueChanged<DateTime> onSelectDate;

  const _WeeklyCalendarSection({
    required this.selectedDate,
    required this.today,
    required this.accent,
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
        BentoCard(
          padding: const EdgeInsets.all(16),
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
                      padding: const EdgeInsets.symmetric(horizontal: 2.5),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => onSelectDate(day),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            gradient: isSelected ? accent.gradient : null,
                            color: !isSelected && dayEvents.isNotEmpty
                                ? accent.vibrant.withValues(alpha: 0.1)
                                : null,
                            borderRadius: BorderRadius.circular(14),
                            border: isToday && !isSelected
                                ? Border.all(
                                    color: accent.vibrant,
                                    width: 1.8,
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
                                      ? Colors.white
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
                                      ? Colors.white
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
                                          ? Colors.white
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
        const SizedBox(height: 16),
        ...weekDays.map((day) {
          final events = eventsByDate[day] ?? const [];
          final hijri = HijriConverter.fromGregorian(day).format();
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BentoCard(
              padding: const EdgeInsets.all(16),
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
                            color: day == today ? accent.vibrant : null,
                          ),
                        ),
                      ),
                      Text(
                        hijri,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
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
        BentoCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
        const SizedBox(height: 14),
        if (monthEvents.isEmpty)
          BentoCard(
            padding: const EdgeInsets.all(26),
            child: Center(
              child: Text(
                'Bu ayda kayıtlı özel gün veya tatil bulunmuyor.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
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

class _SelectedDateSection extends StatelessWidget {
  final DateTime selectedDate;
  final List<SpecialDay> selectedEvents;
  final List<SpecialDay> monthEvents;
  final ThemeData theme;

  const _SelectedDateSection({
    required this.selectedDate,
    required this.selectedEvents,
    required this.monthEvents,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = theme.colorScheme;
    final hijri = HijriConverter.fromGregorian(selectedDate).format();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BentoCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              SquircleIconBadge(
                icon: Icons.today_rounded,
                color: scheme.primary,
                size: 42,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      TurkishDateFormatter.fullDateWithWeekday(selectedDate),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          Icons.nights_stay_rounded,
                          size: 13,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            'Hicrî Takvim: $hijri',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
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
                icon: const Icon(Icons.add_rounded, size: 20),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (selectedEvents.isNotEmpty)
          ...selectedEvents.map(
            (day) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SpecialDayCard(day: day),
            ),
          )
        else ...[
          BentoCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                SquircleIconBadge(
                  icon: Icons.auto_awesome_rounded,
                  color: scheme.onSurfaceVariant,
                  size: 40,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Seçilen tarihte resmî veya dinî özel gün bulunmuyor. Sağdaki + düğmesiyle kendi özel gününüzü ekleyebilirsiniz.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (monthEvents.isNotEmpty) ...[
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                'BU AYIN ÖZEL GÜNLERİ',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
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
