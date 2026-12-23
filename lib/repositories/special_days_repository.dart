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

  SpecialDaysDataset? _cachedBundledDataset;

  SpecialDaysRepository({
    required LocalAssetService localAssetService,
    required RemoteHolidayService remoteHolidayService,
    required StorageService storageService,
  })  : _localAssetService = localAssetService,
        _remoteHolidayService = remoteHolidayService,
        _storageService = storageService;

  Future<({List<SpecialDay> days, List<int> supportedYears, String version})>
      loadCatalog({
    String countryCode = 'TR',
    List<SpecialDay>? customDaysOverride,
  }) async {
    _cachedBundledDataset ??= await _localAssetService.loadBundledDataset();
    final bundled = _cachedBundledDataset!;
    final remoteDataset = _storageService.loadCachedRemoteDataset();

    final effectiveTrSource = _mergeDatasets(
      bundled: bundled,
      remote: remoteDataset,
    );
    final activeYears = effectiveTrSource.supportedYears;
    final upperCode = countryCode.toUpperCase();

    final List<SpecialDay> baseDays;
    if (upperCode == 'TR') {
      baseDays = _expandAcrossYears(effectiveTrSource.days, activeYears);
    } else {
      final countryHolidays = _expandAcrossYears(
        SupportedCountry.offlineBaseHolidays(upperCode),
        activeYears,
      );
      final religiousDays = effectiveTrSource.days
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
    final customExpanded = _expandAcrossYears(customRaw, activeYears);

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

    return (
      days: merged,
      supportedYears: activeYears,
      version: effectiveTrSource.version,
    );
  }

  Future<List<SpecialDay>> loadAllDays({
    String countryCode = 'TR',
    List<SpecialDay>? customDaysOverride,
  }) async {
    final catalog = await loadCatalog(
      countryCode: countryCode,
      customDaysOverride: customDaysOverride,
    );
    return catalog.days;
  }

  /// Automatically fetches the remote JSON dataset (including 2029+ additions)
  /// without requiring an app rebuild. Returns true if stored data changed.
  Future<bool> refreshRemoteDatasetIfNeeded({
    bool force = false,
    DateTime? now,
  }) async {
    if (!force && !_storageService.isRemoteRefreshDue(now: now)) {
      return false;
    }

    final previous = _storageService.loadCachedRemoteDataset();
    final fetched = await _remoteHolidayService.fetchRemoteDataset();
    if (fetched.days.isEmpty) return false;

    await _storageService.saveCachedRemoteDataset(fetched);
    await _storageService.saveLastSyncTime(now ?? DateTime.now());

    if (previous == null) {
      _cachedBundledDataset ??= await _localAssetService.loadBundledDataset();
      return fetched.version != _cachedBundledDataset!.version ||
          fetched.days.length != _cachedBundledDataset!.days.length ||
          fetched.supportedYears.length !=
              _cachedBundledDataset!.supportedYears.length;
    }

    return fetched.version != previous.version ||
        fetched.days.length != previous.days.length ||
        fetched.supportedYears.length != previous.supportedYears.length;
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

  SpecialDaysDataset _mergeDatasets({
    required SpecialDaysDataset bundled,
    required SpecialDaysDataset? remote,
  }) {
    final yearSet = <int>{
      ...supportedYears,
      ...bundled.supportedYears,
    };

    if (remote == null || remote.days.isEmpty) {
      final years = yearSet.toList()..sort();
      return SpecialDaysDataset(
        version: bundled.version,
        country: bundled.country,
        supportedYears: years,
        days: bundled.days,
      );
    }

    yearSet.addAll(remote.supportedYears);
    final remoteIsNewerOrEqual = remote.version.compareTo(bundled.version) >= 0;

    final byId = <String, SpecialDay>{
      for (final d in bundled.days) d.id: d,
    };
    for (final d in remote.days) {
      if (remoteIsNewerOrEqual || !byId.containsKey(d.id)) {
        byId[d.id] = d;
      }
    }

    final sortedYears = yearSet.toList()..sort();
    return SpecialDaysDataset(
      version: remoteIsNewerOrEqual ? remote.version : bundled.version,
      country: bundled.country,
      supportedYears: sortedYears,
      days: byId.values.toList(growable: false),
    );
  }

  List<SpecialDay> _expandAcrossYears(
    List<SpecialDay> source,
    List<int> targetYears,
  ) {
    final expanded = <SpecialDay>[];
    for (final day in source) {
      if (day.isRecurringYearly) {
        for (final year in targetYears) {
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
