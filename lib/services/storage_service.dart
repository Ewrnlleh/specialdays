import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reminder_settings.dart';
import '../models/special_day.dart';
import 'local_asset_service.dart';

class StorageService {
  static const String _favoritesKey = 'sp_favorite_ids_v1';
  static const String _customDaysKey = 'sp_custom_days_v1';
  static const String _remoteDaysPrefix = 'sp_remote_days_v2_';
  static const String _remoteDatasetKey = 'sp_remote_dataset_v1';
  static const String _lastSyncKey = 'sp_last_remote_sync_v1';
  static const String _settingsKey = 'sp_app_settings_v1';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  Set<String> loadFavoriteIds() {
    final list = _prefs.getStringList(_favoritesKey);
    return list?.toSet() ?? <String>{};
  }

  Future<void> saveFavoriteIds(Set<String> ids) async {
    await _prefs.setStringList(_favoritesKey, ids.toList(growable: false));
  }

  List<SpecialDay> loadCustomDays() => _loadDayList(_customDaysKey);

  Future<void> saveCustomDays(List<SpecialDay> days) =>
      _saveDayList(_customDaysKey, days);

  List<SpecialDay> loadRemoteSyncedDays({String countryCode = 'TR'}) =>
      _loadDayList('$_remoteDaysPrefix${countryCode.toUpperCase()}');

  Future<void> saveRemoteSyncedDays(
    List<SpecialDay> days, {
    String countryCode = 'TR',
  }) =>
      _saveDayList('$_remoteDaysPrefix${countryCode.toUpperCase()}', days);

  SpecialDaysDataset? loadCachedRemoteDataset() {
    final raw = _prefs.getString(_remoteDatasetKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return SpecialDaysDataset.fromJson(decoded);
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> saveCachedRemoteDataset(SpecialDaysDataset dataset) async {
    await _prefs.setString(_remoteDatasetKey, jsonEncode(dataset.toJson()));
  }

  DateTime? loadLastSyncTime() {
    final raw = _prefs.getString(_lastSyncKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> saveLastSyncTime(DateTime time) async {
    await _prefs.setString(_lastSyncKey, time.toIso8601String());
  }

  bool isRemoteRefreshDue({
    Duration ttl = const Duration(hours: 12),
    DateTime? now,
  }) {
    final last = loadLastSyncTime();
    if (last == null) return true;
    final current = now ?? DateTime.now();
    return current.difference(last) >= ttl;
  }

  AppSettings loadSettings() {
    final raw = _prefs.getString(_settingsKey);
    if (raw == null) return const AppSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSettings.fromJson(decoded);
      }
    } catch (_) {
      // Corrupted preferences safely fall back to defaults.
    }
    return const AppSettings();
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  List<SpecialDay> _loadDayList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(SpecialDay.fromJson)
            .toList(growable: false);
      }
    } catch (_) {
      return const [];
    }
    return const [];
  }

  Future<void> _saveDayList(String key, List<SpecialDay> days) async {
    final encoded = jsonEncode(days.map((d) => d.toJson()).toList());
    await _prefs.setString(key, encoded);
  }
}
