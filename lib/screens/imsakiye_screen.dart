import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/hijri_converter.dart';
import '../models/prayer_times.dart';
import '../providers/special_days_providers.dart';
import '../repositories/special_days_repository.dart';
import '../widgets/modern_ui.dart';

enum _ImsakiyeMode { daily, ramadan }

class ImsakiyeScreen extends ConsumerStatefulWidget {
  const ImsakiyeScreen({super.key});

  @override
  ConsumerState<ImsakiyeScreen> createState() => _ImsakiyeScreenState();
}

class _ImsakiyeScreenState extends ConsumerState<ImsakiyeScreen> {
  _ImsakiyeMode _mode = _ImsakiyeMode.daily;
  late DateTime _selectedDate;
  late int _ramadanYear;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = TurkishDateFormatter.dateOnly(now);
    _ramadanYear = now.month >= 4 && now.year < 2028 ? now.year + 1 : now.year;
    if (!SpecialDaysRepository.supportedYears.contains(_ramadanYear)) {
      _ramadanYear = 2027;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cityId = ref.watch(
      appSettingsProvider.select((s) => s.selectedCityId),
    );
    final accent = ref.watch(
      appSettingsProvider.select((s) => s.themeAccent),
    );
    final city = TurkishCity.byId(cityId);
    final prayerService = ref.watch(prayerTimesServiceProvider);
    final now = ref.watch(currentDateTimeProvider);
    final today = ref.watch(todayDateProvider);

    final todayTimings = prayerService.calculateForDate(
      city: city,
      date: today,
    );
    final nextEntry = todayTimings.nextPrayerAfter(now) ??
        (
          label: 'İmsak (Yarın)',
          time: prayerService
              .calculateForDate(
                city: city,
                date: today.add(const Duration(days: 1)),
              )
              .imsak,
        );

    final selectedTimings = prayerService.calculateForDate(
      city: city,
      date: _selectedDate,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Namaz Vakitleri & İmsakiye'),
        actions: [
          ModernPill(
            label: city.name,
            icon: Icons.location_on_rounded,
            selected: true,
            accentColor: const Color(0xFF059669),
            onTap: () => _pickCity(context, city),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: AmbientBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 940),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _NextPrayerHeroCard(
                  city: city,
                  nextLabel: nextEntry.label,
                  nextTime: nextEntry.time,
                  now: now,
                ),
                const SizedBox(height: 16),
                ModernSegmentedControl<_ImsakiyeMode>(
                  items: const [
                    (
                      value: _ImsakiyeMode.daily,
                      label: 'Günlük Vakitler',
                      icon: Icons.access_time_filled_rounded,
                    ),
                    (
                      value: _ImsakiyeMode.ramadan,
                      label: 'Ramazan İmsakiyesi',
                      icon: Icons.nights_stay_rounded,
                    ),
                  ],
                  selected: _mode,
                  onChanged: (m) => setState(() => _mode = m),
                ),
                const SizedBox(height: 16),
                if (_mode == _ImsakiyeMode.daily) ...[
                  BentoCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Önceki Gün',
                          onPressed: () {
                            setState(() {
                              _selectedDate = _selectedDate.subtract(
                                const Duration(days: 1),
                              );
                            });
                          },
                          icon: const Icon(Icons.chevron_left_rounded),
                          visualDensity: VisualDensity.compact,
                        ),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: _pickDate,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Column(
                                children: [
                                  Text(
                                    TurkishDateFormatter.fullDateWithWeekday(
                                      _selectedDate,
                                    ),
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Hicrî: ${HijriConverter.fromGregorian(_selectedDate).format()}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: const Color(0xFF059669),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_selectedDate != today) ...[
                          ModernPill(
                            label: 'Bugün',
                            selected: false,
                            onTap: () => setState(() => _selectedDate = today),
                          ),
                          const SizedBox(width: 6),
                        ],
                        IconButton.filledTonal(
                          tooltip: 'Sonraki Gün',
                          onPressed: () {
                            setState(() {
                              _selectedDate = _selectedDate.add(
                                const Duration(days: 1),
                              );
                            });
                          },
                          icon: const Icon(Icons.chevron_right_rounded),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 620 ? 3 : 2;
                      const spacing = 12.0;
                      final width =
                          (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      final activeNext = _selectedDate == today
                          ? todayTimings.nextPrayerAfter(now)?.label
                          : null;

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: selectedTimings.entries.map((entry) {
                          final isHighlighted = entry.label == activeNext;
                          const emerald = Color(0xFF059669);

                          return SizedBox(
                            width: width,
                            child: BentoCard(
                              padding: const EdgeInsets.all(16),
                              color: isHighlighted
                                  ? emerald.withValues(
                                      alpha: theme.brightness == Brightness.dark
                                          ? 0.2
                                          : 0.1,
                                    )
                                  : null,
                              border: isHighlighted
                                  ? Border.all(
                                      color: emerald.withValues(alpha: 0.6),
                                      width: 1.6,
                                    )
                                  : null,
                              child: Row(
                                children: [
                                  SquircleIconBadge(
                                    icon: _iconForPrayer(entry.label),
                                    color: isHighlighted
                                        ? emerald
                                        : scheme.onSurfaceVariant,
                                    size: 40,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                entry.label,
                                                style: theme
                                                    .textTheme.labelMedium
                                                    ?.copyWith(
                                                  color: isHighlighted
                                                      ? emerald
                                                      : scheme.onSurfaceVariant,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            if (isHighlighted)
                                              Container(
                                                width: 7,
                                                height: 7,
                                                decoration: const BoxDecoration(
                                                  color: emerald,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          DailyPrayerTimes.formatHm(entry.time),
                                          style: theme.textTheme.titleLarge
                                              ?.copyWith(
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: -0.4,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${city.name} $_ramadanYear Ramazan İmsakiyesi',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: SpecialDaysRepository.supportedYears.map((y) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ModernPill(
                            label: '$y Ramazan',
                            selected: _ramadanYear == y,
                            accentColor: accent.vibrant,
                            onTap: () => setState(() => _ramadanYear = y),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _RamadanTableCard(
                    days: prayerService.buildRamadanImsakiye(
                      city: city,
                      year: _ramadanYear,
                    ),
                    today: today,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconForPrayer(String label) {
    return switch (label) {
      'İmsak' => Icons.dark_mode_outlined,
      'Güneş' => Icons.wb_twilight_rounded,
      'Öğle' => Icons.wb_sunny_rounded,
      'İkindi' => Icons.sunny_snowing,
      'Akşam' => Icons.nights_stay_outlined,
      _ => Icons.bedtime_rounded,
    };
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2028, 12, 31),
    );
    if (picked != null) {
      setState(() => _selectedDate = TurkishDateFormatter.dateOnly(picked));
    }
  }

  Future<void> _pickCity(BuildContext context, TurkishCity current) async {
    final selected = await showModalBottomSheet<TurkishCity>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  'Şehir Seçin',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: TurkishCity.majorCities.length,
                  itemBuilder: (context, index) {
                    final item = TurkishCity.majorCities[index];
                    final isCurrent = item.id == current.id;
                    return ListTile(
                      leading: Icon(
                        isCurrent
                            ? Icons.radio_button_checked_rounded
                            : Icons.location_city_rounded,
                        color: isCurrent
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      title: Text(
                        item.name,
                        style: TextStyle(
                          fontWeight:
                              isCurrent ? FontWeight.w800 : FontWeight.w500,
                        ),
                      ),
                      onTap: () => Navigator.pop(context, item),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      await ref.read(appSettingsProvider.notifier).setSelectedCity(selected.id);
    }
  }
}

class _NextPrayerHeroCard extends StatelessWidget {
  final TurkishCity city;
  final String nextLabel;
  final DateTime nextTime;
  final DateTime now;

  const _NextPrayerHeroCard({
    required this.city,
    required this.nextLabel,
    required this.nextTime,
    required this.now,
  });

  @override
  Widget build(BuildContext context) {
    final diff = nextTime.difference(now);
    final safe = diff.isNegative ? Duration.zero : diff;
    final h = safe.inHours.toString().padLeft(2, '0');
    final m = safe.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = safe.inSeconds.remainder(60).toString().padLeft(2, '0');

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF059669),
            Color(0xFF022C22),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF059669).withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -30,
              child: IgnorePointer(
                child: Icon(
                  Icons.mosque_rounded,
                  size: 160,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${city.name.toUpperCase()} • SIRADAKİ VAKİT',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$nextLabel • ${DailyPrayerTimes.formatHm(nextTime)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$h : $m : $s kaldı',
                          style: const TextStyle(
                            color: Color(0xFFA7F3D0),
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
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

class _RamadanTableCard extends StatelessWidget {
  final List<DailyPrayerTimes> days;
  final DateTime today;

  const _RamadanTableCard({
    required this.days,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BentoCard(
      padding: const EdgeInsets.all(8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 46,
          dataRowMinHeight: 42,
          dataRowMaxHeight: 46,
          columnSpacing: 20,
          columns: const [
            DataColumn(label: Text('Gün')),
            DataColumn(label: Text('Tarih')),
            DataColumn(label: Text('İmsak (Sahur)')),
            DataColumn(label: Text('Güneş')),
            DataColumn(label: Text('Öğle')),
            DataColumn(label: Text('İkindi')),
            DataColumn(label: Text('Akşam (İftar)')),
            DataColumn(label: Text('Yatsı')),
          ],
          rows: List.generate(days.length, (index) {
            final item = days[index];
            final isToday = item.date == today;
            return DataRow(
              selected: isToday,
              cells: [
                DataCell(
                  Text(
                    '${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                DataCell(
                  Text(
                    '${item.date.day} ${TurkishDateFormatter.shortMonthName(item.date.month)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                DataCell(
                  Text(
                    DailyPrayerTimes.formatHm(item.imsak),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF059669),
                    ),
                  ),
                ),
                DataCell(Text(DailyPrayerTimes.formatHm(item.gunes))),
                DataCell(Text(DailyPrayerTimes.formatHm(item.ogle))),
                DataCell(Text(DailyPrayerTimes.formatHm(item.ikindi))),
                DataCell(
                  Text(
                    DailyPrayerTimes.formatHm(item.aksam),
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: theme.brightness == Brightness.dark
                          ? const Color(0xFFFBBF24)
                          : const Color(0xFFB45309),
                    ),
                  ),
                ),
                DataCell(Text(DailyPrayerTimes.formatHm(item.yatsi))),
              ],
            );
          }),
        ),
      ),
    );
  }
}
