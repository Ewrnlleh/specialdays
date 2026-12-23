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
                  constraints: const BoxConstraints(maxWidth: 1440),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: calendarGrid,
                          ),
                        ),
                        const SizedBox(width: 24),
                        SizedBox(
                          width: 410,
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
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 32),
              children: [
                calendarGrid,
                const SizedBox(height: 20),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selectedEvents.isNotEmpty)
          for (int i = 0; i < selectedEvents.length; i++) ...[
            DayEditorialInspectorCard(day: selectedEvents[i]),
            if (i < selectedEvents.length - 1) const SizedBox(height: 16),
          ]
        else
          EditorialBox(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ed.track,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    selectedDate.day.toString().padLeft(2, '0'),
                    style: TextStyle(
                      fontFamily: ed.monoFamily,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: ed.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${TurkishDateFormatter.monthName(selectedDate.month)} ${selectedDate.year}, ${TurkishDateFormatter.weekdayName(selectedDate)}',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: ed.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Hicrî $hijri',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: ed.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Bu Tarihe Özel Gün Ekle',
                  onPressed: () => AddPersonalDaySheet.show(
                    context,
                    initialDate: selectedDate,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: ed.track,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: Icon(Icons.add_rounded, color: ed.ink, size: 20),
                ),
              ],
            ),
          ),
        if (monthEvents.isNotEmpty) ...[
          const SizedBox(height: 18),
          EditorialBox(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${TurkishDateFormatter.monthName(focusedMonth.month)} Özel Günleri',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: ed.ink,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: ed.track,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${monthEvents.length}',
                          style: TextStyle(
                            fontFamily: ed.monoFamily,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: ed.inkSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: ed.line),
                ...List.generate(monthEvents.length, (i) {
                  final item = monthEvents[i];
                  final isCurrent = item.normalizedDate == selectedDate;
                  final pal =
                      AppTheme.paletteFor(item.category, theme.brightness);
                  return Column(
                    children: [
                      InkWell(
                        onTap: () => onSelectDayFromMonth(item),
                        child: Container(
                          color: isCurrent
                              ? ed.track.withValues(alpha: 0.65)
                              : Colors.transparent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 5),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: pal.container,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  item.date.day.toString().padLeft(2, '0'),
                                  style: TextStyle(
                                    fontFamily: ed.monoFamily,
                                    fontSize: 14,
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
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: ed.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${TurkishDateFormatter.weekdayName(item.date)}'
                                      '${item.isOfficialHoliday ? ' • ${item.holidayDuration.label}' : ''}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: ed.inkMuted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 19,
                                color: isCurrent ? ed.ink : ed.inkMuted,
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
              ],
            ),
          ),
        ],
      ],
    );
  }
}
