import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/special_day.dart';
import 'local_asset_service.dart';

/// Fetches remote special-days JSON datasets (for zero-rebuild 2029+ updates)
/// as well as Nager.Date public holidays as an auxiliary source.
class RemoteHolidayService {
  static const String defaultDatasetUrl =
      'https://raw.githubusercontent.com/Ewrnlleh/specialdays/main/assets/data/tr_special_days.json';

  final Dio _dio;
  final String datasetUrl;

  RemoteHolidayService({
    Dio? dio,
    this.datasetUrl = defaultDatasetUrl,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://date.nager.at/api/v3',
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
              ),
            );

  Future<SpecialDaysDataset> fetchRemoteDataset({String? url}) async {
    final response = await _dio.get<dynamic>(
      url ?? datasetUrl,
      options: Options(responseType: ResponseType.plain),
    );

    if (response.statusCode != 200 || response.data == null) {
      throw Exception(
        'Uzak veri paketi alınamadı (HTTP ${response.statusCode}).',
      );
    }

    final dynamic raw = response.data;
    final dynamic decoded = raw is String ? jsonDecode(raw) : raw;
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Uzak JSON veri formatı geçersiz.');
    }

    return SpecialDaysDataset.fromJson(decoded);
  }

  Future<List<SpecialDay>> fetchPublicHolidays({
    required int year,
    String countryCode = 'TR',
  }) async {
    final response = await _dio.get<List<dynamic>>(
      '/PublicHolidays/$year/$countryCode',
    );

    if (response.statusCode != 200 || response.data == null) {
      throw Exception(
        'Uzak tatil verisi alınamadı (HTTP ${response.statusCode}).',
      );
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
