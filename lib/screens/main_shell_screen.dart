import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../widgets/add_personal_day_sheet.dart';
import '../widgets/brand_mark.dart';
import '../widgets/choice_tabs.dart';
import '../widgets/day_leaf.dart';
import '../widgets/pressable.dart';
import '../widgets/quick_search_dialog.dart';
import '../widgets/wall_page.dart';
import 'calendar_screen.dart';
import 'day_detail_screen.dart';
import 'holidays_screen.dart';
import 'prayer_times_screen.dart';

enum _Page {
  calendar('Takvim'),
  holidays('Tatiller'),
  prayerTimes('Namaz vakitleri');

  final String label;
  const _Page(this.label);

  static final List<({_Page value, String label})> options = [
    for (final page in values) (value: page, label: page.label),
  ];
}

/// The site's frame: name, pages and tools above, the open page below.
class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  _Page _page = _Page.calendar;

  /// Window width from which the pages are listed in the header instead of at
  /// the bottom.
  static const double _wideWidth = 900;

  void _show(_Page page) => setState(() => _page = page);

  void _search() => QuickSearchDialog.show(context, onSelectDay: _openFound);

  void _openFound(SpecialDay day) {
    ref.showDate(day.date);
    final width = MediaQuery.sizeOf(context).width;
    if (width >= CalendarScreen.sideBySideWidth) {
      _show(_Page.calendar);
    } else {
      openDay(context, day.normalizedDate);
    }
  }

  void _goToToday() {
    ref.showDate(ref.read(todayDateProvider));
    _show(_Page.calendar);
  }

  void _addDay() => AddPersonalDaySheet.show(
        context,
        initialDate: ref.read(selectedCalendarDateProvider),
      );

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final wide = MediaQuery.sizeOf(context).width >= _wideWidth;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _search,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): _search,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: c.wall,
          body: Column(
            children: [
              _Header(
                wide: wide,
                page: _page,
                onShow: _show,
                onHome: _goToToday,
                onSearch: _search,
                onAdd: _addDay,
              ),
              Expanded(child: _content()),
            ],
          ),
          bottomNavigationBar:
              wide ? null : _BottomTabs(page: _page, onShow: _show),
        ),
      ),
    );
  }

  Widget _content() {
    final days = ref.watch(visibleSpecialDaysProvider);
    if (!days.hasValue) {
      return days.hasError ? const _LoadFailed() : const SizedBox.expand();
    }
    return switch (_page) {
      _Page.calendar => const CalendarScreen(),
      _Page.holidays => const HolidaysScreen(),
      _Page.prayerTimes => const PrayerTimesScreen(),
    };
  }
}

class _Header extends ConsumerWidget {
  final bool wide;
  final _Page page;
  final ValueChanged<_Page> onShow;
  final VoidCallback onHome;
  final VoidCallback onSearch;
  final VoidCallback onAdd;

  const _Header({
    required this.wide,
    required this.page,
    required this.onShow,
    required this.onHome,
    required this.onSearch,
    required this.onAdd,
  });

  static bool get _isApple =>
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    final today = ref.watch(todayDateProvider);
    final events = ref.watch(
      daysByDateMapProvider.select((days) => days[today] ?? const []),
    );
    final margin = WallPage.margin(MediaQuery.sizeOf(context).width);
    final button = AppTheme.wallButton(c);

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: wide ? 1.3 : 1.1,
      child: ColoredBox(
        color: c.wallDeep,
        child: SafeArea(
          bottom: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints:
                  BoxConstraints(maxWidth: WallPage.maxWidth + 2 * margin),
              child: Padding(
                padding: EdgeInsets.fromLTRB(margin, 6, margin - 6, 6),
                child: Row(
                  children: [
                    Pressable(
                      onTap: onHome,
                      color: c.onWall,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BrandMark(
                              day: today.day,
                              duration: dayOffOn(events),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Özel Günler',
                              softWrap: false,
                              style: AppType.heading(28, color: c.onWall),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (wide) ...[
                      const SizedBox(width: 28),
                      ChoiceTabs<_Page>(
                        options: _Page.options,
                        selected: page,
                        onSelected: onShow,
                        onWall: true,
                      ),
                    ],
                    const Spacer(),
                    if (wide) ...[
                      TextButton.icon(
                        onPressed: onSearch,
                        style: button,
                        icon: const Icon(Icons.search_rounded),
                        label: Text.rich(
                          TextSpan(
                            text: 'Ara  ',
                            children: [
                              TextSpan(
                                text: _isApple ? 'Cmd+K' : 'Ctrl+K',
                                style: AppType.label(16, color: c.onWallSoft),
                              ),
                            ],
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: onAdd,
                        style: button,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Özel gün ekle'),
                      ),
                    ] else ...[
                      IconButton(
                        tooltip: 'Ara',
                        onPressed: onSearch,
                        style: button,
                        icon: const Icon(Icons.search_rounded),
                      ),
                      IconButton(
                        tooltip: 'Özel gün ekle',
                        onPressed: onAdd,
                        style: button,
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                    _ThemeButton(style: button),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeButton extends ConsumerWidget {
  final ButtonStyle style;

  const _ThemeButton({required this.style});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: isDark ? 'Açık görünüm' : 'Koyu görünüm',
      onPressed: () => ref
          .read(appSettingsProvider.notifier)
          .setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
      style: style,
      icon: Icon(
        isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      ),
    );
  }
}

class _BottomTabs extends StatelessWidget {
  final _Page page;
  final ValueChanged<_Page> onShow;

  const _BottomTabs({required this.page, required this.onShow});

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: ColoredBox(
        color: c.wallDeep,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                for (final option in _Page.values)
                  Expanded(
                    child: Pressable(
                      onTap: () => onShow(option),
                      selected: option == page,
                      color: c.onWall,
                      child: Container(
                        height: 52,
                        alignment: Alignment.center,
                        color: option == page ? c.paper : null,
                        child: Text(
                          option.label,
                          softWrap: false,
                          style: AppType.label(
                            20,
                            color: option == page ? c.ink : c.onWall,
                            strong: true,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadFailed extends ConsumerWidget {
  const _LoadFailed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = CalendarColors.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Takvim açılamadı',
              style: AppType.heading(34, color: c.onWall),
            ),
            const SizedBox(height: 8),
            Text(
              'Günlerin listesi okunamadı. İnternet bağlantını denetleyip '
              'yeniden dene.',
              textAlign: TextAlign.center,
              style: AppType.body(16, color: c.onWallSoft),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ref.invalidate(specialDaysCatalogProvider),
              child: const Text('Yeniden dene'),
            ),
          ],
        ),
      ),
    );
  }
}
