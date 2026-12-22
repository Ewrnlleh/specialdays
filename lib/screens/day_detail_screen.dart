import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/greeting_messages.dart';
import '../core/utils/ics_exporter.dart';
import '../models/countdown_snapshot.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../widgets/add_personal_day_sheet.dart';
import '../widgets/greeting_card_sheet.dart';
import 'imsakiye_screen.dart';

class DayDetailScreen extends ConsumerWidget {
  final SpecialDay day;

  const DayDetailScreen({
    super.key,
    required this.day,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppTheme.paletteFor(day.category, theme.brightness);
    final heroPalette = AppTheme.paletteFor(day.category, Brightness.light);

    final isFavorite = ref.watch(
      favoritesProvider.select((s) => s.contains(day.id)),
    );
    final isPinnedReminder = ref.watch(
      appSettingsProvider.select((s) => s.pinnedReminderIds.contains(day.id)),
    );
    final now = ref.watch(currentDateTimeProvider);
    final countdown = CountdownSnapshot.calculate(targetDay: day, now: now);
    final bridgeTip = TurkishDateFormatter.bridgeHolidayTip(
      day.date,
      isFullHoliday: day.holidayDuration == HolidayDuration.fullDay,
    );
    final spiritualPractice = GreetingHelper.spiritualOrCivicPractice(day);
    final readyMessages = GreetingHelper.messagesFor(day);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gün Detayı'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
            onPressed: () {
              ref.read(favoritesProvider.notifier).toggleFavorite(day.id);
            },
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavorite ? Colors.redAccent : null,
            ),
          ),
          IconButton(
            tooltip: 'Paylaş',
            onPressed: () => _shareDay(context),
            icon: const Icon(Icons.share_rounded),
          ),
          if (day.isCustom) ...[
            IconButton(
              tooltip: 'Düzenle',
              onPressed: () => AddPersonalDaySheet.show(
                context,
                existingDay: day,
              ),
              icon: const Icon(Icons.edit_rounded),
            ),
            IconButton(
              tooltip: 'Kişisel günü sil',
              onPressed: () => _confirmDelete(context, ref),
              icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
            ),
          ],
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      heroPalette.primary,
                      Color.lerp(
                        heroPalette.primary,
                        const Color(0xFF0F172A),
                        0.45,
                      )!,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _HeroBadge(
                          icon: heroPalette.icon,
                          text: day.category.label,
                        ),
                        if (day.holidayDuration.isOfficial)
                          _HeroBadge(
                            icon: Icons.verified_rounded,
                            text: day.holidayDuration.label,
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      day.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 16,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            TurkishDateFormatter.fullDateWithWeekday(day.date),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.nights_stay_rounded,
                          size: 16,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Hicrî Takvim: ${day.effectiveHijriLabel}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _formatCountdownLine(countdown),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: () {
                      ref
                          .read(appSettingsProvider.notifier)
                          .togglePinnedReminder(day.id);
                    },
                    icon: Icon(
                      isPinnedReminder
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_none_rounded,
                    ),
                    label: Text(
                      isPinnedReminder
                          ? 'Hatırlatıcı Aktif'
                          : 'Hatırlatıcı Kur',
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => GreetingCardSheet.show(context, day: day),
                    icon: const Icon(Icons.style_rounded),
                    label: const Text('Tebrik Kartı Oluştur'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _exportIcs(context),
                    icon: const Icon(Icons.event_available_rounded, size: 18),
                    label: const Text('Takvime Aktar (.ics)'),
                  ),
                ],
              ),
              if (day.category == DayCategory.religious) ...[
                const SizedBox(height: 14),
                Card(
                  color: palette.container.withValues(alpha: 0.5),
                  child: ListTile(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ImsakiyeScreen(),
                        ),
                      );
                    },
                    leading: Icon(Icons.mosque_rounded, color: palette.primary),
                    title: Text(
                      'Namaz Vakitleri & Ramazan İmsakiyesi',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: palette.onContainer,
                      ),
                    ),
                    subtitle: Text(
                      'Şehrinize göre imsak, iftar ve günlük namaz saatlerini görüntüleyin.',
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.onContainer.withValues(alpha: 0.85),
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: palette.primary,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Günün Anlamı ve Açıklama',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        day.description,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.5,
                          color: scheme.onSurface,
                        ),
                      ),
                      if (spiritualPractice != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest
                                .withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.menu_book_rounded,
                                size: 18,
                                color: palette.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  spiritualPractice,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    height: 1.45,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (bridgeTip != null) ...[
                const SizedBox(height: 14),
                Card(
                  color: palette.container.withValues(alpha: 0.55),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.luggage_rounded, color: palette.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            bridgeTip,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: palette.onContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (day.traditions.isNotEmpty) ...[
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Önemli Bilgiler ve Gelenekler',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...day.traditions.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 16,
                                    color: palette.primary,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hazır Kutlama ve Tebrik Mesajları',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...readyMessages.map(
                        (msg) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  msg,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    height: 1.4,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Mesajı kopyala',
                                onPressed: () => _copyText(
                                  context,
                                  msg,
                                  'Tebrik mesajı panoya kopyalandı.',
                                ),
                                icon: const Icon(Icons.copy_rounded, size: 18),
                              ),
                              IconButton(
                                tooltip: 'Mesajı paylaş',
                                onPressed: () {
                                  SharePlus.instance.share(
                                    ShareParams(
                                      text: msg,
                                      subject: day.title,
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.send_rounded, size: 18),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCountdownLine(CountdownSnapshot snapshot) {
    if (snapshot.isToday) return 'Bugün idrak ediliyor / kutlanıyor!';
    if (snapshot.isPast) {
      return TurkishDateFormatter.relativeDayLabel(day.date);
    }
    return '${snapshot.days} gün ${snapshot.hours} saat '
        '${snapshot.minutes} dakika ${snapshot.seconds} saniye kaldı';
  }

  String _buildShareText() {
    final dateStr = TurkishDateFormatter.fullDateWithWeekday(day.date);
    final holidayInfo = day.holidayDuration.isOfficial
        ? '\nDurum: ${day.holidayDuration.label}'
        : '';
    return '${day.title}\n'
        'Tarih: $dateStr (Hicrî: ${day.effectiveHijriLabel})$holidayInfo\n\n'
        '${day.description}';
  }

  Future<void> _shareDay(BuildContext context) async {
    final text = _buildShareText();
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          subject: day.title,
        ),
      );
    } catch (_) {
      if (context.mounted) {
        await _copyText(
          context,
          text,
          'Gün bilgisi panoya kopyalandı.',
        );
      }
    }
  }

  Future<void> _exportIcs(BuildContext context) async {
    final bytes = IcsExporter.buildIcsBytes(day);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'text/calendar',
            ),
          ],
          fileNameOverrides: ['${day.id}.ics'],
          subject: '${day.title} Takvim Kaydı',
        ),
      );
    } catch (_) {
      if (context.mounted) {
        await _copyText(
          context,
          IcsExporter.buildIcsContent(day),
          'Takvim (.ics) içeriği panoya kopyalandı.',
        );
      }
    }
  }

  Future<void> _copyText(
    BuildContext context,
    String text,
    String snackMessage,
  ) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(snackMessage),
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
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }
}

class _HeroBadge extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HeroBadge({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
