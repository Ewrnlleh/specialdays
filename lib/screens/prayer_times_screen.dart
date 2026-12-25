import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/hijri_converter.dart';
import '../models/prayer_times.dart';
import '../providers/special_days_providers.dart';
import '../widgets/choice_tabs.dart';
import '../widgets/city_picker.dart';
import '../widgets/date_picker.dart';
import '../widgets/day_leaf.dart';
import '../widgets/pressable.dart';
import '../widgets/wall_page.dart';

/// Prayer times for any province and day, and the timetable of a Ramadan.
class PrayerTimesScreen extends ConsumerStatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  ConsumerState<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends ConsumerState<PrayerTimesScreen> {
  /// The day looked at; null follows today.
  DateTime? _chosen;

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final now = ref.watch(turkeyMinuteProvider);
    final today = DateTime(now.year, now.month, now.day);
    final date = _chosen ?? today;

    return WallPage(
      name: 'prayer-times',
      children: [
        _Toolbar(
          date: date,
          isToday: date == today,
          onShow: (date) =>
              setState(() => _chosen = date == today ? null : date),
          onToday: () => setState(() => _chosen = null),
        ),
        const SizedBox(height: 10),
        _Headline(date: date, today: today, now: now),
        const SizedBox(height: 8),
        _DayLine(date: date, now: date == today ? now : null),
        const SizedBox(height: 8),
        ColoredBox(color: c.paper, child: PrayerRow(date: date, large: true)),
        const SizedBox(height: 12),
        Text(
          'Vakitler Diyanet’in yöntemiyle hesaplanır; yayımlanan takvimden '
          'en çok 1 dakika ayrılabilir.',
          style: AppType.body(15, color: c.onWallSoft),
        ),
        const SizedBox(height: 30),
        _Ramadan(today: today),
      ],
    );
  }
}

class _Toolbar extends ConsumerWidget {
  final DateTime date;
  final bool isToday;
  final ValueChanged<DateTime> onShow;
  final VoidCallback onToday;

  const _Toolbar({
    required this.date,
    required this.isToday,
    required this.onShow,
    required this.onToday,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final style = AppTheme.wallButton(c);
    final text = AppType.label(23, color: c.onWall, strong: true);

    Widget dropdown(String label, VoidCallback onTap) => Pressable(
          onTap: onTap,
          color: c.onWall,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(label, style: text)),
                Icon(Icons.arrow_drop_down_rounded, color: c.onWall),
              ],
            ),
          ),
        );

    return Wrap(
      spacing: 14,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        dropdown(
          ref.watch(selectedCityProvider).name,
          () => CityPicker.show(context),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Önceki gün',
              onPressed: () => onShow(_shift(-1)),
              style: style,
              icon: const Icon(Icons.chevron_left_rounded, size: 28),
            ),
            Flexible(
              child: dropdown(
                TurkishDateFormatter.fullDateWithWeekday(date),
                () => _pick(context),
              ),
            ),
            IconButton(
              tooltip: 'Sonraki gün',
              onPressed: () => onShow(_shift(1)),
              style: style,
              icon: const Icon(Icons.chevron_right_rounded, size: 28),
            ),
          ],
        ),
        if (!isToday)
          TextButton(
            onPressed: onToday,
            style: style,
            child: const Text('Bugüne dön'),
          ),
      ],
    );
  }

  DateTime _shift(int days) => DateTime(date.year, date.month, date.day + days);

  Future<void> _pick(BuildContext context) async {
    final picked = await pickDate(
      context,
      initial: date,
      first: DateTime(date.year - 10),
      last: DateTime(date.year + 10, 12, 31),
    );
    if (picked != null) onShow(picked);
  }
}

/// How long it is to the next prayer or, on another day, how far away that
/// day is.
class _Headline extends ConsumerWidget {
  final DateTime date;
  final DateTime today;
  final DateTime now;

  const _Headline({
    required this.date,
    required this.today,
    required this.now,
  });

  static const Map<String, String> _dative = {
    'İmsak': 'İmsak’a',
    'Güneş': 'Güneş’e',
    'Öğle': 'Öğle’ye',
    'İkindi': 'İkindi’ye',
    'Akşam': 'Akşam’a',
    'Yatsı': 'Yatsı’ya',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomy = MediaQuery.sizeOf(context).width >= 720;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        date == today ? _toNextPrayer(ref) : _distance(),
        style: AppType.heading(
          roomy ? 92 : 46,
          color: CalendarColors.of(context).onWall,
        ).copyWith(height: 1),
      ),
    );
  }

  String _toNextPrayer(WidgetRef ref) {
    final (:label, :time) = ref.watch(prayerTimesServiceProvider).nextPrayer(
          city: ref.watch(selectedCityProvider),
          now: now,
        );
    final left = time.difference(now);
    final minutes = left.inMinutes.remainder(60);
    return [
      _dative[label]!,
      if (left.inHours > 0) '${left.inHours} saat',
      if (minutes > 0) '$minutes dakika',
    ].join(' ');
  }

  String _distance() {
    final days = TurkishDateFormatter.daysBetween(today, date);
    return days > 1
        ? '$days gün sonra'
        : TurkishDateFormatter.relativeDayLabel(date, reference: today);
  }
}

/// The 24 hours of a day to scale: night, twilight and daylight, with a mark
/// at the present moment.
class _DayLine extends ConsumerWidget {
  final DateTime date;
  final DateTime? now;

  const _DayLine({required this.date, required this.now});

  static const int _minutesOfDay = 24 * 60;

  static int _minutes(DateTime time) => time.hour * 60 + time.minute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final times = ref.watch(prayerTimesServiceProvider).calculateForDate(
          city: ref.watch(selectedCityProvider),
          date: date,
        );
    final twilight = Color.lerp(c.wallDeep, c.sun, 0.42)!;
    final parts = [
      (_minutes(times.imsak), c.wallDeep),
      (_minutes(times.gunes), twilight),
      (_minutes(times.aksam), c.sun),
      (_minutes(times.yatsi), twilight),
      (_minutesOfDay, c.wallDeep),
    ];
    final label = AppType.label(17, color: c.onWallSoft);

    /// Puts [child] at a share of the day, but never beyond the line's ends.
    Widget at(int minutes, Widget child) => Align(
          alignment: Alignment(2 * minutes / _minutesOfDay - 1, 0),
          child: child,
        );

    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: Column(
          children: [
            SizedBox(
              height: 24,
              child: now == null
                  ? null
                  : at(
                      _minutes(now!),
                      Text(
                        'Şimdi ${DailyPrayerTimes.formatHm(now!)}',
                        style: AppType.label(18, color: c.onWall, strong: true),
                      ),
                    ),
            ),
            SizedBox(
              height: 24,
              child: Stack(
                children: [
                  Row(
                    children: [
                      for (final (index, (end, color)) in parts.indexed)
                        Expanded(
                          flex: end - (index == 0 ? 0 : parts[index - 1].$1),
                          child: ColoredBox(
                            color: color,
                            child: const SizedBox.expand(),
                          ),
                        ),
                    ],
                  ),
                  if (now != null)
                    at(
                      _minutes(now!),
                      Container(
                        width: 8,
                        decoration: BoxDecoration(
                          color: c.onWall,
                          border: Border.symmetric(
                            vertical: BorderSide(color: c.wallDeep, width: 2),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: 26,
              child: Stack(
                children: [
                  for (final hour in const [0, 6, 12, 18, 24])
                    at(
                      hour * 60,
                      Text('${'$hour'.padLeft(2, '0')}:00', style: label),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The timetable of one Ramadan, a row for each day.
class _Ramadan extends ConsumerStatefulWidget {
  final DateTime today;

  const _Ramadan({required this.today});

  @override
  ConsumerState<_Ramadan> createState() => _RamadanState();
}

class _RamadanState extends ConsumerState<_Ramadan> {
  int? _year;

  /// This year's Ramadan until it is over, then the next one.
  int _defaultYear(List<int> years) {
    final (:start, :days) = HijriConverter.ramadanOf(widget.today.year);
    final last = DateTime(start.year, start.month, start.day + days - 1);
    final next = widget.today.year + 1;
    return widget.today.isAfter(last) && years.contains(next)
        ? next
        : widget.today.year;
  }

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final years = ref.watch(availableYearsProvider);
    final year = _year ?? _defaultYear(years);
    final city = ref.watch(selectedCityProvider);
    final days = ref
        .watch(prayerTimesServiceProvider)
        .buildRamadanImsakiye(city: city, year: year);
    final roomy = MediaQuery.sizeOf(context).width >= 600;
    final side = roomy ? 24.0 : 10.0;

    return ColoredBox(
      color: c.paper,
      child: Padding(
        padding: EdgeInsets.fromLTRB(side, 18, side, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Ramazan $year imsakiyesi',
              style: AppType.heading(38, color: c.ink),
            ),
            const SizedBox(height: 4),
            Text(
              '${city.name} için, ${_dayAndMonth(days.first.date)} – '
              '${_dayAndMonth(days.last.date)}',
              style: AppType.body(16, color: c.inkSoft),
            ),
            const SizedBox(height: 12),
            ChoiceTabs<int>(
              options: [
                for (final year in years) (value: year, label: '$year'),
              ],
              selected: year,
              onSelected: (year) => setState(() => _year = year),
            ),
            const SizedBox(height: 14),
            _RamadanTable(days: days, today: widget.today, roomy: roomy),
          ],
        ),
      ),
    );
  }

  static String _dayAndMonth(DateTime date) =>
      '${date.day} ${TurkishDateFormatter.monthName(date.month)}';
}

class _RamadanTable extends StatelessWidget {
  final List<DailyPrayerTimes> days;
  final DateTime today;
  final bool roomy;

  const _RamadanTable({
    required this.days,
    required this.today,
    required this.roomy,
  });

  /// Fasting lasts from İmsak to Akşam, so these two stand out.
  static const Set<String> _fast = {'İmsak', 'Akşam'};

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final size = roomy ? 20.0 : 17.0;

    Widget cell(String text, TextStyle style) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(text, softWrap: false, style: style),
        );

    TableRow dayRow(DailyPrayerTimes day) {
      final isToday = day.date == today;
      final color = isToday ? c.onAccent : c.ink;
      return TableRow(
        decoration: BoxDecoration(
          color: isToday ? c.accent : null,
          border: Border(top: BorderSide(color: c.line)),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: cell(
              '${day.date.day} '
              '${TurkishDateFormatter.monthName(day.date.month)} '
              '${TurkishDateFormatter.shortWeekdayNames[day.date.weekday - 1]}',
              AppType.label(size, color: color),
            ),
          ),
          for (final (:label, :time) in day.entries)
            cell(
              DailyPrayerTimes.formatHm(time),
              AppType.table(
                size,
                color: isToday || _fast.contains(label) ? color : c.inkSoft,
                strong: _fast.contains(label),
              ),
            ),
        ],
      );
    }

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: roomy ? 1.3 : 1.05,
      child: Table(
        columnWidths: {0: FlexColumnWidth(roomy ? 1.6 : 1.9)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: cell('Gün', AppType.label(size, color: c.inkSoft)),
              ),
              for (final (:label, time: _) in days.first.entries)
                cell(
                  label,
                  AppType.label(
                    size,
                    color: _fast.contains(label) ? c.ink : c.inkSoft,
                    strong: _fast.contains(label),
                  ),
                ),
            ],
          ),
          for (final day in days) dayRow(day),
        ],
      ),
    );
  }
}
