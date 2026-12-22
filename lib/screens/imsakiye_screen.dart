import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/hijri_converter.dart';
import '../models/prayer_times.dart';
import '../providers/special_days_providers.dart';
import '../repositories/special_days_repository.dart';
import '../widgets/modern_ui.dart';

class ImsakiyeScreen extends ConsumerStatefulWidget {
  const ImsakiyeScreen({super.key});

  @override
  ConsumerState<ImsakiyeScreen> createState() => _ImsakiyeScreenState();
}

class _ImsakiyeScreenState extends ConsumerState<ImsakiyeScreen> {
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
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);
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
    final activeNextLabel = _selectedDate == today
        ? todayTimings.nextPrayerAfter(now)?.label
        : null;

    final diff = nextEntry.time.difference(now);
    final safe = diff.isNegative ? Duration.zero : diff;
    final countdownStr = '${safe.inHours.toString().padLeft(2, '0')}:'
        '${safe.inMinutes.remainder(60).toString().padLeft(2, '0')}:'
        '${safe.inSeconds.remainder(60).toString().padLeft(2, '0')}';

    final ramadanDays = prayerService.buildRamadanImsakiye(
      city: city,
      year: _ramadanYear,
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              runSpacing: 14,
              spacing: 16,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DİYANET VAKİTLERİ • HİCRÎ ${HijriConverter.fromGregorian(_selectedDate).format().toUpperCase()}',
                      style: TextStyle(
                        fontFamily: ed.monoFamily,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: ed.cypress,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${city.name} Namaz Vakitleri',
                      style: TextStyle(
                        fontFamily: ed.serifFamily,
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: ed.ink,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    EditorialPill(
                      label: 'Şehir: ${city.name}',
                      icon: Icons.location_on_outlined,
                      selected: true,
                      onTap: () => _pickCityDialog(context, ed, city),
                    ),
                    EditorialPill(
                      label: TurkishDateFormatter.fullDate(_selectedDate),
                      icon: Icons.calendar_today_outlined,
                      selected: false,
                      onTap: _pickDate,
                    ),
                    if (_selectedDate != today)
                      EditorialPill(
                        label: 'Bugün',
                        selected: false,
                        onTap: () => setState(() => _selectedDate = today),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: ed.cypress.withValues(alpha: 0.11),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: ed.cypress.withValues(alpha: 0.3)),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 6,
                children: [
                  Text(
                    'Sıradaki Vakit: ${nextEntry.label} (${DailyPrayerTimes.formatHm(nextEntry.time)})',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ed.ink,
                    ),
                  ),
                  Text(
                    'KALAN SÜRE  $countdownStr',
                    style: TextStyle(
                      fontFamily: ed.monoFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: ed.cypress,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final isSixCol = constraints.maxWidth >= 780;
                final entries = selectedTimings.entries;

                if (isSixCol) {
                  return Container(
                    decoration: BoxDecoration(
                      color: ed.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ed.lineStrong),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Row(
                      children: List.generate(entries.length, (i) {
                        final entry = entries[i];
                        final isNext = entry.label == activeNextLabel;
                        return Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 24,
                              horizontal: 14,
                            ),
                            decoration: BoxDecoration(
                              color: isNext ? ed.ink : ed.surface,
                              border: i < entries.length - 1
                                  ? Border(right: BorderSide(color: ed.line))
                                  : null,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  entry.label.toUpperCase(),
                                  style: TextStyle(
                                    fontFamily: ed.monoFamily,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.1,
                                    color: isNext
                                        ? ed.paper.withValues(alpha: 0.7)
                                        : ed.inkMuted,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  DailyPrayerTimes.formatHm(entry.time),
                                  style: TextStyle(
                                    fontFamily: ed.monoFamily,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: isNext ? ed.paper : ed.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  );
                }

                const gap = 10.0;
                final colWidth = (constraints.maxWidth - gap) / 2;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: entries.map((entry) {
                    final isNext = entry.label == activeNextLabel;
                    return SizedBox(
                      width: colWidth,
                      child: EditorialBox(
                        color: isNext ? ed.ink : ed.surface,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                entry.label,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: isNext ? ed.paper : ed.inkSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              DailyPrayerTimes.formatHm(entry.time),
                              style: TextStyle(
                                fontFamily: ed.monoFamily,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: isNext ? ed.paper : ed.ink,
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
            const SizedBox(height: 46),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 16,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RAMAZAN TAKVİMİ • ${city.name.toUpperCase()}',
                      style: TextStyle(
                        fontFamily: ed.monoFamily,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: ed.cypress,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$_ramadanYear Ramazan İmsakiyesi',
                      style: TextStyle(
                        fontFamily: ed.serifFamily,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: ed.ink,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  children: SpecialDaysRepository.supportedYears.map((y) {
                    return EditorialPill(
                      label: '$y',
                      selected: _ramadanYear == y,
                      onTap: () => setState(() => _ramadanYear = y),
                    );
                  }).toList(),
                ),
              ],
            ),
            const SizedBox(height: 18),
            EditorialBox(
              padding: EdgeInsets.zero,
              child: LayoutBuilder(
                builder: (context, tableConstraints) {
                  final tableWidth = tableConstraints.maxWidth < 760
                      ? 760.0
                      : tableConstraints.maxWidth;

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: tableWidth,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: ed.surfaceMuted,
                              border: Border(
                                bottom: BorderSide(color: ed.lineStrong),
                              ),
                            ),
                            child: Row(
                              children: [
                                _headerCell('GÜN', 1, ed),
                                _headerCell('TARİH', 3, ed),
                                _headerCell('İMSAK (SAHUR)', 2, ed),
                                _headerCell('GÜNEŞ', 2, ed),
                                _headerCell('ÖĞLE', 2, ed),
                                _headerCell('İKİNDİ', 2, ed),
                                _headerCell('AKŞAM (İFTAR)', 2, ed),
                                _headerCell('YATSI', 2, ed),
                              ],
                            ),
                          ),
                          ...List.generate(ramadanDays.length, (i) {
                            final item = ramadanDays[i];
                            final isToday = item.date == today;
                            final rowBg = isToday
                                ? ed.cypress.withValues(alpha: 0.14)
                                : (i.isOdd
                                    ? ed.surfaceMuted.withValues(alpha: 0.38)
                                    : ed.surface);

                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 13,
                              ),
                              decoration: BoxDecoration(
                                color: rowBg,
                                border: i < ramadanDays.length - 1
                                    ? Border(bottom: BorderSide(color: ed.line))
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      (i + 1).toString().padLeft(2, '0'),
                                      style: TextStyle(
                                        fontFamily: ed.monoFamily,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: ed.inkMuted,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      '${item.date.day} ${TurkishDateFormatter.monthName(item.date.month)}, '
                                      '${TurkishDateFormatter.shortWeekdayNames[item.date.weekday - 1]}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: ed.ink,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      DailyPrayerTimes.formatHm(item.imsak),
                                      style: TextStyle(
                                        fontFamily: ed.monoFamily,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: ed.cypress,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: _monoCell(item.gunes, ed),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: _monoCell(item.ogle, ed),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: _monoCell(item.ikindi, ed),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      DailyPrayerTimes.formatHm(item.aksam),
                                      style: TextStyle(
                                        fontFamily: ed.monoFamily,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: ed.vermilion,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: _monoCell(item.yatsi, ed),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerCell(String label, int flex, EditorialStyle ed) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: ed.monoFamily,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: ed.inkSecondary,
        ),
      ),
    );
  }

  Widget _monoCell(DateTime dt, EditorialStyle ed) {
    return Text(
      DailyPrayerTimes.formatHm(dt),
      style: TextStyle(
        fontFamily: ed.monoFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: ed.inkSecondary,
      ),
    );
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

  Future<void> _pickCityDialog(
    BuildContext context,
    EditorialStyle ed,
    TurkishCity current,
  ) async {
    String filter = '';
    final selected = await showDialog<TurkishCity>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = TurkishCity.majorCities
                .where(
                  (c) => c.name.toLowerCase().contains(filter.toLowerCase()),
                )
                .toList(growable: false);

            return Dialog(
              backgroundColor: ed.surface,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: ed.lineStrong),
              ),
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: 440, maxHeight: 520),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Şehir Seçin',
                        style: TextStyle(
                          fontFamily: ed.serifFamily,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: ed.ink,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        autofocus: true,
                        onChanged: (v) => setModalState(() => filter = v),
                        decoration: const InputDecoration(
                          hintText: 'Şehir ara...',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (context, index) =>
                              Divider(height: 1, color: ed.line),
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            final isCurrent = item.id == current.id;
                            return ListTile(
                              dense: true,
                              title: Text(
                                item.name,
                                style: TextStyle(
                                  fontWeight: isCurrent
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: ed.ink,
                                ),
                              ),
                              trailing: isCurrent
                                  ? Icon(
                                      Icons.check_rounded,
                                      size: 18,
                                      color: ed.cypress,
                                    )
                                  : null,
                              onTap: () => Navigator.pop(context, item),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (selected != null) {
      await ref.read(appSettingsProvider.notifier).setSelectedCity(selected.id);
    }
  }
}
