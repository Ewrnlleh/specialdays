import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../widgets/add_personal_day_sheet.dart';
import '../widgets/modern_ui.dart';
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
    'Tatil & Sayaç',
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
    final today = ref.watch(todayDateProvider);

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
            final isWideDesktop = constraints.maxWidth >= 1160;

            return Scaffold(
              backgroundColor: ed.paper,
              body: Stack(
                children: [
                  Positioned(
                    top: -180,
                    left: -100,
                    right: -100,
                    height: 360,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(0, -0.6),
                            radius: 1.1,
                            colors: [
                              ed.vermilion.withValues(
                                alpha: isDark ? 0.08 : 0.045,
                              ),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      _EditorialMasthead(
                        ed: ed,
                        isDark: isDark,
                        isDesktop: isDesktop,
                        isWideDesktop: isWideDesktop,
                        todayDayNumber: today.day,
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
                            vertical: 10,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: ed.track,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: ed.line),
                            ),
                            child: Row(
                              children:
                                  List.generate(_tabTitles.length, (index) {
                                final selected = _activeTab == index;
                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _activeTab = index),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 150),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? (isDark
                                                ? const Color(0xFF1E293B)
                                                : ed.surface)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(9),
                                      ),
                                      child: Text(
                                        _tabTitles[index],
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          color: selected
                                              ? ed.ink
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
  final int todayDayNumber;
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
    required this.todayDayNumber,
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
        color: ed.surface.withValues(alpha: isDark ? 0.92 : 0.96),
        border: Border(bottom: BorderSide(color: ed.line)),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1440),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 28 : 14,
                vertical: 12,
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
                            _CalendarBrandEmblem(
                              dayNumber: todayDayNumber,
                              ed: ed,
                            ),
                            const SizedBox(width: 11),
                            Flexible(
                              child: Text(
                                'Özel Günler',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: isDesktop ? 18 : 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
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
                    const Spacer(),
                    SegmentedPillBar<int>(
                      selected: activeTab,
                      onSelected: onSelectTab,
                      items: List.generate(
                        tabTitles.length,
                        (i) => (value: i, label: tabTitles[i]),
                      ),
                    ),
                    const Spacer(),
                  ] else
                    const Spacer(),
                  Tooltip(
                    message: 'Ara (Ctrl+K)',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: onOpenSearch,
                      child: Container(
                        height: 40,
                        padding: EdgeInsets.symmetric(
                          horizontal: isWideDesktop ? 13 : 11,
                        ),
                        decoration: BoxDecoration(
                          color: ed.track,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: ed.line),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_rounded,
                              size: 18,
                              color: ed.inkSecondary,
                            ),
                            if (isWideDesktop) ...[
                              const SizedBox(width: 8),
                              Text(
                                'Ara',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: ed.inkSecondary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: ed.surface,
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: ed.lineStrong),
                                ),
                                child: Text(
                                  'Ctrl+K',
                                  style: TextStyle(
                                    fontFamily: ed.monoFamily,
                                    fontSize: 11.5,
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
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: onAddCustomDay,
                    child: Container(
                      height: 40,
                      padding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 15 : 11,
                      ),
                      decoration: BoxDecoration(
                        color: ed.ink,
                        borderRadius: BorderRadius.circular(10),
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
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: ed.paper,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: isDark ? 'Açık Görünüm' : 'Koyu Görünüm',
                    onPressed: onToggleTheme,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(40, 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_rounded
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

class _CalendarBrandEmblem extends StatelessWidget {
  final int dayNumber;
  final EditorialStyle ed;

  const _CalendarBrandEmblem({
    required this.dayNumber,
    required this.ed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: ed.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ed.lineStrong),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            height: 8,
            width: double.infinity,
            color: ed.vermilion,
          ),
          Expanded(
            child: Center(
              child: Text(
                '$dayNumber',
                style: TextStyle(
                  fontFamily: ed.monoFamily,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                  color: ed.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
