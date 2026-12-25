import 'dart:typed_data';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/special_day.dart';
import 'ics_exporter.dart';
import 'web_download_stub.dart'
    if (dart.library.js_interop) 'web_download_web.dart' as impl;

class WebActions {
  static Uri buildGoogleCalendarUri(SpecialDay day) {
    final start = day.normalizedDate;
    final end = DateTime(start.year, start.month, start.day + 1);
    String fmt(DateTime d) => '${d.year.toString().padLeft(4, '0')}'
        '${d.month.toString().padLeft(2, '0')}'
        '${d.day.toString().padLeft(2, '0')}';

    final details = [
      day.description,
      'Hicrî Tarih: ${day.effectiveHijriLabel}',
      if (day.holidayDuration.isOfficial) 'Durum: ${day.holidayDuration.label}',
    ].join('\n');

    return Uri.https(
      'calendar.google.com',
      '/calendar/render',
      <String, String>{
        'action': 'TEMPLATE',
        'text': day.title,
        'dates': '${fmt(start)}/${fmt(end)}',
        'details': details,
      },
    );
  }

  static Future<bool> openInGoogleCalendar(SpecialDay day) async {
    final uri = buildGoogleCalendarUri(day);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> downloadIcs(SpecialDay day) async {
    final bytes = IcsExporter.buildIcsBytes(day);
    final fileName = '${day.id}.ics';
    final downloaded = impl.triggerBrowserDownload(
      bytes: bytes,
      fileName: fileName,
      mimeType: 'text/calendar;charset=utf-8',
    );
    if (downloaded) return true;

    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'text/calendar')],
          fileNameOverrides: [fileName],
          subject: day.title,
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> downloadPng({
    required Uint8List pngBytes,
    required String fileName,
    required String fallbackTitle,
  }) async {
    final downloaded = impl.triggerBrowserDownload(
      bytes: pngBytes,
      fileName: fileName,
      mimeType: 'image/png',
    );
    if (downloaded) return true;

    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(pngBytes, mimeType: 'image/png')],
          fileNameOverrides: [fileName],
          subject: fallbackTitle,
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
