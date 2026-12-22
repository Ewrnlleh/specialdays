import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../models/country_catalog.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../widgets/modern_ui.dart';
import 'day_detail_screen.dart';

class NotificationsSettingsScreen extends ConsumerStatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  ConsumerState<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends ConsumerState<NotificationsSettingsScreen> {
  bool _isSyncing = false;

  static const List<({int days, String label})> _leadOptions = [
    (days: 0, label: 'Gününde'),
    (days: 1, label: '1 Gün Önce'),
    (days: 3, label: '3 Gün Önce'),
    (days: 7, label: '1 Hafta Önce'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = ref.watch(appSettingsProvider);
    final accent = settings.themeAccent;
    final plannedReminders = ref.watch(plannedRemindersProvider);
    final lastSync = ref.watch(lastRemoteSyncProvider);
    final activeCountry = SupportedCountry.byCode(settings.selectedCountryCode);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bildirimler ve Ayarlar'),
      ),
      body: AmbientBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
              children: [
                _SectionTitle(
                  icon: Icons.notifications_active_rounded,
                  title: 'Bildirim Tercihleri',
                  color: accent.vibrant,
                ),
                const SizedBox(height: 10),
                BentoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Hatırlatıcı Bildirimleri',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: const Text(
                          'Seçili özel günler öncesinde ve gününde yerel bildirim gönderir.',
                        ),
                        value: settings.notificationsEnabled,
                        onChanged: (enabled) {
                          ref
                              .read(appSettingsProvider.notifier)
                              .toggleNotifications(enabled);
                        },
                      ),
                      const Divider(height: 26),
                      Row(
                        children: [
                          SquircleIconBadge(
                            icon: Icons.schedule_rounded,
                            color: accent.vibrant,
                            size: 40,
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bildirim Saati',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  'Hatırlatmaların gönderileceği saat',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          ModernPill(
                            label: TurkishDateFormatter.formatTime(
                              settings.notificationHour,
                              settings.notificationMinute,
                            ),
                            icon: Icons.edit_rounded,
                            selected: settings.notificationsEnabled,
                            accentColor: accent.vibrant,
                            onTap: settings.notificationsEnabled
                                ? () => _pickTime(
                                      context,
                                      settings.notificationHour,
                                      settings.notificationMinute,
                                    )
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Ne Zaman Hatırlatılsın?',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _leadOptions.map((opt) {
                          final selected =
                              settings.reminderLeadDays.contains(opt.days);
                          return ModernPill(
                            label: opt.label,
                            selected: selected,
                            accentColor: accent.vibrant,
                            onTap: settings.notificationsEnabled
                                ? () {
                                    ref
                                        .read(appSettingsProvider.notifier)
                                        .toggleLeadDay(opt.days);
                                  }
                                : null,
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Otomatik Bildirim Gönderilecek Türler',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: DayCategory.values.map((category) {
                          final isSelected =
                              settings.notifiedCategories.contains(category);
                          final palette = AppTheme.paletteFor(
                            category,
                            theme.brightness,
                          );
                          return ModernPill(
                            label: category.label,
                            icon: palette.icon,
                            selected: isSelected,
                            accentColor: palette.primary,
                            onTap: settings.notificationsEnabled
                                ? () {
                                    ref
                                        .read(appSettingsProvider.notifier)
                                        .toggleNotifiedCategory(category);
                                  }
                                : null,
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _sendTestNotification,
                          icon: const Icon(Icons.notifications_rounded),
                          label: const Text('Test Bildirimi Gönder'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _SectionTitle(
                  icon: Icons.upcoming_rounded,
                  title:
                      'Planlanan Bildirimler (${plannedReminders.length} kayıt)',
                  color: accent.vibrant,
                ),
                const SizedBox(height: 10),
                BentoCard(
                  padding: const EdgeInsets.all(14),
                  child: !settings.notificationsEnabled
                      ? Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            'Bildirimler kapalı. Yaklaşan özel gün uyarılarını planlamak için yukarıdan bildirimleri açabilirsiniz.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : plannedReminders.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                'Seçili kriterlere uygun gelecek bildirim bulunmuyor.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          : Column(
                              children: plannedReminders
                                  .take(5)
                                  .map(
                                    (item) => ListTile(
                                      dense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                DayDetailScreen(day: item.day),
                                          ),
                                        );
                                      },
                                      leading: SquircleIconBadge(
                                        icon: Icons.alarm_on_rounded,
                                        color: accent.vibrant,
                                        size: 34,
                                      ),
                                      title: Text(
                                        item.day.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${TurkishDateFormatter.fullDate(item.fireAt)} • '
                                        '${TurkishDateFormatter.formatTime(item.fireAt.hour, item.fireAt.minute)} '
                                        '(${item.leadLabel})',
                                      ),
                                      trailing: const Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                ),
                const SizedBox(height: 24),
                _SectionTitle(
                  icon: Icons.public_rounded,
                  title: 'Ülke ve Bölge Takvimi',
                  color: accent.vibrant,
                ),
                const SizedBox(height: 10),
                BentoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${activeCountry.name} (${activeCountry.subtitle})',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Seçtiğiniz ülkenin resmî tatilleri ile Diyanet dinî günler takvimi bir arada gösterilir.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: SupportedCountry.all.map((country) {
                          final isSelected =
                              country.code == settings.selectedCountryCode;
                          return ModernPill(
                            label: '${country.badge} • ${country.name}',
                            selected: isSelected,
                            accentColor: accent.vibrant,
                            onTap: () {
                              ref
                                  .read(appSettingsProvider.notifier)
                                  .setSelectedCountry(country.code);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _SectionTitle(
                  icon: Icons.palette_rounded,
                  title: 'Kişiselleştirme ve Kategoriler',
                  color: accent.vibrant,
                ),
                const SizedBox(height: 10),
                BentoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tema Görünümü',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ModernSegmentedControl<ThemeMode>(
                        items: const [
                          (
                            value: ThemeMode.system,
                            label: 'Sistem',
                            icon: Icons.brightness_auto_rounded,
                          ),
                          (
                            value: ThemeMode.light,
                            label: 'Açık',
                            icon: Icons.light_mode_rounded,
                          ),
                          (
                            value: ThemeMode.dark,
                            label: 'Koyu',
                            icon: Icons.dark_mode_rounded,
                          ),
                        ],
                        selected: settings.themeMode,
                        onChanged: (mode) {
                          ref
                              .read(appSettingsProvider.notifier)
                              .setThemeMode(mode);
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Vurgu Renk Paleti',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: ThemeAccent.values.map((item) {
                          final isSelected = settings.themeAccent == item;
                          return GestureDetector(
                            onTap: () {
                              ref
                                  .read(appSettingsProvider.notifier)
                                  .setThemeAccent(item);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? item.vibrant.withValues(alpha: 0.14)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? item.vibrant
                                      : scheme.outlineVariant
                                          .withValues(alpha: 0.5),
                                  width: isSelected ? 1.8 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      gradient: item.gradient,
                                      shape: BoxShape.circle,
                                    ),
                                    child: isSelected
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 14,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    item.label,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isSelected
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Takvim ve Listede Gösterilecek Kategoriler',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: DayCategory.values.map((category) {
                          final visible =
                              settings.visibleCategories.contains(category);
                          final palette = AppTheme.paletteFor(
                            category,
                            theme.brightness,
                          );
                          return ModernPill(
                            label: category.label,
                            icon: palette.icon,
                            selected: visible,
                            accentColor: palette.primary,
                            onTap: () {
                              ref
                                  .read(appSettingsProvider.notifier)
                                  .toggleVisibleCategory(category);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _SectionTitle(
                  icon: Icons.cloud_sync_rounded,
                  title: 'Veri Kaynağı ve Uzaktan Güncelleme',
                  color: accent.vibrant,
                ),
                const SizedBox(height: 10),
                BentoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${activeCountry.name} Tatil Takvimi & Diyanet 2025–2028 Veri Seti',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Yerleşik çevrimdışı veri setine ek olarak seçili ülkenin (${activeCountry.code}) güncel resmî tatillerini API üzerinden senkronize edebilirsiniz.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        lastSync == null
                            ? 'Son çevrimiçi kontrol: Henüz yapılmadı (Çevrimdışı veri aktif)'
                            : 'Son çevrimiçi kontrol: ${TurkishDateFormatter.syncTimestamp(lastSync)}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: accent.vibrant,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: _isSyncing
                              ? null
                              : () => _syncRemoteData(activeCountry.code),
                          icon: _isSyncing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.sync_rounded),
                          label: Text(
                            _isSyncing
                                ? 'Güncelleniyor...'
                                : '${activeCountry.name} Resmî Tatillerini Güncelle',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickTime(
    BuildContext context,
    int currentHour,
    int currentMinute,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: currentHour, minute: currentMinute),
    );
    if (picked != null) {
      await ref.read(appSettingsProvider.notifier).setNotificationTime(picked);
    }
  }

  Future<void> _sendTestNotification() async {
    final delivered =
        await ref.read(notificationServiceProvider).showTestNotification();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          delivered
              ? 'Test bildirimi gönderildi.'
              : 'Bildirim servisi hazırlandı (cihaz bildirim izinlerini kontrol edin).',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _syncRemoteData(String countryCode) async {
    setState(() => _isSyncing = true);
    try {
      final syncedAt = await ref
          .read(specialDaysRepositoryProvider)
          .syncRemoteHolidays(countryCode: countryCode);
      ref.read(lastRemoteSyncProvider.notifier).state = syncedAt;
      ref.read(remoteSyncRevisionProvider.notifier).state++;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resmî tatil takvimi başarıyla senkronize edildi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Çevrimiçi sunucuya ulaşılamadı; güncel yerleşik çevrimdışı takvim kullanılıyor.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SquircleIconBadge(icon: icon, color: color, size: 32),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
        ),
      ],
    );
  }
}
