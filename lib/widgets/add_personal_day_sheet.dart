import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import 'date_picker.dart';
import 'paper_dialog.dart';

/// Adds a personal day to the calendar, or changes one.
class AddPersonalDaySheet extends ConsumerStatefulWidget {
  final DateTime? initialDate;
  final SpecialDay? existingDay;

  const AddPersonalDaySheet({super.key, this.initialDate, this.existingDay});

  static Future<void> show(
    BuildContext context, {
    DateTime? initialDate,
    SpecialDay? existingDay,
  }) =>
      showDialog<void>(
        context: context,
        builder: (_) => AddPersonalDaySheet(
          initialDate: initialDate,
          existingDay: existingDay,
        ),
      );

  @override
  ConsumerState<AddPersonalDaySheet> createState() =>
      _AddPersonalDaySheetState();
}

class _AddPersonalDaySheetState extends ConsumerState<AddPersonalDaySheet> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existingDay?.title);
  late final _note = TextEditingController(
    text: widget.existingDay?.description == CustomDaysNotifier.emptyNote
        ? ''
        : widget.existingDay?.description,
  );
  late DateTime _date = TurkishDateFormatter.dateOnly(
    widget.existingDay?.date ??
        widget.initialDate ??
        ref.read(todayDateProvider),
  );
  late bool _everyYear = widget.existingDay?.isRecurringYearly ?? true;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    return PaperDialog(
      title: widget.existingDay == null ? 'Özel gün ekle' : 'Özel günü düzenle',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _title,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'Başlık',
                hintText: 'Evlilik yıl dönümü',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Bir başlık yaz.'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _note,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Not (isteğe bağlı)',
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: _pickDate,
              style: const ButtonStyle(
                alignment: Alignment.centerLeft,
                minimumSize: WidgetStatePropertyAll(Size(44, 52)),
                // Under the text of the fields above.
                padding: WidgetStatePropertyAll(
                  EdgeInsets.only(left: 18, right: 10),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      TurkishDateFormatter.fullDateWithWeekday(_date),
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down_rounded),
                ],
              ),
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Her yıl tekrarla',
                style: AppType.body(16, color: c.ink),
              ),
              value: _everyYear,
              onChanged: (value) => setState(() => _everyYear = value),
            ),
            const SizedBox(height: 10),
            FilledButton(onPressed: _save, child: const Text('Kaydet')),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final years = ref.read(availableYearsProvider);
    final picked = await pickDate(
      context,
      initial: _date,
      first: DateTime(years.first),
      last: DateTime(years.last, 12, 31),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final days = ref.read(customDaysProvider.notifier);
    final existing = widget.existingDay;
    ref.showDate(_date);
    Navigator.of(context).pop();
    if (existing == null) {
      await days.addCustomDay(
        title: _title.text,
        description: _note.text,
        date: _date,
        isRecurringYearly: _everyYear,
      );
    } else {
      await days.updateCustomDay(
        id: existing.id,
        title: _title.text,
        description: _note.text,
        date: _date,
        isRecurringYearly: _everyYear,
      );
    }
  }
}
