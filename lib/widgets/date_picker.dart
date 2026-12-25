import 'package:flutter/material.dart';
import '../core/utils/date_formatter.dart';

/// Asks for a date between [first] and [last]. Returns null when the visitor
/// changes their mind.
Future<DateTime?> pickDate(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) async {
  final picked = await showDatePicker(
    context: context,
    initialEntryMode: DatePickerEntryMode.calendarOnly,
    initialDate: initial,
    firstDate: first,
    lastDate: last,
    helpText: 'Tarih seç',
    cancelText: 'Vazgeç',
    confirmText: 'Seç',
  );
  return picked == null ? null : TurkishDateFormatter.dateOnly(picked);
}
