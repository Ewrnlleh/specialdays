import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/day_labels.dart';
import '../core/utils/greeting_messages.dart';
import '../core/utils/hijri_converter.dart';
import '../core/utils/turkish_text.dart';
import '../core/utils/web_download.dart';
import '../models/prayer_times.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import 'add_personal_day_sheet.dart';
import 'city_picker.dart';
import 'day_mark.dart';
import 'greeting_card_sheet.dart';
import 'leaf.dart';
import 'plan_strip.dart';
import 'pressable.dart';

/// Whether a date is a day off, by the longest holiday that falls on it.
HolidayDuration dayOffOn(List<SpecialDay> events) =>
    events.map((day) => day.holidayDuration).fold(
          HolidayDuration.none,
          (longest, next) => next.dayCount > longest.dayCount ? next : longest,
        );

/// A whole calendar leaf for one date: the numeral, the Hijri date, what the
/// day is, and the prayer times.
class DayLeaf extends ConsumerWidget {
  final DateTime date;
  final double numeralSize;

  /// Called when a link on the leaf has led the calendar to another date.
  final ValueChanged<DateTime>? onTurn;

  const DayLeaf({
    super.key,
    required this.date,
    this.numeralSize = 270,
    this.onTurn,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final events = ref.watch(
      daysByDateMapProvider.select((days) => days[date] ?? const []),
    );
    final corner = AppType.heading(27, color: c.ink);

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(TurkishDateFormatter.monthName(date.month), style: corner),
              Text('${date.year}', style: corner),
            ],
          ),
          SizedBox(height: numeralSize * 0.05),
          Center(
            child: LeafNumeral(
              day: date.day,
              size: numeralSize,
              duration: dayOffOn(events),
            ),
          ),
          SizedBox(height: numeralSize * 0.07),
          Text(
            TurkishDateFormatter.weekdayName(date),
            textAlign: TextAlign.center,
            style: AppType.heading(42, color: c.ink),
          ),
          Text(
            _hijri(date, events),
            textAlign: TextAlign.center,
            style: AppType.body(16.5, color: c.inkSoft),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 14),
          if (events.isEmpty)
            _EmptyDay(date: date, onTurn: onTurn)
          else
            for (final (index, day) in events.indexed) ...[
              if (index > 0) const SizedBox(height: 22),
              _LeafEvent(day: day),
            ],
          const SizedBox(height: 16),
          const Divider(),
          PrayerRow(date: date),
          const Divider(),
          _LeafFooter(date: date),
        ],
      ),
    );
  }
}

String _hijri(DateTime date, List<SpecialDay> events) {
  for (final day in events) {
    if (day.hijriLabel case final label?) return label;
  }
  return HijriConverter.fromGregorian(date).format();
}

class _LeafEvent extends ConsumerWidget {
  final SpecialDay day;

  const _LeafEvent({required this.day});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final distance = TurkishDateFormatter.relativeDayLabel(
      day.date,
      reference: ref.watch(todayDateProvider),
    );
    final plan = day.isOfficialHoliday
        ? ref.watch(leavePlanAroundProvider(day.normalizedDate))
        : null;
    final body = AppType.body(15.5, color: c.ink);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 10),
              child: DayMark.of(day),
            ),
            Expanded(
              child: Text(day.title, style: AppType.heading(28, color: c.ink)),
            ),
            if (day.isCustom) _PersonalDayMenu(day: day),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${day.kindLabel}, ${distance.toLowerCase()}',
          style: AppType.body(15.5, color: c.textFor(day), strong: true),
        ),
        if (!day.isCustom || day.description != CustomDaysNotifier.emptyNote)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(keepSuffixes(day.description), style: body),
          ),
        if (!day.isCustom)
          for (final fact in day.traditions.take(3))
            Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Text(
                keepSuffixes(fact),
                style: body.copyWith(color: c.inkSoft),
              ),
            ),
        if (plan != null) ...[
          const SizedBox(height: 14),
          Text(
            '${plan.headline}: ${plan.dateRange}',
            style: AppType.label(20, color: c.ink, strong: true),
          ),
          const SizedBox(height: 6),
          PlanStrip(plan: plan),
          if (plan.leaveDates.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'İzin günleri: ${plan.leaveDatesLabel}',
              style: AppType.label(17, color: c.inkSoft),
            ),
          ],
        ],
        const SizedBox(height: 14),
        DayActions(day: day),
      ],
    );
  }
}

/// Ways to keep or share a day.
class DayActions extends StatelessWidget {
  final SpecialDay day;

  const DayActions({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton(
          onPressed: () async {
            final opened = await WebActions.openInGoogleCalendar(day);
            if (!opened) await WebActions.downloadIcs(day);
          },
          child: const Text('Google Takvim’e ekle'),
        ),
        OutlinedButton(
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            if (await WebActions.downloadIcs(day)) {
              messenger.showSnackBar(
                const SnackBar(content: Text('Takvim dosyası indirildi.')),
              );
            }
          },
          child: const Text('.ics indir'),
        ),
        OutlinedButton(
          onPressed: () => GreetingCardSheet.show(context, day: day),
          child: Text(
            GreetingHelper.isMemorial(day) ? 'Anma kartı' : 'Tebrik kartı',
          ),
        ),
      ],
    );
  }
}

class _PersonalDayMenu extends ConsumerWidget {
  final SpecialDay day;

  const _PersonalDayMenu({required this.day});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Düzenle',
          onPressed: () => AddPersonalDaySheet.show(context, existingDay: day),
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: 'Sil',
          onPressed: () => _confirmDelete(context, ref),
          icon: const Icon(Icons.delete_outline_rounded),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final days = ref.read(customDaysProvider.notifier);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Bu gün silinsin mi?'),
        content: Text('“${day.title}” takviminden kalkar. Geri alınamaz.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await days.removeCustomDay(day.id);
  }
}

class _EmptyDay extends StatelessWidget {
  final DateTime date;
  final ValueChanged<DateTime>? onTurn;

  const _EmptyDay({required this.date, this.onTurn});

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Bu tarihte özel bir gün yok.',
          style: AppType.body(16, color: c.inkSoft),
        ),
        const SizedBox(height: 8),
        NextDayLink(date: date, onTurn: onTurn),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: () =>
                AddPersonalDaySheet.show(context, initialDate: date),
            child: const Text('Bu tarihe gün ekle'),
          ),
        ),
      ],
    );
  }
}

/// The first special day after [date], as a way to get there.
class NextDayLink extends ConsumerWidget {
  final DateTime date;
  final ValueChanged<DateTime>? onTurn;

  const NextDayLink({super.key, required this.date, this.onTurn});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(nextDayAfterProvider(date));
    if (next == null) return const SizedBox.shrink();

    final distance = TurkishDateFormatter.daysBetween(date, next.date);
    return _DayLine(
      day: next,
      title: 'Sıradaki: ${next.title}',
      details: '$distance gün sonra',
      onTap: () {
        ref.showDate(next.date);
        onTurn?.call(next.normalizedDate);
      },
    );
  }
}

/// A day in three lines at most, so that its height can be planned with.
class _DayLine extends StatelessWidget {
  final SpecialDay day;
  final String title;
  final String details;
  final VoidCallback onTap;

  const _DayLine({
    required this.day,
    required this.title,
    required this.details,
    required this.onTap,
  });

  static const double _titleSize = 21;
  static const double _detailsSize = 18;
  static const double _padding = 7;

  static double height(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final text = 2 * scaler.scale(_titleSize) + scaler.scale(_detailsSize);
    return (text * 1.1 + 2 * _padding).ceilToDouble() + 2;
  }

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _padding),
        child: Row(
          children: [
            DayMark.of(day),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label(
                      _titleSize,
                      color: c.ink,
                      strong: true,
                    ),
                  ),
                  Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label(_detailsSize, color: c.inkSoft),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.inkSoft),
          ],
        ),
      ),
    );
  }
}

/// The six prayer times of [date] side by side. On today's row the next one
/// is marked.
class PrayerRow extends ConsumerWidget {
  final DateTime date;

  /// Lets the times grow with the space they have.
  final bool large;

  const PrayerRow({super.key, required this.date, this.large = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final times = ref.watch(prayerTimesServiceProvider).calculateForDate(
          city: ref.watch(selectedCityProvider),
          date: date,
        );
    final now = ref.watch(turkeyMinuteProvider);
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    final next = isToday ? times.nextPrayerAfter(now)?.label : null;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.1,
      child: LayoutBuilder(
        builder: (context, box) {
          final roomy = large && box.maxWidth >= 600;
          return Row(
            children: [
              for (final (:label, :time) in times.entries)
                Expanded(
                  child: Container(
                    color: label == next ? c.ink : null,
                    padding: EdgeInsets.symmetric(vertical: large ? 16 : 9),
                    child: Column(
                      children: [
                        Text(
                          label,
                          softWrap: false,
                          style: AppType.label(
                            roomy ? 24 : 17,
                            color: label == next ? c.paper : c.inkSoft,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DailyPrayerTimes.formatHm(time),
                          softWrap: false,
                          style: AppType.label(
                            roomy ? 44 : 24,
                            color: label == next ? c.paper : c.ink,
                            strong: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _LeafFooter extends ConsumerWidget {
  final DateTime date;

  const _LeafFooter({required this.date});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final dayOfYear =
        TurkishDateFormatter.daysBetween(DateTime(date.year), date) + 1;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Pressable(
            onTap: () => CityPicker.show(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    ref.watch(selectedCityProvider).name,
                    style: AppType.label(18, color: c.ink, strong: true),
                  ),
                  Icon(Icons.arrow_drop_down_rounded, color: c.ink, size: 22),
                ],
              ),
            ),
          ),
          const Spacer(),
          Text(
            'Yılın $dayOfYear. günü',
            style: AppType.label(18, color: c.inkSoft),
          ),
        ],
      ),
    );
  }
}

/// The leaf as it hangs above the month on a phone: the date at a glance and
/// what the day is. A tap opens the whole leaf.
class CompactLeaf extends ConsumerWidget {
  final DateTime date;
  final VoidCallback onOpen;

  const CompactLeaf({super.key, required this.date, required this.onOpen});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final events = ref.watch(
      daysByDateMapProvider.select((days) => days[date] ?? const []),
    );
    final distance = TurkishDateFormatter.relativeDayLabel(
      date,
      reference: ref.watch(todayDateProvider),
    ).toLowerCase();
    final dateText = Pressable(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            LeafNumeral(day: date.day, size: 164, duration: dayOffOn(events)),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    TurkishDateFormatter.monthAndYear(date),
                    style: AppType.label(23, color: c.ink, strong: true),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      TurkishDateFormatter.weekdayName(date),
                      style: AppType.heading(38, color: c.ink),
                    ),
                  ),
                  Text(
                    _hijri(date, events),
                    style: AppType.body(15.5, color: c.inkSoft),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    // The same height on every date, so that the month below stays put.
    final eventText = Container(
      height: _DayLine.height(context) + 6,
      padding: const EdgeInsets.fromLTRB(18, 0, 12, 0),
      alignment: Alignment.center,
      child: events.isEmpty
          ? NextDayLink(date: date)
          : _DayLine(
              day: events.first,
              title: events.first.title,
              details: events.length > 1
                  ? 've ${events.length - 1} özel gün daha'
                  : '${events.first.kindLabel}, $distance',
              onTap: onOpen,
            ),
    );

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: LayoutBuilder(
        // Half of this is what the longest weekday needs beside the numeral.
        builder: (context, box) => box.maxWidth < 620
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  dateText,
                  const Divider(indent: 18, endIndent: 18),
                  eventText,
                ],
              )
            : Row(
                children: [
                  Expanded(child: dateText),
                  Expanded(child: eventText),
                ],
              ),
      ),
    );
  }
}
