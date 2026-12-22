import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../models/country_catalog.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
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
    final plannedReminders = ref.watch(plannedRemindersProvider);
    final lastSync = ref.watch(lastRemoteSyncProvider);
    final activeCountry = SupportedCountry.byCode(settings.selectedCountryCode);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bildirimler ve Ayarlar'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              const _SectionTitle(
                icon: Icons.notifications_active_rounded,
                title: 'Bildirim Tercihleri',
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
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
                      const Divider(height: 24),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        enabled: settings.notificationsEnabled,
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.schedule_rounded,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        title: const Text(
                          'Bildirim Saati',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Hatırlatmaların gönderileceği saat',
                        ),
                        trailing: FilledButton.tonal(
                          onPressed: settings.notificationsEnabled
                              ? () => _pickTime(
                                    context,
                                    settings.notificationHour,
                                    settings.notificationMinute,
                                  )
                              : null,
                          child: Text(
                            TurkishDateFormatter.formatTime(
                              settings.notificationHour,
                              settings.notificationMinute,
                            ),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Ne Zaman Hatırlatılsın?',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _leadOptions.map((opt) {
                          final selected =
                              settings.reminderLeadDays.contains(opt.days);
                          return FilterChip(
                            label: Text(opt.label),
                            selected: selected,
                            onSelected: settings.notificationsEnabled
                                ? (_) {
                                    ref
                                        .read(appSettingsProvider.notifier)
                                        .toggleLeadDay(opt.days);
                                  }
                                : null,
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Otomatik Bildirim Gönderilecek Türler',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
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
                          return FilterChip(
                            avatar: Icon(
                              palette.icon,
                              size: 16,
                              color: palette.primary,
                            ),
                            label: Text(category.label),
                            selected: isSelected,
                            onSelected: settings.notificationsEnabled
                                ? (_) {
                                    ref
                                        .read(appSettingsProvider.notifier)
                                        .toggleNotifiedCategory(category);
                                  }
                                : null,
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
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
              ),
              const SizedBox(height: 22),
              _SectionTitle(
                icon: Icons.upcoming_rounded,
                title:
                    'Planlanan Bildirimler (${plannedReminders.length} kayıt)',
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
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
                                      leading: Icon(
                                        Icons.alarm_on_rounded,
                                        color: scheme.primary,
                                        size: 20,
                                      ),
                                      title: Text(
                                        item.day.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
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
              ),
              const SizedBox(height: 22),
              const _SectionTitle(
                icon: Icons.public_rounded,
                title: 'Ülke ve Bölge Takvimi',
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Seçili Ülke: ${activeCountry.name} (${activeCountry.subtitle})',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Farklı bir ülke seçtiğinizde o ülkenin ulusal ve resmî tatilleri ile Diyanet dinî günler takvimi bir arada gösterilir.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: SupportedCountry.all.map((country) {
                          final isSelected =
                              country.code == settings.selectedCountryCode;
                          return ChoiceChip(
                            label: Text('${country.badge} • ${country.name}'),
                            selected: isSelected,
                            onSelected: (_) {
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
              ),
              const SizedBox(height: 22),
              const _SectionTitle(
                icon: Icons.tune_rounded,
                title: 'Kişiselleştirme ve Kategoriler',
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tema Görünümü',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto_rounded),
                              label: Text('Sistem'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_rounded),
                              label: Text('Açık'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_rounded),
                              label: Text('Koyu'),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (selection) {
                            ref
                                .read(appSettingsProvider.notifier)
                                .setThemeMode(selection.first);
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Renk Paleti',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ThemeAccent.values.map((accent) {
                          final isSelected = settings.themeAccent == accent;
                          return ChoiceChip(
                            avatar: CircleAvatar(
                              backgroundColor: accent.seedColor,
                              radius: 8,
                            ),
                            label: Text(accent.label),
                            selected: isSelected,
                            onSelected: (_) {
                              ref
                                  .read(appSettingsProvider.notifier)
                                  .setThemeAccent(accent);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Takvim ve Listede Gösterilecek Kategoriler',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: DayCategory.values.map((category) {
                          final visible =
                              settings.visibleCategories.contains(category);
                          return FilterChip(
                            label: Text(category.label),
                            selected: visible,
                            onSelected: (_) {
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
              ),
              const SizedBox(height: 22),
              const _SectionTitle(
                icon: Icons.cloud_sync_rounded,
                title: 'Veri Kaynağı ve Uzaktan Güncelleme',
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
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
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        lastSync == null
                            ? 'Son çevrimiçi kontrol: Henüz yapılmadı (Çevrimdışı veri aktif)'
                            : 'Son çevrimiçi kontrol: ${TurkishDateFormatter.syncTimestamp(lastSync)}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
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
              ),
            ],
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

  const _SectionTitle({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
