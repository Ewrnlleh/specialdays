import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/greeting_messages.dart';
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
          constraints: const BoxConstraints(maxWidth: 780),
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

/// Reusable high-readability editorial detail view used both in the
/// right-hand desktop inspector and full-page detail screen.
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

    final isFavorite = ref.watch(
      favoritesProvider.select((s) => s.contains(day.id)),
    );
    final now = ref.watch(currentDateTimeProvider);
    final countdown = CountdownSnapshot.calculate(targetDay: day, now: now);
    final bridgeTip = TurkishDateFormatter.bridgeHolidayTip(
      day.date,
      isFullHoliday: day.holidayDuration == HolidayDuration.fullDay,
    );
    final spiritualPractice = GreetingHelper.spiritualOrCivicPractice(day);
    final readyMessages = GreetingHelper.messagesFor(day);

    return EditorialBox(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
              IconButton(
                tooltip: isFavorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  ref.read(favoritesProvider.notifier).toggleFavorite(day.id);
                },
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite ? ed.vermilion : ed.inkMuted,
                  size: 20,
                ),
              ),
              if (day.isCustom) ...[
                IconButton(
                  tooltip: 'Düzenle',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => AddPersonalDaySheet.show(
                    context,
                    existingDay: day,
                  ),
                  icon: Icon(Icons.edit_outlined, size: 19, color: ed.inkMuted),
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
              fontFamily: ed.serifFamily,
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: ed.ink,
              height: 1.18,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            TurkishDateFormatter.fullDateWithWeekday(day.date),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: ed.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Hicrî Takvim: ${day.effectiveHijriLabel}',
            style: TextStyle(
              fontFamily: ed.monoFamily,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: ed.inkMuted,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: ed.surfaceMuted,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ed.line),
            ),
            child: Row(
              children: [
                Icon(Icons.schedule_rounded, size: 17, color: palette.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _formatCountdownLine(countdown),
                    style: TextStyle(
                      fontFamily: ed.monoFamily,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: ed.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              EditorialPill(
                label: 'Google Takvim\'e Ekle',
                icon: Icons.open_in_new_rounded,
                selected: true,
                onTap: () async {
                  final ok = await WebActions.openInGoogleCalendar(day);
                  if (!ok && context.mounted) {
                    await WebActions.downloadIcs(day);
                  }
                },
              ),
              EditorialPill(
                label: '.ics İndir',
                icon: Icons.download_rounded,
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
              EditorialPill(
                label: 'Tebrik Kartı Oluştur',
                icon: Icons.image_outlined,
                selected: false,
                onTap: () => GreetingCardSheet.show(context, day: day),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(height: 1, color: ed.line),
          const SizedBox(height: 18),
          Text(
            day.description,
            style: TextStyle(
              fontSize: 15.5,
              height: 1.65,
              color: ed.inkSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (bridgeTip != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.container.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(color: palette.primary, width: 3),
                ),
              ),
              child: Text(
                bridgeTip,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  fontWeight: FontWeight.w700,
                  color: ed.ink,
                ),
              ),
            ),
          ],
          if (spiritualPractice != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ed.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                spiritualPractice,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.55,
                  color: ed.inkSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          if (day.traditions.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'ÖNEMLİ NOTLAR',
              style: TextStyle(
                fontFamily: ed.monoFamily,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: ed.inkMuted,
              ),
            ),
            const SizedBox(height: 10),
            ...day.traditions.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Container(
                        width: 5,
                        height: 5,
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
                          fontSize: 14,
                          height: 1.5,
                          color: ed.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            'KUTLAMA MESAJI',
            style: TextStyle(
              fontFamily: ed.monoFamily,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: ed.inkMuted,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            decoration: BoxDecoration(
              color: ed.surfaceMuted,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ed.line),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    readyMessages.first,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: ed.inkSecondary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Mesajı Kopyala',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _copyText(
                    context,
                    readyMessages.first,
                    'Tebrik mesajı kopyalandı.',
                  ),
                  icon: Icon(Icons.copy_rounded, size: 17, color: ed.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatCountdownLine(CountdownSnapshot snapshot) {
    if (snapshot.isToday) return 'BUGÜN İDRAK EDİLİYOR / KUTLANIYOR';
    if (snapshot.isPast) {
      return TurkishDateFormatter.relativeDayLabel(day.date).toUpperCase();
    }
    return '${snapshot.days} GÜN ${snapshot.hours.toString().padLeft(2, '0')} SA '
        '${snapshot.minutes.toString().padLeft(2, '0')} DK '
        '${snapshot.seconds.toString().padLeft(2, '0')} SN KALDI';
  }

  Future<void> _copyText(
    BuildContext context,
    String text,
    String message,
  ) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
