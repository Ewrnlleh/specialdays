import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/web_download.dart';
import '../models/countdown_snapshot.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../widgets/add_personal_day_sheet.dart';
import '../widgets/greeting_card_sheet.dart';
import '../widgets/modern_ui.dart';

class DayDetailScreen extends ConsumerWidget {
  final SpecialDay day;

  const DayDetailScreen({
    super.key,
    required this.day,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);

    return Scaffold(
      backgroundColor: ed.paper,
      appBar: AppBar(
        backgroundColor: ed.paper,
        title: const Text('Gün Detayı'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 48),
            child: DayEditorialInspectorCard(
              day: day,
              onDeleted: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
    );
  }
}

class DayEditorialInspectorCard extends ConsumerWidget {
  final SpecialDay day;
  final VoidCallback? onDeleted;

  const DayEditorialInspectorCard({
    super.key,
    required this.day,
    this.onDeleted,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);
    final palette = AppTheme.paletteFor(day.category, theme.brightness);

    final now = ref.watch(currentDateTimeProvider);
    final countdown = CountdownSnapshot.calculate(targetDay: day, now: now);
    final bridgeTip = TurkishDateFormatter.bridgeHolidayTip(
      day.date,
      isFullHoliday: day.holidayDuration == HolidayDuration.fullDay,
    );

    return EditorialBox(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    EditorialBadge(
                      text: day.category.label,
                      background: palette.container,
                      foreground: palette.onContainer,
                    ),
                    if (day.holidayDuration.isOfficial)
                      EditorialBadge(
                        text: day.holidayDuration.label,
                        background: AppTheme.paletteFor(
                          DayCategory.publicHoliday,
                          theme.brightness,
                        ).container,
                        foreground: AppTheme.paletteFor(
                          DayCategory.publicHoliday,
                          theme.brightness,
                        ).onContainer,
                      ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: ed.track,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _shortRelativeBadge(countdown),
                  style: TextStyle(
                    fontFamily: ed.monoFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: ed.inkSecondary,
                  ),
                ),
              ),
              if (day.isCustom) ...[
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Düzenle',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => AddPersonalDaySheet.show(
                    context,
                    existingDay: day,
                  ),
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 19,
                    color: ed.inkSecondary,
                  ),
                ),
                IconButton(
                  tooltip: 'Sil',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _confirmDelete(context, ref),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 19,
                    color: ed.vermilion,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Text(
            day.title,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: ed.ink,
              height: 1.22,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            TurkishDateFormatter.fullDateWithWeekday(day.date),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: ed.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Hicrî ${day.effectiveHijriLabel}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ed.inkMuted,
            ),
          ),
          const SizedBox(height: 18),
          Divider(height: 1, color: ed.line),
          const SizedBox(height: 18),
          Text(
            day.description,
            style: TextStyle(
              fontSize: 15.5,
              height: 1.62,
              color: ed.inkSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (bridgeTip != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.container.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(10),
                border: Border(
                  left: BorderSide(color: palette.primary, width: 3.5),
                ),
              ),
              child: Text(
                bridgeTip,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.5,
                  fontWeight: FontWeight.w700,
                  color: ed.ink,
                ),
              ),
            ),
          ],
          if (day.traditions.isNotEmpty) ...[
            const SizedBox(height: 18),
            ...day.traditions.take(3).map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: palette.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item,
                            style: TextStyle(
                              fontSize: 14.5,
                              height: 1.55,
                              color: ed.inkSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () async {
                final ok = await WebActions.openInGoogleCalendar(day);
                if (!ok && context.mounted) {
                  await WebActions.downloadIcs(day);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: ed.ink,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.event_available_rounded,
                      size: 18,
                      color: ed.paper,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Google Takvim\'e Ekle',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: ed.paper,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: EditorialPill(
                  label: '.ics İndir',
                  icon: Icons.download_rounded,
                  compact: true,
                  selected: false,
                  onTap: () async {
                    final ok = await WebActions.downloadIcs(day);
                    if (ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Takvim (.ics) dosyası indirildi.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: EditorialPill(
                  label: 'Tebrik Kartı Oluştur',
                  icon: Icons.auto_awesome_outlined,
                  compact: true,
                  selected: false,
                  onTap: () => GreetingCardSheet.show(context, day: day),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _shortRelativeBadge(CountdownSnapshot snapshot) {
    if (snapshot.isToday) return 'Bugün';
    if (snapshot.isPast) {
      return TurkishDateFormatter.relativeDayLabel(day.date);
    }
    return '${snapshot.days} gün ${snapshot.hours.toString().padLeft(2, '0')}s kaldı';
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kişisel Günü Sil'),
        content:
            Text('"${day.title}" kaydını silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(customDaysProvider.notifier).removeCustomDay(day.id);
      onDeleted?.call();
    }
  }
}
