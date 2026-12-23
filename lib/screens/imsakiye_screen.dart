import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/hijri_converter.dart';
import '../models/prayer_times.dart';
import '../providers/special_days_providers.dart';
import '../services/prayer_times_service.dart';
import '../widgets/modern_ui.dart';

class ImsakiyeScreen extends ConsumerStatefulWidget {
  const ImsakiyeScreen({super.key});

  @override
  ConsumerState<ImsakiyeScreen> createState() => _ImsakiyeScreenState();
}

class _ImsakiyeScreenState extends ConsumerState<ImsakiyeScreen> {
  DateTime? _overrideDate;
  int? _selectedRamadanYear;

  @override
  Widget build(BuildContext context) {
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);
    final availableYears = ref.watch(availableYearsProvider);
    final allDays = ref.watch(allSpecialDaysProvider).valueOrNull ?? const [];
    final cityId = ref.watch(
      appSettingsProvider.select((s) => s.selectedCityId),
    );
    final city = TurkishCity.byId(cityId);
    final prayerService = ref.watch(prayerTimesServiceProvider);
    final now = ref.watch(currentDateTimeProvider);
    final today = ref.watch(todayDateProvider);
    final selectedDate = _overrideDate ?? today;

    final defaultRamadanYear =
        today.month >= 4 && availableYears.contains(today.year + 1)
            ? today.year + 1
            : (availableYears.contains(today.year)
                ? today.year
                : availableYears.last);
    final ramadanYear = (_selectedRamadanYear != null &&
            availableYears.contains(_selectedRamadanYear))
        ? _selectedRamadanYear!
        : defaultRamadanYear;

    final todayTimings = prayerService.calculateForDate(
      city: city,
      date: today,
    );
    final nextEntry = todayTimings.nextPrayerAfter(now) ??
        (
          label: 'İmsak',
          time: prayerService
              .calculateForDate(
                city: city,
                date: today.add(const Duration(days: 1)),
              )
              .imsak,
        );

    final selectedTimings = prayerService.calculateForDate(
      city: city,
      date: selectedDate,
    );
    final activeNextLabel = selectedDate == today
        ? (todayTimings.nextPrayerAfter(now)?.label ?? 'İmsak')
        : null;

    final diff = nextEntry.time.difference(now);
    final safe = diff.isNegative ? Duration.zero : diff;
    final countdownStr = '${safe.inHours.toString().padLeft(2, '0')}:'
        '${safe.inMinutes.remainder(60).toString().padLeft(2, '0')}:'
        '${safe.inSeconds.remainder(60).toString().padLeft(2, '0')}';

    DateTime? ramadanStartFromJson;
    for (final d in allDays) {
      if (d.date.year == ramadanYear &&
          d.title.toLowerCase().contains('ramazan başlangıcı')) {
        ramadanStartFromJson = d.normalizedDate;
        break;
      }
    }

    final ramadanDays = prayerService.buildRamadanImsakiye(
      city: city,
      year: ramadanYear,
      ramadanStartOverride:
          PrayerTimesService.ramadanRanges.containsKey(ramadanYear)
              ? null
              : ramadanStartFromJson,
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1360),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 48),
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0A1F1A),
                    Color(0xFF0F172A),
                  ],
                ),
                border: Border.all(color: const Color(0xFF1F3A33)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0A1F1A).withValues(alpha: 0.18),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 16,
                      runSpacing: 14,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Diyanet Vakitleri • Hicrî ${HijriConverter.fromGregorian(selectedDate).format()}',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF6EE7B7),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${city.name} Namaz Vakitleri',
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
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
                            _HeroActionPill(
                              icon: Icons.location_on_outlined,
                              label: '${city.plateLabel} ${city.name}',
                              onTap: () => _pickCityDialog(context, ed, city),
                            ),
                            _HeroActionPill(
                              icon: Icons.calendar_today_outlined,
                              label: TurkishDateFormatter.fullDate(
                                selectedDate,
                              ),
                              onTap: () =>
                                  _pickDate(selectedDate, availableYears),
                            ),
                            if (selectedDate != today)
                              _HeroActionPill(
                                label: 'Bugün',
                                onTap: () =>
                                    setState(() => _overrideDate = null),
                              ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981)
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFF34D399)
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${nextEntry.label}: ',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFA7F3D0),
                                    ),
                                  ),
                                  Text(
                                    countdownStr,
                                    style: TextStyle(
                                      fontFamily: ed.monoFamily,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isSixCol = constraints.maxWidth >= 720;
                        final entries = selectedTimings.entries;

                        if (isSixCol) {
                          return Row(
                            children: List.generate(entries.length, (i) {
                              final entry = entries[i];
                              final isNext = entry.label == activeNextLabel;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: i < entries.length - 1 ? 10 : 0,
                                  ),
                                  child: _PrayerHeroTile(
                                    label: entry.label.toUpperCase(),
                                    time: DailyPrayerTimes.formatHm(entry.time),
                                    isNext: isNext,
                                    monoFamily: ed.monoFamily,
                                  ),
                                ),
                              );
                            }),
                          );
                        }

                        const gap = 8.0;
                        final colWidth = (constraints.maxWidth - gap) / 2;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: entries.map((entry) {
                            final isNext = entry.label == activeNextLabel;
                            return SizedBox(
                              width: colWidth,
                              child: _PrayerHeroTile(
                                label: entry.label.toUpperCase(),
                                time: DailyPrayerTimes.formatHm(entry.time),
                                isNext: isNext,
                                monoFamily: ed.monoFamily,
                                horizontal: true,
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 36),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                Text(
                  '$ramadanYear Ramazan İmsakiyesi',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: ed.ink,
                    letterSpacing: -0.4,
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedPillBar<int>(
                    dense: true,
                    selected: ramadanYear,
                    onSelected: (yr) =>
                        setState(() => _selectedRamadanYear = yr),
                    items: availableYears
                        .map((y) => (value: y, label: '$y'))
                        .toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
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
                                bottom: BorderSide(color: ed.line),
                              ),
                            ),
                            child: Row(
                              children: [
                                _headerCell('Gün', 1, ed),
                                _headerCell('Tarih', 3, ed),
                                _headerCell('İmsak (Sahur)', 2, ed),
                                _headerCell('Güneş', 2, ed),
                                _headerCell('Öğle', 2, ed),
                                _headerCell('İkindi', 2, ed),
                                _headerCell('Akşam (İftar)', 2, ed),
                                _headerCell('Yatsı', 2, ed),
                              ],
                            ),
                          ),
                          ...List.generate(ramadanDays.length, (i) {
                            final item = ramadanDays[i];
                            final isToday = item.date == today;

                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 13,
                              ),
                              decoration: BoxDecoration(
                                color: isToday
                                    ? ed.cypress.withValues(alpha: 0.12)
                                    : Colors.transparent,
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
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: ed.inkMuted,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      '${item.date.day} ${TurkishDateFormatter.monthName(item.date.month)}, '
                                      '${TurkishDateFormatter.weekdayName(item.date)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15,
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
                                        fontSize: 15,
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
                                        fontSize: 15,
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
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: ed.inkMuted,
        ),
      ),
    );
  }

  Widget _monoCell(DateTime dt, EditorialStyle ed) {
    return Text(
      DailyPrayerTimes.formatHm(dt),
      style: TextStyle(
        fontFamily: ed.monoFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: ed.inkSecondary,
      ),
    );
  }

  Future<void> _pickDate(DateTime current, List<int> availableYears) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(availableYears.first, 1, 1),
      lastDate: DateTime(availableYears.last, 12, 31),
    );
    if (picked != null) {
      setState(() => _overrideDate = TurkishDateFormatter.dateOnly(picked));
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
            final filtered = TurkishCity.search(filter);

            return Dialog(
              backgroundColor: ed.surface,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: ed.lineStrong),
              ),
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: 440, maxHeight: 560),
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'İl Seçin',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: ed.ink,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: ed.track,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '81 İl',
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
                      const SizedBox(height: 12),
                      TextField(
                        autofocus: true,
                        onChanged: (v) => setModalState(() => filter = v),
                        decoration: const InputDecoration(
                          hintText:
                              'İl adı veya plaka ara (örn. 34, Trabzon)...',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: filtered.isEmpty
                            ? Center(
                                child: Text(
                                  'Eşleşen bir il veya plaka bulunamadı.',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: ed.inkSecondary,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                itemCount: filtered.length,
                                separatorBuilder: (context, index) =>
                                    Divider(height: 1, color: ed.line),
                                itemBuilder: (context, index) {
                                  final item = filtered[index];
                                  final isCurrent = item.id == current.id;
                                  return ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    leading: Container(
                                      width: 34,
                                      height: 28,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: isCurrent
                                            ? ed.cypress.withValues(alpha: 0.16)
                                            : ed.track,
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                      child: Text(
                                        item.plateLabel,
                                        style: TextStyle(
                                          fontFamily: ed.monoFamily,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: isCurrent
                                              ? ed.cypress
                                              : ed.inkMuted,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      item.name,
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: isCurrent
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: ed.ink,
                                      ),
                                    ),
                                    trailing: isCurrent
                                        ? Icon(
                                            Icons.check_rounded,
                                            size: 20,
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

class _HeroActionPill extends StatelessWidget {
  final IconData? icon;
  final String label;
  final VoidCallback onTap;

  const _HeroActionPill({
    this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: const Color(0xFFA7F3D0)),
                const SizedBox(width: 7),
              ],
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrayerHeroTile extends StatelessWidget {
  final String label;
  final String time;
  final bool isNext;
  final String? monoFamily;
  final bool horizontal;

  const _PrayerHeroTile({
    required this.label,
    required this.time,
    required this.isNext,
    required this.monoFamily,
    this.horizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: horizontal ? 14 : 18,
        horizontal: 14,
      ),
      decoration: BoxDecoration(
        color: isNext
            ? const Color(0xFF10B981).withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: 0.055),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isNext
              ? const Color(0xFF34D399)
              : Colors.white.withValues(alpha: 0.11),
          width: isNext ? 1.5 : 1,
        ),
      ),
      child: horizontal
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isNext
                          ? const Color(0xFFA7F3D0)
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    fontFamily: monoFamily,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: isNext
                        ? const Color(0xFFA7F3D0)
                        : const Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  time,
                  style: TextStyle(
                    fontFamily: monoFamily,
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
    );
  }
}
