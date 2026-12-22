import 'package:dio/dio.dart';
import '../models/special_day.dart';

/// Fetches official public holidays from Nager.Date public holiday API
/// so new or extraordinary official holidays can be synced remotely without
/// requiring private API keys in client code.
class RemoteHolidayService {
  final Dio _dio;

  RemoteHolidayService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://date.nager.at/api/v3',
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
              ),
            );

  Future<List<SpecialDay>> fetchPublicHolidays({
    required int year,
    String countryCode = 'TR',
  }) async {
    final response = await _dio.get<List<dynamic>>(
      '/PublicHolidays/$year/$countryCode',
    );

    if (response.statusCode != 200 || response.data == null) {
      throw Exception(
          'Uzak tatil verisi alınamadı (HTTP ${response.statusCode}).');
    }

    final items = <SpecialDay>[];
    for (final entry in response.data!) {
      if (entry is! Map<String, dynamic>) continue;
      final rawDate = entry['date'];
      final localName = entry['localName'] ?? entry['name'];
      if (rawDate is! String || localName is! String) continue;

      final parsed = DateTime.tryParse(rawDate);
      if (parsed == null) continue;

      final lower = localName.toLowerCase();
      final isReligious = lower.contains('ramazan') || lower.contains('kurban');
      final isNational = lower.contains('cumhuriyet') ||
          lower.contains('zafer') ||
          lower.contains('egemenlik') ||
          lower.contains('gençlik') ||
          lower.contains('demokrasi');

      final category = isReligious
          ? DayCategory.religious
          : (isNational ? DayCategory.national : DayCategory.publicHoliday);

      items.add(
        SpecialDay(
          id: 'remote_${countryCode.toLowerCase()}_$rawDate',
          title: localName,
          description: '$year yılı resmî tatil takvimi kaydı.',
          date: DateTime(parsed.year, parsed.month, parsed.day),
          category: category,
          holidayDuration: HolidayDuration.fullDay,
          traditions: const ['Resmî tatil takviminden senkronize edildi.'],
        ),
      );
    }

    return items;
  }
}
