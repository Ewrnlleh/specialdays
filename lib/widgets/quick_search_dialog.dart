import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import 'modern_ui.dart';

class QuickSearchDialog extends ConsumerStatefulWidget {
  final ValueChanged<SpecialDay> onSelectDay;

  const QuickSearchDialog({
    super.key,
    required this.onSelectDay,
  });

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<SpecialDay> onSelectDay,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => QuickSearchDialog(onSelectDay: onSelectDay),
    );
  }

  @override
  ConsumerState<QuickSearchDialog> createState() => _QuickSearchDialogState();
}

class _QuickSearchDialogState extends ConsumerState<QuickSearchDialog> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);
    final allDays =
        ref.watch(visibleSpecialDaysProvider).valueOrNull ?? const [];
    final today = ref.watch(todayDateProvider);

    final q = _query.trim().toLowerCase();
    final filtered = allDays.where((d) {
      if (q.isEmpty) return !d.normalizedDate.isBefore(today);
      return d.title.toLowerCase().contains(q) ||
          TurkishDateFormatter.monthName(d.date.month)
              .toLowerCase()
              .contains(q) ||
          '${d.date.year}'.contains(q) ||
          d.effectiveHijriLabel.toLowerCase().contains(q);
    }).toList();

    filtered.sort((a, b) {
      final aUpcoming = !a.normalizedDate.isBefore(today);
      final bUpcoming = !b.normalizedDate.isBefore(today);
      if (aUpcoming != bUpcoming) return aUpcoming ? -1 : 1;
      return a.normalizedDate.compareTo(b.normalizedDate);
    });
    final matches = filtered.take(14).toList(growable: false);

    return Dialog(
      backgroundColor: ed.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: ed.lineStrong),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 660, maxHeight: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: ed.ink, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      onChanged: (val) => setState(() => _query = val),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: ed.ink,
                      ),
                      decoration: InputDecoration(
                        hintText:
                            'Özel gün, bayram, kandil veya yıl ara (örn. Ramazan 2027)...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        hintStyle: TextStyle(
                          color: ed.inkMuted,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    IconButton(
                      tooltip: 'Temizle',
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                      icon: Icon(Icons.close_rounded, color: ed.inkSecondary),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: ed.surfaceMuted,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: ed.lineStrong),
                    ),
                    child: Text(
                      'ESC',
                      style: TextStyle(
                        fontFamily: ed.monoFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ed.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: ed.lineStrong),
            Flexible(
              child: matches.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(40),
                      child: Text(
                        'Eşleşen bir gün bulunamadı.',
                        style: TextStyle(
                          color: ed.inkSecondary,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: matches.length,
                      separatorBuilder: (context, index) =>
                          Divider(height: 1, color: ed.line),
                      itemBuilder: (context, index) {
                        final day = matches[index];
                        final palette =
                            AppTheme.paletteFor(day.category, theme.brightness);
                        return InkWell(
                          onTap: () {
                            Navigator.of(context).pop();
                            widget.onSelectDay(day);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 15,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 112,
                                  child: Text(
                                    '${day.date.day.toString().padLeft(2, '0')} '
                                    '${TurkishDateFormatter.shortMonthName(day.date.month)} '
                                    '${day.date.year}',
                                    style: TextStyle(
                                      fontFamily: ed.monoFamily,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: ed.inkSecondary,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    day.title,
                                    style: TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w700,
                                      color: ed.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                EditorialBadge(
                                  text: day.isOfficialHoliday
                                      ? 'Resmî Tatil'
                                      : day.category.label,
                                  background: palette.container,
                                  foreground: palette.onContainer,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
