import 'package:shared_preferences/shared_preferences.dart';
import 'package:specialdays/models/special_day.dart';
import 'package:specialdays/repositories/special_days_repository.dart';
import 'package:specialdays/services/local_asset_service.dart';
import 'package:specialdays/services/remote_holiday_service.dart';
import 'package:specialdays/services/storage_service.dart';

/// Every bundled day of 2025-2028, the way the site loads them offline.
Future<List<SpecialDay>> loadTurkishCatalog() async {
  SharedPreferences.setMockInitialValues({});
  final repository = SpecialDaysRepository(
    localAssetService: LocalAssetService(),
    remoteHolidayService: RemoteHolidayService(),
    storageService: StorageService(await SharedPreferences.getInstance()),
  );
  return repository.loadAllDays();
}
