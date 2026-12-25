import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/leave_planner.dart';
import '../models/countdown_snapshot.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../widgets/add_personal_day_sheet.dart';
import '../widgets/choice_tabs.dart';
import '../widgets/day_leaf.dart';
import '../widgets/day_row.dart';
import '../widgets/leaf.dart';
import '../widgets/plan_strip.dart';
import '../widgets/pressable.dart';
import '../widgets/wall_page.dart';
import 'day_detail_screen.dart';

/// The countdown to the next special day, the long breaks of a year, and all
/// its special days.
class HolidaysScreen extends ConsumerWidget {
  const HolidaysScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sideBySide = MediaQuery.sizeOf(context).width >= 1000;
    return WallPage(
      name: 'holidays',
      children: [
        const _Countdown(),
        const _YearChoice(),
        const SizedBox(height: 14),
        if (sideBySide)
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Plans()),
              SizedBox(width: 24),
              Expanded(child: _Days()),
            ],
          )
        else ...const [
          _Plans(),
          SizedBox(height: 14),
          _Days(),
        ],
      ],
    );
  }
}

class _Countdown extends ConsumerWidget {
  const _Countdown();

  /// How many of the coming days can be paged through.
  static const int _reach = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = ref.watch(
      heroCountdownSnapshotProvider.select((snapshot) => snapshot?.targetDay),
    );
    if (target == null) return const SizedBox.shrink();

    final c = CalendarColors.of(context);
    final coming = ref.watch(upcomingDaysProvider).take(_reach).toList();
    final index = coming.indexOf(target);
    final width = MediaQuery.sizeOf(context).width;
    final roomy = width >= 720;
    final date = target.normalizedDate;

    VoidCallback? show(int position) =>
        position < 0 || position >= coming.length
            ? null
            : () => ref.read(selectedCountdownTargetIdProvider.notifier).state =
                coming[position].id;

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          target.title,
          style: AppType.heading(roomy ? 40 : 28, color: c.onWallSoft),
        ),
        Text(
          TurkishDateFormatter.relativeDayLabel(
            date,
            reference: ref.watch(todayDateProvider),
          ),
          style: AppType.heading(
            width >= 1100 ? 140 : (roomy ? 104 : 58),
            color: c.onWall,
          ).copyWith(height: 1),
        ),
        const _ExactTime(),
        const SizedBox(height: 6),
        Row(
          children: [
            IconButton(
              tooltip: 'Önceki özel gün',
              onPressed: show(index - 1),
              style: AppTheme.wallButton(c),
              icon: const Icon(Icons.chevron_left_rounded, size: 30),
            ),
            IconButton(
              tooltip: 'Sonraki özel gün',
              onPressed: show(index + 1),
              style: AppTheme.wallButton(c),
              icon: const Icon(Icons.chevron_right_rounded, size: 30),
            ),
          ],
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(0, roomy ? 14 : 4, 0, roomy ? 34 : 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: roomy ? 230 : 118,
            child: LeafPad(
              leafKey: date,
              child: Pressable(
                onTap: () => openDay(context, date),
                child: _SmallLeaf(day: target, roomy: roomy),
              ),
            ),
          ),
          SizedBox(width: roomy ? 40 : 16),
          Expanded(child: words),
        ],
      ),
    );
  }
}

class _SmallLeaf extends ConsumerWidget {
  final SpecialDay day;
  final bool roomy;

  const _SmallLeaf({required this.day, required this.roomy});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final date = day.normalizedDate;
    final events = ref.watch(
      daysByDateMapProvider.select((days) => days[date] ?? const []),
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Padding(
        padding: EdgeInsets.fromLTRB(6, roomy ? 14 : 10, 6, roomy ? 14 : 8),
        child: Column(
          children: [
            Text(
              TurkishDateFormatter.monthAndYear(date),
              style: AppType.label(roomy ? 24 : 17, color: c.ink, strong: true),
            ),
            SizedBox(height: roomy ? 12 : 8),
            LeafNumeral(
              day: date.day,
              size: roomy ? 170 : 88,
              duration: dayOffOn(events),
            ),
            SizedBox(height: roomy ? 14 : 9),
            Text(
              TurkishDateFormatter.weekdayName(date),
              style: AppType.heading(roomy ? 30 : 20, color: c.ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Tam olarak 7 gün 9 saat 5 dakika 12 saniye", renewed every second.
class _ExactTime extends ConsumerWidget {
  const _ExactTime();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(heroCountdownSnapshotProvider);
    if (snapshot == null || snapshot.isToday) return const SizedBox.shrink();
    return Text(
      'Tam olarak ${_words(snapshot)}',
      style: AppType.label(23, color: CalendarColors.of(context).onWallSoft),
    );
  }

  static String _words(CountdownSnapshot time) => [
        if (time.days > 0) '${time.days} gün',
        if (time.hours > 0) '${time.hours} saat',
        if (time.minutes > 0) '${time.minutes} dakika',
        '${time.seconds} saniye',
      ].join(' ');
}

class _YearChoice extends ConsumerWidget {
  const _YearChoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ChoiceTabs<int?>(
      options: [
        (value: null, label: 'Yaklaşan'),
        for (final year in ref.watch(availableYearsProvider))
          (value: year, label: '$year'),
      ],
      selected: ref.watch(selectedListYearProvider),
      onSelected: (year) =>
          ref.read(selectedListYearProvider.notifier).state = year,
      onWall: true,
    );
  }
}

/// A sheet of paper with a heading.
class _Sheet extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Sheet({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final side = MediaQuery.sizeOf(context).width < 600 ? 14.0 : 24.0;
    return ColoredBox(
      color: c.paper,
      child: Padding(
        padding: EdgeInsets.fromLTRB(side, 18, side, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: AppType.heading(38, color: c.ink)),
            const SizedBox(height: 4),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Plans extends ConsumerWidget {
  const _Plans();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final (:year, :officialDays, :plans) = ref.watch(leaveYearProvider);
    final total = TurkishDateFormatter.formatDayCount(officialDays);
    return _Sheet(
      title: 'İzin planı',
      children: [
        Text(
          '$year yılında $total gün resmî tatil var.',
          style: AppType.body(16, color: c.inkSoft),
        ),
        const SizedBox(height: 14),
        const _PlanLegend(),
        for (final plan in plans) _Plan(plan: plan),
      ],
    );
  }
}

class _PlanLegend extends StatelessWidget {
  const _PlanLegend();

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    Widget entry(Color color, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: color,
                border: color == c.paperTint ? Border.all(color: c.line) : null,
              ),
            ),
            const SizedBox(width: 7),
            Text(label, style: AppType.label(17, color: c.ink)),
          ],
        );
    return Wrap(
      spacing: 18,
      runSpacing: 6,
      children: [
        entry(c.holiday, 'Resmî tatil'),
        entry(c.accent, 'Alınacak izin'),
        entry(c.paperTint, 'Hafta sonu'),
      ],
    );
  }
}

class _Plan extends StatelessWidget {
  final LeaveOpportunity plan;

  const _Plan({required this.plan});

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(plan.headline, style: AppType.heading(30, color: c.ink)),
          const SizedBox(height: 2),
          Text(
            plan.title,
            style: AppType.body(16, color: c.ink, strong: true),
          ),
          Text(plan.dateRange, style: AppType.body(16, color: c.inkSoft)),
          const SizedBox(height: 8),
          PlanStrip(plan: plan),
          if (plan.leaveDates.isNotEmpty) ...[
            const SizedBox(height: 7),
            Text(
              'İzin günleri: ${plan.leaveDatesLabel}',
              style: AppType.body(15.5, color: c.ink),
            ),
          ],
        ],
      ),
    );
  }
}

class _Days extends ConsumerWidget {
  const _Days();

  static const List<DayFilter> _filters = [
    DayFilter.all,
    DayFilter.officialHolidays,
    DayFilter.religious,
    DayFilter.national,
    DayFilter.cultural,
    DayFilter.personal,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final filter = ref.watch(selectedDayFilterProvider);
    final days = ref.watch(filteredListDaysProvider);
    final today = ref.watch(todayDateProvider);

    void choose(DayFilter filter) =>
        ref.read(selectedDayFilterProvider.notifier).state = filter;

    final rows = <Widget>[];
    DateTime? month;
    for (final day in days) {
      final itsMonth = DateTime(day.date.year, day.date.month);
      if (itsMonth != month) {
        month = itsMonth;
        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 4),
            child: Text(
              TurkishDateFormatter.monthAndYear(itsMonth),
              style: AppType.heading(25, color: c.ink),
            ),
          ),
        );
      }
      rows.add(
        DayRow(
          day: day,
          today: today,
          onTap: () => openDay(context, day.normalizedDate),
        ),
      );
    }

    return _Sheet(
      title: 'Özel günler',
      children: [
        const SizedBox(height: 8),
        ChoiceTabs<DayFilter>(
          options: [
            for (final filter in _filters) (value: filter, label: filter.label),
          ],
          selected: filter,
          onSelected: choose,
        ),
        if (rows.isEmpty)
          _NoDays(filter: filter, onShowAll: () => choose(DayFilter.all)),
        ...rows,
      ],
    );
  }
}

class _NoDays extends StatelessWidget {
  final DayFilter filter;
  final VoidCallback onShowAll;

  const _NoDays({required this.filter, required this.onShowAll});

  @override
  Widget build(BuildContext context) {
    final personal = filter == DayFilter.personal;
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            personal
                ? 'Henüz kişisel bir gün eklemedin.'
                : 'Bu dönemde böyle bir gün yok.',
            style: AppType.body(16, color: CalendarColors.of(context).ink),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (personal)
                FilledButton(
                  onPressed: () => AddPersonalDaySheet.show(context),
                  child: const Text('Gün ekle'),
                ),
              OutlinedButton(
                onPressed: onShowAll,
                child: const Text('Tüm günleri göster'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
