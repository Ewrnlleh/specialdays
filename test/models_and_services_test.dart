import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:specialdays/core/utils/date_formatter.dart';
import 'package:specialdays/core/utils/hijri_converter.dart';
import 'package:specialdays/core/utils/ics_exporter.dart';
import 'package:specialdays/core/utils/leave_planner.dart';
import 'package:specialdays/core/utils/web_download.dart';
import 'package:specialdays/models/countdown_snapshot.dart';
import 'package:specialdays/models/prayer_times.dart';
import 'package:specialdays/models/reminder_settings.dart';
import 'package:specialdays/models/special_day.dart';
import 'package:specialdays/repositories/special_days_repository.dart';
import 'package:specialdays/services/local_asset_service.dart';
import 'package:specialdays/services/notification_service.dart';
import 'package:specialdays/services/prayer_times_service.dart';
import 'package:specialdays/services/remote_holiday_service.dart';
import 'package:specialdays/services/storage_service.dart';

class _FakeRemoteHolidayService extends RemoteHolidayService {
  final SpecialDaysDataset datasetToReturn;

  _FakeRemoteHolidayService(this.datasetToReturn);

  @override
  Future<SpecialDaysDataset> fetchRemoteDataset({String? url}) async {
    return datasetToReturn;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SpecialDay model & serialization', () {
    test('round-trips JSON and projects recurring dates safely', () {
      final original = SpecialDay(
        id: 'tr_29_ekim',
        title: '29 Ekim Cumhuriyet Bayramı',
        description: 'Ulusal bayramımız.',
        date: DateTime(2026, 10, 29),
        category: DayCategory.national,
        holidayDuration: HolidayDuration.fullDay,
        traditions: const ['Resmî törenler'],
        isRecurringYearly: true,
      );

      final json = original.toJson();
      final decoded = SpecialDay.fromJson(json);

      expect(decoded.id, equals('tr_29_ekim'));
      expect(decoded.title, equals('29 Ekim Cumhuriyet Bayramı'));
      expect(decoded.category, equals(DayCategory.national));
      expect(decoded.isOfficialHoliday, isTrue);

      final projected = decoded.projectToYear(2027);
      expect(projected.date, equals(DateTime(2027, 10, 29)));
    });
  });

  group('Date formatter & Hijri converter', () {
    test('computes relative day labels and bridge tips accurately', () {
      final ref = DateTime(2026, 12, 22);
      expect(
        TurkishDateFormatter.relativeDayLabel(
          DateTime(2026, 12, 22),
          reference: ref,
        ),
        equals('Bugün'),
      );
      expect(
        TurkishDateFormatter.relativeDayLabel(
          DateTime(2026, 12, 23),
          reference: ref,
        ),
        equals('Yarın'),
      );
      expect(
        TurkishDateFormatter.relativeDayLabel(
          DateTime(2027, 1, 1),
          reference: ref,
        ),
        equals('10 gün kaldı'),
      );

      final tip = TurkishDateFormatter.bridgeHolidayTip(
        DateTime(2026, 10, 29),
        isFullHoliday: true,
      );
      expect(tip, isNotNull);
      expect(tip, contains('Cuma'));
    });

    test('converts Gregorian date to valid Hijri representation', () {
      final hijri = HijriConverter.fromGregorian(DateTime(2026, 12, 22));
      expect(hijri.year, greaterThanOrEqualTo(1448));
      expect(hijri.month, inInclusiveRange(1, 12));
      expect(hijri.day, inInclusiveRange(1, 30));
      expect(hijri.format(), isNotEmpty);
    });
  });

  group('CountdownSnapshot', () {
    test('breaks down remaining days, hours, minutes, and seconds', () {
      final target = SpecialDay(
        id: 'tr_yilbasi',
        title: 'Yılbaşı',
        description: 'Yeni yıl.',
        date: DateTime(2027, 1, 1),
        category: DayCategory.publicHoliday,
        holidayDuration: HolidayDuration.fullDay,
      );

      final now = DateTime(2026, 12, 30, 12, 30, 15);
      final snapshot = CountdownSnapshot.calculate(targetDay: target, now: now);

      expect(snapshot.isToday, isFalse);
      expect(snapshot.isPast, isFalse);
      expect(snapshot.days, equals(1));
      expect(snapshot.hours, equals(11));
      expect(snapshot.minutes, equals(29));
      expect(snapshot.seconds, equals(45));
    });

    test('detects today accurately regardless of hour', () {
      final target = SpecialDay(
        id: 'test_today',
        title: 'Bugünkü Gün',
        description: 'Açıklama',
        date: DateTime(2026, 12, 22),
        category: DayCategory.national,
      );

      final snapshot = CountdownSnapshot.calculate(
        targetDay: target,
        now: DateTime(2026, 12, 22, 18, 45),
      );
      expect(snapshot.isToday, isTrue);
      expect(snapshot.days, equals(0));
    });
  });

  group('81 Turkish Provinces, PrayerTimesService, IcsExporter & LeavePlanner',
      () {
    test(
        'includes all 81 official Turkish provinces (01-81) with Turkish & plate search',
        () {
      expect(TurkishCity.allProvinces.length, equals(81));

      final plateSet = TurkishCity.allProvinces.map((c) => c.plateCode).toSet();
      expect(plateSet.length, equals(81));
      for (int code = 1; code <= 81; code++) {
        expect(plateSet.contains(code), isTrue, reason: 'Missing plate $code');
      }

      final idSet = TurkishCity.allProvinces.map((c) => c.id).toSet();
      expect(idSet.length, equals(81));

      expect(TurkishCity.search('61').first.name, equals('Trabzon'));
      expect(TurkishCity.search('sirnak').first.name, equals('Şırnak'));
      expect(TurkishCity.search('İZMİR').first.plateCode, equals(35));
      expect(TurkishCity.search('duzce').first.plateCode, equals(81));
    });

    test(
        'calculates ordered astronomical prayer times across eastern and western provinces',
        () {
      final service = PrayerTimesService();
      final istanbul = TurkishCity.byId('istanbul');
      final igdir = TurkishCity.byId('igdir');
      final canakkale = TurkishCity.byId('canakkale');

      final timings = service.calculateForDate(
        city: istanbul,
        date: DateTime(2026, 12, 22),
      );

      expect(timings.imsak.isBefore(timings.gunes), isTrue);
      expect(timings.gunes.isBefore(timings.ogle), isTrue);
      expect(timings.ogle.isBefore(timings.ikindi), isTrue);
      expect(timings.ikindi.isBefore(timings.aksam), isTrue);
      expect(timings.aksam.isBefore(timings.yatsi), isTrue);

      final eastTimings = service.calculateForDate(
        city: igdir,
        date: DateTime(2027, 3, 21),
      );
      final westTimings = service.calculateForDate(
        city: canakkale,
        date: DateTime(2027, 3, 21),
      );
      expect(eastTimings.aksam.isBefore(westTimings.aksam), isTrue);

      final ramadan2027 = service.buildRamadanImsakiye(
        city: istanbul,
        year: 2027,
      );
      expect(ramadan2027.length, equals(29));
      expect(ramadan2027.first.date, equals(DateTime(2027, 2, 8)));

      final ramadan2029 = service.buildRamadanImsakiye(
        city: istanbul,
        year: 2029,
      );
      expect(ramadan2029.length, equals(30));
      expect(ramadan2029.first.date, equals(DateTime(2029, 1, 16)));
    });

    test('generates valid RFC 5545 ICS calendar payload', () {
      final day = SpecialDay(
        id: 'tr_23_nisan',
        title: '23 Nisan Ulusal Egemenlik ve Çocuk Bayramı',
        description: 'Ulusal bayram.',
        date: DateTime(2027, 4, 23),
        category: DayCategory.national,
        holidayDuration: HolidayDuration.fullDay,
        isRecurringYearly: true,
      );

      final ics = IcsExporter.buildIcsContent(day);
      expect(ics, contains('BEGIN:VCALENDAR'));
      expect(ics, contains('DTSTART;VALUE=DATE:20270423'));
      expect(ics, contains('RRULE:FREQ=YEARLY'));
      expect(ics, contains('BEGIN:VALARM'));
      expect(ics, contains('END:VCALENDAR'));

      final gcalUri = WebActions.buildGoogleCalendarUri(day);
      expect(gcalUri.host, equals('calendar.google.com'));
      expect(gcalUri.queryParameters['dates'], equals('20270423/20270424'));
    });

    test('identifies multi-day leave opportunities from official holidays',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = SpecialDaysRepository(
        localAssetService: LocalAssetService(),
        remoteHolidayService: RemoteHolidayService(),
        storageService: StorageService(prefs),
      );

      final allDays = await repo.loadAllDays(countryCode: 'TR');
      final opps2027 = LeavePlanner.buildOpportunitiesForYear(
        allDays: allDays,
        year: 2027,
      );

      expect(opps2027, isNotEmpty);
      expect(
        opps2027.any((o) => o.totalVacationDays >= 4.0),
        isTrue,
      );
    });
  });

  group('NotificationService & Remote 2029+ Dataset Repository', () {
    test('plans reminders respecting lead days, categories, and master switch',
        () {
      final service = NotificationService(platformEnabled: false);
      final sampleDays = [
        SpecialDay(
          id: 'd1',
          title: 'Yılbaşı',
          description: 'Resmî tatil',
          date: DateTime(2027, 1, 1),
          category: DayCategory.publicHoliday,
          holidayDuration: HolidayDuration.fullDay,
        ),
        SpecialDay(
          id: 'd2',
          title: 'Kültürel Gün',
          description: 'Tatil değil',
          date: DateTime(2027, 1, 5),
          category: DayCategory.cultural,
        ),
      ];

      const settings = AppSettings(
        notificationsEnabled: true,
        reminderLeadDays: [0, 1],
        notificationHour: 9,
        notificationMinute: 30,
        notifiedCategories: {DayCategory.publicHoliday},
      );

      final plan = service.buildReminderPlan(
        allDays: sampleDays,
        settings: settings,
        now: DateTime(2026, 12, 25, 10, 0),
      );

      expect(plan.length, equals(2));
      expect(plan.first.leadDays, equals(1));
      expect(plan.first.fireAt, equals(DateTime(2026, 12, 31, 9, 30)));
      expect(plan.last.leadDays, equals(0));
      expect(plan.last.fireAt, equals(DateTime(2027, 1, 1, 9, 30)));
    });

    test('loads TR and DE country datasets alongside custom recurring days',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = StorageService(prefs);

      await storage.saveCustomDays([
        SpecialDay(
          id: 'custom_bday',
          title: 'Doğum Günüm',
          description: 'Kişisel gün',
          date: DateTime(2026, 7, 20),
          category: DayCategory.personal,
          isRecurringYearly: true,
          isCustom: true,
        ),
      ]);

      final repo = SpecialDaysRepository(
        localAssetService: LocalAssetService(),
        remoteHolidayService: RemoteHolidayService(),
        storageService: storage,
      );

      final trDays = await repo.loadAllDays(countryCode: 'TR');
      final may19In2027 = trDays
          .where((d) => d.normalizedDate == DateTime(2027, 5, 19))
          .toList();
      expect(may19In2027.length, equals(2));

      final deDays = await repo.loadAllDays(countryCode: 'DE');
      expect(
        deDays.any((d) => d.title.contains('Tag der Deutschen Einheit')),
        isTrue,
      );
      expect(
        deDays.any((d) => d.category == DayCategory.religious),
        isTrue,
      );
    });

    test(
        'dynamically expands to 2029+ via remote JSON feed without app rebuild',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = StorageService(prefs);

      final remote2029Payload = SpecialDaysDataset(
        version: '2029.01.0',
        country: 'TR',
        supportedYears: const [2025, 2026, 2027, 2028, 2029],
        days: [
          SpecialDay(
            id: 'tr_ramazan_bayrami_1_2029',
            title: 'Ramazan Bayramı (1. Gün)',
            description: '2029 yılı Ramazan Bayramı birinci günü.',
            date: DateTime(2029, 2, 15),
            category: DayCategory.religious,
            holidayDuration: HolidayDuration.fullDay,
          ),
        ],
      );

      final repo = SpecialDaysRepository(
        localAssetService: LocalAssetService(),
        remoteHolidayService: _FakeRemoteHolidayService(remote2029Payload),
        storageService: storage,
      );

      final changed = await repo.refreshRemoteDatasetIfNeeded(
        now: DateTime(2027, 1, 10, 12, 0),
      );
      expect(changed, isTrue);

      final catalog = await repo.loadCatalog(countryCode: 'TR');
      expect(catalog.version, equals('2029.01.0'));
      expect(catalog.supportedYears, contains(2029));

      // Both the new 2029 religious holiday AND recurring national holidays in 2029 exist
      expect(
        catalog.days.any((d) => d.id == 'tr_ramazan_bayrami_1_2029'),
        isTrue,
      );
      expect(
        catalog.days.any(
          (d) =>
              d.normalizedDate == DateTime(2029, 10, 29) &&
              d.title.contains('Cumhuriyet Bayramı'),
        ),
        isTrue,
      );

      // Subsequent check within 12-hour TTL skips redundant network calls
      final secondAttempt = await repo.refreshRemoteDatasetIfNeeded(
        now: DateTime(2027, 1, 10, 15, 0),
      );
      expect(secondAttempt, isFalse);
    });
  });
}
