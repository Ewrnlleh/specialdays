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
                        border: Border(top: BorderSide(color: ed.line)),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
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
                                      vertical: 10,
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
                                        fontSize: 12.5,
                                        fontWeight: selected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: selected
                                            ? ed.paper
                                            : ed.inkSecondary,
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
        color: ed.paper,
        border: Border(bottom: BorderSide(color: ed.line)),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Row(
                children: [
                  GestureDetector(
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
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: ed.vermilion,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'ÖZEL GÜNLER',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.9,
                              color: ed.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isDesktop) ...[
                    const SizedBox(width: 20),
                    Container(width: 1, height: 22, color: ed.line),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(tabTitles.length, (i) {
                            final selected = i == activeTab;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => onSelectTab(i),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 140),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        selected ? ed.ink : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    tabTitles[i],
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color:
                                          selected ? ed.paper : ed.inkSecondary,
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
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: ed.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: ed.line),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_rounded,
                              size: 17,
                              color: ed.inkSecondary,
                            ),
                            if (isWideDesktop) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: ed.surfaceMuted,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'Ctrl K',
                                  style: TextStyle(
                                    fontFamily: ed.monoFamily,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: ed.inkMuted,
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
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: ed.ink,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_rounded, size: 17, color: ed.paper),
                          if (isDesktop) ...[
                            const SizedBox(width: 6),
                            Text(
                              'Özel Gün Ekle',
                              style: TextStyle(
                                fontSize: 13,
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
                      size: 20,
                      color: ed.inkSecondary,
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
