import 'dart:convert';
import 'dart:typed_data';
import '../../models/special_day.dart';

class IcsExporter {
  static String buildIcsContent(SpecialDay day) {
    final start = day.normalizedDate;
    final end = DateTime(start.year, start.month, start.day + 1);
    final dtStamp = _formatUtcTimestamp(DateTime.now().toUtc());

    final uid = '${day.id}_${_formatDate(start)}@specialdays.app';
    final summary = _escapeIcs(day.title);
    final descText = [
      day.description,
      'Kategori: ${day.category.label}',
      if (day.holidayDuration.isOfficial)
        'Tatil Durumu: ${day.holidayDuration.label}',
      'Hicrî Tarih: ${day.effectiveHijriLabel}',
    ].join('\\n');

    final lines = <String>[
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//SpecialDays//Ozel Gunler Takvimi//TR',
      'CALSCALE:GREGORIAN',
      'METHOD:PUBLISH',
      'BEGIN:VEVENT',
      'UID:$uid',
      'DTSTAMP:$dtStamp',
      'DTSTART;VALUE=DATE:${_formatDate(start)}',
      'DTEND;VALUE=DATE:${_formatDate(end)}',
      'SUMMARY:$summary',
      'DESCRIPTION:${_escapeIcs(descText)}',
      'CATEGORIES:${_escapeIcs(day.category.label)}',
      if (day.isRecurringYearly) 'RRULE:FREQ=YEARLY',
      'BEGIN:VALARM',
      'TRIGGER:-PT15H',
      'ACTION:DISPLAY',
      'DESCRIPTION:$summary yarın!',
      'END:VALARM',
      'END:VEVENT',
      'END:VCALENDAR',
    ];

    return '${lines.join('\r\n')}\r\n';
  }

  static Uint8List buildIcsBytes(SpecialDay day) {
    return Uint8List.fromList(utf8.encode(buildIcsContent(day)));
  }

  static String _formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y$m$day';
  }

  static String _formatUtcTimestamp(DateTime dt) {
    final d = _formatDate(dt);
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '${d}T$h$m${s}Z';
  }

  static String _escapeIcs(String value) {
    return value
        .replaceAll(',', r'\,')
        .replaceAll(';', r'\;')
        .replaceAll('\r\n', r'\n')
        .replaceAll('\n', r'\n');
  }
}
