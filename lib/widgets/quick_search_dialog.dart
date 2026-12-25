import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/day_search.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import 'day_row.dart';
import 'paper_dialog.dart';

/// Finds special days by name, kind, month or year. Enter opens the first.
class QuickSearchDialog extends ConsumerStatefulWidget {
  final ValueChanged<SpecialDay> onSelectDay;

  const QuickSearchDialog({super.key, required this.onSelectDay});

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<SpecialDay> onSelectDay,
  }) =>
      showDialog<void>(
        context: context,
        builder: (_) => QuickSearchDialog(onSelectDay: onSelectDay),
      );

  @override
  ConsumerState<QuickSearchDialog> createState() => _QuickSearchDialogState();
}

class _QuickSearchDialogState extends ConsumerState<QuickSearchDialog> {
  String _query = '';

  void _open(SpecialDay day) {
    Navigator.of(context).pop();
    widget.onSelectDay(day);
  }

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final today = ref.watch(todayDateProvider);
    final found = searchDays(
      ref.watch(visibleSpecialDaysProvider).valueOrNull ?? const [],
      _query,
      today: today,
    );

    return PaperDialog(
      title: 'Gün ara',
      width: 600,
      fills: true,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
              FocusScope.of(context).nextFocus(),
          const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
              FocusScope.of(context).previousFocus(),
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
              child: TextField(
                autofocus: true,
                textInputAction: TextInputAction.done,
                onChanged: (value) => setState(() => _query = value),
                onSubmitted: (_) {
                  if (found.isNotEmpty) _open(found.first);
                },
                decoration: const InputDecoration(
                  labelText: 'Günün adı, ayı ya da yılı',
                  hintText: 'Ramazan 2027',
                ),
              ),
            ),
            Expanded(
              child: found.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                      child: Text(
                        '“${_query.trim()}” ile eşleşen bir gün yok. '
                        '“Kandil”, “23 Nisan” ya da “Mart 2027” gibi '
                        'aramalar deneyebilirsin.',
                        style: AppType.body(16, color: c.inkSoft),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      itemCount: found.length,
                      itemBuilder: (context, index) => DayRow(
                        day: found[index],
                        today: today,
                        showMonth: true,
                        onTap: () => _open(found[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
