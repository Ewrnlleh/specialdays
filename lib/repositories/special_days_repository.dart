import '../models/country_catalog.dart';
import '../models/special_day.dart';
import '../services/local_asset_service.dart';
import '../services/remote_holiday_service.dart';
import '../services/storage_service.dart';

class SpecialDaysRepository {
  static const List<int> supportedYears = [2025, 2026, 2027, 2028];

  final LocalAssetService _localAssetService;
  final RemoteHolidayService _remoteHolidayService;
  final StorageService _storageService;

  List<SpecialDay>? _cachedBundledDays;

  SpecialDaysRepository({
    required LocalAssetService localAssetService,
    required RemoteHolidayService remoteHolidayService,
    required StorageService storageService,
  })  : _localAssetService = localAssetService,
        _remoteHolidayService = remoteHolidayService,
        _storageService = storageService;

  Future<List<SpecialDay>> loadAllDays({
    String countryCode = 'TR',
    List<SpecialDay>? customDaysOverride,
  }) async {
    _cachedBundledDays ??= await _localAssetService.loadBundledDays();
    final upperCode = countryCode.toUpperCase();

    final List<SpecialDay> baseDays;
    if (upperCode == 'TR') {
      baseDays = _expandAcrossSupportedYears(_cachedBundledDays!);
    } else {
      final countryHolidays = _expandAcrossSupportedYears(
        SupportedCountry.offlineBaseHolidays(upperCode),
      );
      // Keep Diyanet religious days available alongside the selected country's civic holidays
      final religiousDays = _cachedBundledDays!
          .where((d) => d.category == DayCategory.religious)
          .map(
            (d) => upperCode == 'AZ'
                ? d
                : d.copyWith(holidayDuration: HolidayDuration.none),
          )
          .toList(growable: false);
      baseDays = [...countryHolidays, ...religiousDays];
    }

    final remoteCached =
        _storageService.loadRemoteSyncedDays(countryCode: upperCode);
    final customRaw = customDaysOverride ?? _storageService.loadCustomDays();
    final customExpanded = _expandAcrossSupportedYears(customRaw);

    final merged = <SpecialDay>[...baseDays];

    final coveredOfficialDates = baseDays
        .where((d) => d.isOfficialHoliday)
        .map((d) => d.normalizedDate)
        .toSet();

    for (final remote in remoteCached) {
      if (!coveredOfficialDates.contains(remote.normalizedDate)) {
        merged.add(remote.copyWith(countryCode: upperCode));
      }
    }

    merged.addAll(customExpanded);
    merged.sort(_compareDays);
    return merged;
  }

  Future<DateTime> syncRemoteHolidays({
    String countryCode = 'TR',
    List<int>? years,
  }) async {
    final upperCode = countryCode.toUpperCase();
    final targetYears = years ??
        [
          DateTime.now().year,
          DateTime.now().year + 1,
        ];

    final fetched = <SpecialDay>[];
    for (final year in targetYears) {
      final list = await _remoteHolidayService.fetchPublicHolidays(
        year: year,
        countryCode: upperCode,
      );
      fetched.addAll(list);
    }

    await _storageService.saveRemoteSyncedDays(
      fetched,
      countryCode: upperCode,
    );
    final now = DateTime.now();
    await _storageService.saveLastSyncTime(now);
    return now;
  }

  List<SpecialDay> _expandAcrossSupportedYears(List<SpecialDay> source) {
    final expanded = <SpecialDay>[];
    for (final day in source) {
      if (day.isRecurringYearly) {
        for (final year in supportedYears) {
          expanded.add(day.projectToYear(year));
        }
      } else {
        expanded.add(day);
      }
    }
    return expanded;
  }

  int _compareDays(SpecialDay a, SpecialDay b) {
    final dateOrder = a.normalizedDate.compareTo(b.normalizedDate);
    if (dateOrder != 0) return dateOrder;
    if (a.isOfficialHoliday != b.isOfficialHoliday) {
      return a.isOfficialHoliday ? -1 : 1;
    }
    return a.title.compareTo(b.title);
  }
}
