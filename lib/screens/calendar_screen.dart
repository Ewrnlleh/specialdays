import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/hijri_converter.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../widgets/add_personal_day_sheet.dart';
import '../widgets/modern_ui.dart';
import '../widgets/monthly_calendar_grid.dart';
import 'day_detail_screen.dart';

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focusedMonth = ref.watch(focusedMonthProvider);
    final selectedDate = ref.watch(selectedCalendarDateProvider);
    final today = ref.watch(todayDateProvider);
    final eventsByDate = ref.watch(daysByDateMapProvider);
    final selectedEvents = ref.watch(selectedDateEventsProvider);
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);
    final asyncDays = ref.watch(visibleSpecialDaysProvider);

    return asyncDays.when(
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

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktopSplit = constraints.maxWidth >= 1040;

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

            final inspector = _RightSideInspector(
              ed: ed,
              selectedDate: selectedDate,
              selectedEvents: selectedEvents,
              monthEvents: monthEvents,
              focusedMonth: focusedMonth,
              onSelectDayFromMonth: (day) {
                ref.read(selectedCalendarDateProvider.notifier).state =
                    day.normalizedDate;
              },
            );

            if (isDesktopSplit) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1420),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 7,
                          child: SingleChildScrollView(
                            child: calendarGrid,
                          ),
                        ),
                        const SizedBox(width: 28),
                        SizedBox(
                          width: 420,
                          child: SingleChildScrollView(
                            child: inspector,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 36),
              children: [
                calendarGrid,
                const SizedBox(height: 24),
                inspector,
              ],
            );
          },
        );
      },
    );
  }
}

class _RightSideInspector extends StatelessWidget {
  final EditorialStyle ed;
  final DateTime selectedDate;
  final List<SpecialDay> selectedEvents;
  final List<SpecialDay> monthEvents;
  final DateTime focusedMonth;
  final ValueChanged<SpecialDay> onSelectDayFromMonth;

  const _RightSideInspector({
    required this.ed,
    required this.selectedDate,
    required this.selectedEvents,
    required this.monthEvents,
    required this.focusedMonth,
    required this.onSelectDayFromMonth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hijri = HijriConverter.fromGregorian(selectedDate).format();

    if (selectedEvents.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final day in selectedEvents) ...[
            DayEditorialInspectorCard(day: day),
            const SizedBox(height: 16),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EditorialBox(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Seçili Tarih',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: ed.vermilion,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                TurkishDateFormatter.fullDateWithWeekday(selectedDate),
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: ed.ink,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Hicrî Takvim: $hijri',
                style: TextStyle(
                  fontSize: 14.5,
                  color: ed.inkSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Bu tarihte kayıtlı resmî tatil veya özel gün bulunmuyor.',
                style: TextStyle(
                  fontSize: 15.5,
                  color: ed.inkSecondary,
                  height: 1.55,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),
              EditorialPill(
                label: 'Bu Tarihe Özel Gün Ekle',
                icon: Icons.add_rounded,
                selected: false,
                onTap: () => AddPersonalDaySheet.show(
                  context,
                  initialDate: selectedDate,
                ),
              ),
            ],
          ),
        ),
        if (monthEvents.isNotEmpty) ...[
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 12),
            child: Text(
              '${TurkishDateFormatter.monthName(focusedMonth.month)} Ayı Özel Günleri (${monthEvents.length})',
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
              children: List.generate(monthEvents.length, (i) {
                final item = monthEvents[i];
                final pal =
                    AppTheme.paletteFor(item.category, theme.brightness);
                return Column(
                  children: [
                    InkWell(
                      onTap: () => onSelectDayFromMonth(item),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 15,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: pal.container,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.date.day.toString().padLeft(2, '0'),
                                style: TextStyle(
                                  fontFamily: ed.monoFamily,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: pal.onContainer,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: ed.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${TurkishDateFormatter.weekdayName(item.date)}'
                                    '${item.isOfficialHoliday ? ' • ${item.holidayDuration.label}' : ''}',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: ed.inkMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.east_rounded,
                              size: 17,
                              color: ed.inkSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (i < monthEvents.length - 1)
                      Divider(height: 1, color: ed.line),
                  ],
                );
              }),
            ),
          ),
        ],
      ],
    );
  }
}
