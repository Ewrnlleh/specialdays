import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../widgets/add_personal_day_sheet.dart';
import '../widgets/quick_search_dialog.dart';
import 'calendar_screen.dart';
import 'countdown_screen.dart';
import 'day_detail_screen.dart';
import 'imsakiye_screen.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  int _activeTab = 0;

  static const List<String> _tabTitles = [
    'Takvim',
    'Yaklaşanlar & Tatiller',
    'İmsakiye',
  ];

  static const List<Widget> _pages = [
    CalendarScreen(),
    CountdownScreen(),
    ImsakiyeScreen(),
  ];

  void _openQuickSearch() {
    QuickSearchDialog.show(
      context,
      onSelectDay: (SpecialDay day) {
        ref.read(focusedMonthProvider.notifier).state =
            DateTime(day.date.year, day.date.month);
        ref.read(selectedCalendarDateProvider.notifier).state =
            day.normalizedDate;
        if (MediaQuery.sizeOf(context).width >= 1024) {
          setState(() => _activeTab = 0);
        } else {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DayDetailScreen(day: day),
            ),
          );
        }
      },
    );
  }

  void _jumpToToday() {
    final today = ref.read(todayDateProvider);
    ref.read(focusedMonthProvider.notifier).state =
        DateTime(today.year, today.month);
    ref.read(selectedCalendarDateProvider.notifier).state = today;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _openQuickSearch,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            _openQuickSearch,
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 900;
            final isWideDesktop = constraints.maxWidth >= 1220;

            return Scaffold(
              backgroundColor: ed.paper,
              body: Column(
                children: [
                  _EditorialMasthead(
                    ed: ed,
                    isDark: isDark,
                    isDesktop: isDesktop,
                    isWideDesktop: isWideDesktop,
                    activeTab: _activeTab,
                    tabTitles: _tabTitles,
                    onSelectTab: (idx) => setState(() => _activeTab = idx),
                    onOpenSearch: _openQuickSearch,
                    onJumpToday: _jumpToToday,
                    onAddCustomDay: () => AddPersonalDaySheet.show(
                      context,
                      initialDate: ref.read(selectedCalendarDateProvider),
                    ),
                    onToggleTheme: () {
                      ref.read(appSettingsProvider.notifier).setThemeMode(
                            isDark ? ThemeMode.light : ThemeMode.dark,
                          );
                    },
                  ),
                  Expanded(
                    child: IndexedStack(
                      index: _activeTab,
                      children: _pages,
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: isDesktop
                  ? null
                  : Container(
                      decoration: BoxDecoration(
                        color: ed.surface,
                        border: Border(top: BorderSide(color: ed.lineStrong)),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: List.generate(_tabTitles.length, (i) {
                              final selected = _activeTab == i;
                              return Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () => setState(() => _activeTab = i),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 11,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? ed.ink
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      _tabTitles[i],
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: selected ? ed.paper : ed.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _EditorialMasthead extends StatelessWidget {
  final EditorialStyle ed;
  final bool isDark;
  final bool isDesktop;
  final bool isWideDesktop;
  final int activeTab;
  final List<String> tabTitles;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onOpenSearch;
  final VoidCallback onJumpToday;
  final VoidCallback onAddCustomDay;
  final VoidCallback onToggleTheme;

  const _EditorialMasthead({
    required this.ed,
    required this.isDark,
    required this.isDesktop,
    required this.isWideDesktop,
    required this.activeTab,
    required this.tabTitles,
    required this.onSelectTab,
    required this.onOpenSearch,
    required this.onJumpToday,
    required this.onAddCustomDay,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ed.surface,
        border: Border(bottom: BorderSide(color: ed.lineStrong)),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1420),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 24 : 14,
                vertical: 14,
              ),
              child: Row(
                children: [
                  Flexible(
                    flex: isDesktop ? 0 : 1,
                    child: GestureDetector(
                      onTap: () {
                        onSelectTab(0);
                        onJumpToday();
                      },
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: ed.vermilion,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                'ÖZEL GÜNLER',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: isDesktop ? 16.5 : 15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                  color: ed.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (isDesktop) ...[
                    const SizedBox(width: 22),
                    Container(width: 1, height: 24, color: ed.lineStrong),
                    const SizedBox(width: 18),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(tabTitles.length, (i) {
                            final selected = i == activeTab;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => onSelectTab(i),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 140),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        selected ? ed.ink : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    tabTitles[i],
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: selected ? ed.paper : ed.ink,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ] else
                    const Spacer(),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Ara (Ctrl+K)',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: onOpenSearch,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: ed.surfaceMuted,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: ed.lineStrong),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_rounded,
                              size: 19,
                              color: ed.ink,
                            ),
                            if (isWideDesktop) ...[
                              const SizedBox(width: 8),
                              Text(
                                'Ara',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: ed.ink,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: ed.surface,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: ed.line),
                                ),
                                child: Text(
                                  'Ctrl+K',
                                  style: TextStyle(
                                    fontFamily: ed.monoFamily,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: ed.inkSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: onAddCustomDay,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: ed.ink,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_rounded, size: 18, color: ed.paper),
                          if (isDesktop) ...[
                            const SizedBox(width: 6),
                            Text(
                              'Özel Gün Ekle',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: ed.paper,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: isDark ? 'Açık Görünüm' : 'Koyu Görünüm',
                    onPressed: onToggleTheme,
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 22,
                      color: ed.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
