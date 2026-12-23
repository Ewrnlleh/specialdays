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
                  color: isFavorite ? ed.vermilion : ed.inkSecondary,
                  size: 22,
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
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: ed.inkSecondary,
                  ),
                ),
                IconButton(
                  tooltip: 'Sil',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _confirmDelete(context, ref),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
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
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: ed.ink,
              height: 1.22,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            TurkishDateFormatter.fullDateWithWeekday(day.date),
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: ed.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Hicrî Takvim: ${day.effectiveHijriLabel}',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: ed.inkMuted,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            decoration: BoxDecoration(
              color: ed.surfaceMuted,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ed.lineStrong),
            ),
            child: Row(
              children: [
                Icon(Icons.schedule_rounded, size: 19, color: palette.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _formatCountdownLine(countdown),
                    style: TextStyle(
                      fontFamily: ed.monoFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: ed.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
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
          const SizedBox(height: 20),
          Divider(height: 1, color: ed.line),
          const SizedBox(height: 18),
          Text(
            day.description,
            style: TextStyle(
              fontSize: 16.5,
              height: 1.65,
              color: ed.inkSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (bridgeTip != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: palette.container.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(color: palette.primary, width: 3.5),
                ),
              ),
              child: Text(
                bridgeTip,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  fontWeight: FontWeight.w700,
                  color: ed.ink,
                ),
              ),
            ),
          ],
          if (spiritualPractice != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: ed.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                spiritualPractice,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.55,
                  color: ed.inkSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          if (day.traditions.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Önemli Bilgiler',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: ed.ink,
              ),
            ),
            const SizedBox(height: 10),
            ...day.traditions.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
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
                          fontSize: 15.5,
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
          Text(
            'Hazır Kutlama Mesajı',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: ed.ink,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(15, 13, 10, 13),
            decoration: BoxDecoration(
              color: ed.surfaceMuted,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ed.lineStrong),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    readyMessages.first,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.55,
                      color: ed.inkSecondary,
                      fontWeight: FontWeight.w500,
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
                  icon: Icon(Icons.copy_rounded, size: 19, color: ed.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatCountdownLine(CountdownSnapshot snapshot) {
    if (snapshot.isToday) return 'Bugün idrak ediliyor / kutlanıyor';
    if (snapshot.isPast) {
      return TurkishDateFormatter.relativeDayLabel(day.date);
    }
    return '${snapshot.days} gün ${snapshot.hours.toString().padLeft(2, '0')} saat '
        '${snapshot.minutes.toString().padLeft(2, '0')} dk '
        '${snapshot.seconds.toString().padLeft(2, '0')} sn kaldı';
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
