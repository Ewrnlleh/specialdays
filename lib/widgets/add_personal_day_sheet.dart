import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/date_formatter.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import '../repositories/special_days_repository.dart';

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
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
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
  bool _pinReminder = true;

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
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    if (_isEditing) {
      _pinReminder = ref
          .watch(appSettingsProvider)
          .pinnedReminderIds
          .contains(widget.existingDay!.id);
    }

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing
                      ? 'Kişisel Özel Günü Düzenle'
                      : 'Kişisel Özel Gün Ekle',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Doğum günü, yıl dönümü veya özel hatırlatmalarınızı takvime kaydedin.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Başlık',
                    hintText: 'Örn: Annemin Doğum Günü',
                    prefixIcon: Icon(Icons.title_rounded),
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
                    labelText: 'Not / Açıklama (İsteğe bağlı)',
                    hintText: 'Kısa bir hatırlatma notu...',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    onTap: _pickDate,
                    leading: const Icon(Icons.calendar_today_rounded),
                    title: const Text(
                      'Tarih',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      TurkishDateFormatter.fullDateWithWeekday(_selectedDate),
                    ),
                    trailing: const Icon(Icons.edit_calendar_rounded),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  title: const Text(
                    'Her yıl tekrarla',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Doğum günü ve yıl dönümleri tüm yıllarda gösterilir.',
                  ),
                  value: _isRecurringYearly,
                  onChanged: (val) => setState(() => _isRecurringYearly = val),
                ),
                if (!_isEditing)
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    title: const Text(
                      'Bildirim hatırlatıcısı kur',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    value: _pinReminder,
                    onChanged: (val) => setState(() => _pinReminder = val),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.check_rounded),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        _isEditing ? 'Güncelle' : 'Kaydet',
                        style: const TextStyle(fontWeight: FontWeight.w700),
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

  Future<void> _pickDate() async {
    final minYear = SpecialDaysRepository.supportedYears.first;
    final maxYear = SpecialDaysRepository.supportedYears.last;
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
      final newId = await ref.read(customDaysProvider.notifier).addCustomDay(
            title: _titleController.text,
            description: _descController.text,
            date: _selectedDate,
            isRecurringYearly: _isRecurringYearly,
          );

      if (_pinReminder) {
        await ref
            .read(appSettingsProvider.notifier)
            .togglePinnedReminder(newId);
      }
    }

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Kişisel özel gün güncellendi.'
                : 'Kişisel özel gün takvime eklendi.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
