import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';

class AddPersonalDaySheet extends ConsumerStatefulWidget {
  final DateTime? initialDate;
  final SpecialDay? existingDay;

  const AddPersonalDaySheet({
    super.key,
    this.initialDate,
    this.existingDay,
  });

  static Future<void> show(
    BuildContext context, {
    DateTime? initialDate,
    SpecialDay? existingDay,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => AddPersonalDaySheet(
        initialDate: initialDate,
        existingDay: existingDay,
      ),
    );
  }

  @override
  ConsumerState<AddPersonalDaySheet> createState() =>
      _AddPersonalDaySheetState();
}

class _AddPersonalDaySheetState extends ConsumerState<AddPersonalDaySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late DateTime _selectedDate;
  late bool _isRecurringYearly;

  bool get _isEditing => widget.existingDay != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingDay;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _descController = TextEditingController(
      text: existing != null &&
              existing.description != 'Kişisel özel gün hatırlatıcısı.'
          ? existing.description
          : '',
    );
    _selectedDate = TurkishDateFormatter.dateOnly(
      existing?.date ?? widget.initialDate ?? DateTime.now(),
    );
    _isRecurringYearly = existing?.isRecurringYearly ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);

    return Dialog(
      backgroundColor: ed.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: ed.lineStrong),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isEditing
                              ? 'Özel Günü Düzenle'
                              : 'Kişisel Özel Gün Ekle',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: ed.ink,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: ed.inkSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleController,
                    autofocus: true,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: ed.ink,
                    ),
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(
                      labelText: 'Başlık',
                      hintText: 'Örn: Evlilik Yıl Dönümü',
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Lütfen bir başlık girin.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Not (İsteğe bağlı)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: ed.line),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: ed.inkSecondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              TurkishDateFormatter.fullDateWithWeekday(
                                _selectedDate,
                              ),
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: ed.ink,
                              ),
                            ),
                          ),
                          Text(
                            'Değiştir',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: ed.vermilion,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Her yıl tekrarla',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: ed.ink,
                      ),
                    ),
                    value: _isRecurringYearly,
                    onChanged: (val) =>
                        setState(() => _isRecurringYearly = val),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: ed.ink,
                        foregroundColor: ed.paper,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        _isEditing ? 'Güncelle' : 'Kaydet',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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

  Future<void> _pickDate() async {
    final years = ref.read(availableYearsProvider);
    final minYear = years.first;
    final maxYear = years.last;
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(minYear, 1, 1),
      lastDate: DateTime(maxYear, 12, 31),
    );
    if (picked != null) {
      setState(() => _selectedDate = TurkishDateFormatter.dateOnly(picked));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_isEditing) {
      await ref.read(customDaysProvider.notifier).updateCustomDay(
            id: widget.existingDay!.id,
            title: _titleController.text,
            description: _descController.text,
            date: _selectedDate,
            isRecurringYearly: _isRecurringYearly,
          );
    } else {
      await ref.read(customDaysProvider.notifier).addCustomDay(
            title: _titleController.text,
            description: _descController.text,
            date: _selectedDate,
            isRecurringYearly: _isRecurringYearly,
          );
    }

    ref.read(focusedMonthProvider.notifier).state =
        DateTime(_selectedDate.year, _selectedDate.month);
    ref.read(selectedCalendarDateProvider.notifier).state = _selectedDate;

    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}
