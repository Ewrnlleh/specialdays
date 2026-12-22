import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/hijri_converter.dart';
import '../models/prayer_times.dart';
import '../providers/special_days_providers.dart';
import '../repositories/special_days_repository.dart';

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
          FilledButton.tonalIcon(
            onPressed: () => _pickCity(context, city),
            icon: const Icon(Icons.location_on_rounded, size: 18),
            label: Text(city.name),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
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
              SegmentedButton<_ImsakiyeMode>(
                segments: const [
                  ButtonSegment(
                    value: _ImsakiyeMode.daily,
                    icon: Icon(Icons.access_time_filled_rounded),
                    label: Text('Günlük Vakitler'),
                  ),
                  ButtonSegment(
                    value: _ImsakiyeMode.ramadan,
                    icon: Icon(Icons.nights_stay_rounded),
                    label: Text('Ramazan İmsakiyesi'),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (s) => setState(() => _mode = s.first),
              ),
              const SizedBox(height: 16),
              if (_mode == _ImsakiyeMode.daily) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Önceki Gün',
                          onPressed: () {
                            setState(() {
                              _selectedDate = _selectedDate.subtract(
                                const Duration(days: 1),
                              );
                            });
                          },
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: _pickDate,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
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
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_selectedDate != today)
                          TextButton(
                            onPressed: () =>
                                setState(() => _selectedDate = today),
                            child: const Text('Bugün'),
                          ),
                        IconButton(
                          tooltip: 'Sonraki Gün',
                          onPressed: () {
                            setState(() {
                              _selectedDate = _selectedDate.add(
                                const Duration(days: 1),
                              );
                            });
                          },
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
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
                        return SizedBox(
                          width: width,
                          child: Card(
                            color:
                                isHighlighted ? scheme.primaryContainer : null,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Icon(
                                    _iconForPrayer(entry.label),
                                    color: isHighlighted
                                        ? scheme.primary
                                        : scheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          entry.label,
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            color: isHighlighted
                                                ? scheme.onPrimaryContainer
                                                : scheme.onSurfaceVariant,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          DailyPrayerTimes.formatHm(entry.time),
                                          style: theme.textTheme.titleLarge
                                              ?.copyWith(
                                            fontWeight: FontWeight.w900,
                                            color: isHighlighted
                                                ? scheme.primary
                                                : scheme.onSurface,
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
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${city.name} $_ramadanYear Ramazan İmsakiyesi',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SegmentedButton<int>(
                      showSelectedIcon: false,
                      segments: [
                        for (final y in SpecialDaysRepository.supportedYears)
                          ButtonSegment(value: y, label: Text('$y')),
                      ],
                      selected: {_ramadanYear},
                      onSelectionChanged: (s) =>
                          setState(() => _ramadanYear = s.first),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF059669),
            Color(0xFF064E3B),
          ],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${city.name} • Sıradaki Vakit',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$nextLabel (${DailyPrayerTimes.formatHm(nextTime)})',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Kalan süre: $h:$m:$s',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mosque_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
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
    final scheme = theme.colorScheme;

    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 44,
          dataRowMinHeight: 40,
          dataRowMaxHeight: 44,
          columnSpacing: 18,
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
                  ),
                ),
                DataCell(
                  Text(
                    DailyPrayerTimes.formatHm(item.imsak),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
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
