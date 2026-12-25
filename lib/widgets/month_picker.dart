import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../providers/special_days_providers.dart';
import 'choice_tabs.dart';
import 'paper_dialog.dart';
import 'pressable.dart';

/// Jumps to any month of the calendar's years.
class MonthPicker extends ConsumerStatefulWidget {
  const MonthPicker({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
        context: context,
        builder: (_) => const MonthPicker(),
      );

  @override
  ConsumerState<MonthPicker> createState() => _MonthPickerState();
}

class _MonthPickerState extends ConsumerState<MonthPicker> {
  late int _year = ref.read(focusedMonthProvider).year;

  @override
  Widget build(BuildContext context) {
    final focused = ref.watch(focusedMonthProvider);
    return PaperDialog(
      title: 'Ay ve yıl seç',
      width: 400,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChoiceTabs<int>(
            options: [
              for (final year in ref.watch(availableYearsProvider))
                (value: year, label: '$year'),
            ],
            selected: _year,
            onSelected: (year) => setState(() => _year = year),
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 10),
          for (var row = 0; row < 4; row++)
            Row(
              children: [
                for (var month = row * 3 + 1; month <= row * 3 + 3; month++)
                  Expanded(
                    child: _MonthButton(
                      month: month,
                      selected: focused.year == _year && focused.month == month,
                      onTap: () {
                        ref.showMonth(DateTime(_year, month));
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _MonthButton extends StatelessWidget {
  final int month;
  final bool selected;
  final VoidCallback onTap;

  const _MonthButton({
    required this.month,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    return Pressable(
      onTap: onTap,
      selected: selected,
      child: Container(
        height: 52,
        alignment: Alignment.center,
        color: selected ? c.accent : null,
        child: Text(
          TurkishDateFormatter.monthName(month),
          style: AppType.label(
            22,
            color: selected ? c.onAccent : c.ink,
            strong: true,
          ),
        ),
      ),
    );
  }
}
