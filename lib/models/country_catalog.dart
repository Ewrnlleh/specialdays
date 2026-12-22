import 'special_day.dart';

class SupportedCountry {
  final String code;
  final String name;
  final String badge;
  final String subtitle;

  const SupportedCountry({
    required this.code,
    required this.name,
    required this.badge,
    required this.subtitle,
  });

  static const List<SupportedCountry> all = [
    SupportedCountry(
      code: 'TR',
      name: 'Türkiye',
      badge: 'TR',
      subtitle: 'Resmî Gazete & Diyanet Takvimi',
    ),
    SupportedCountry(
      code: 'AZ',
      name: 'Azerbaycan',
      badge: 'AZ',
      subtitle: 'Resmî Bayramlar & Dinî Günler',
    ),
    SupportedCountry(
      code: 'DE',
      name: 'Almanya',
      badge: 'DE',
      subtitle: 'Federal Resmî Tatiller & Dinî Takvim',
    ),
    SupportedCountry(
      code: 'NL',
      name: 'Hollanda',
      badge: 'NL',
      subtitle: 'Ulusal Tatiller & Dinî Takvim',
    ),
    SupportedCountry(
      code: 'GB',
      name: 'Birleşik Krallık',
      badge: 'GB',
      subtitle: 'Bank Holidays & Dinî Takvim',
    ),
    SupportedCountry(
      code: 'US',
      name: 'ABD',
      badge: 'US',
      subtitle: 'Federal Holidays & Dinî Takvim',
    ),
  ];

  static SupportedCountry byCode(String? code) {
    for (final c in all) {
      if (c.code == code) return c;
    }
    return all.first;
  }

  static List<SpecialDay> offlineBaseHolidays(String countryCode) {
    return switch (countryCode) {
      'AZ' => [
          SpecialDay(
            id: 'az_new_year',
            title: 'Yeni İl Bayramı',
            description: 'Azerbaycan genelinde yeni yıl resmî tatil günüdür.',
            date: DateTime(2026, 1, 1),
            category: DayCategory.publicHoliday,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'AZ',
          ),
          SpecialDay(
            id: 'az_novruz',
            title: 'Novruz Bayramı',
            description: 'Azerbaycan\'ın en köklü bahar ve kültür bayramıdır.',
            date: DateTime(2026, 3, 20),
            category: DayCategory.national,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'AZ',
          ),
          SpecialDay(
            id: 'az_independence',
            title: 'Müstəqillik Günü (Bağımsızlık Günü)',
            description:
                '28 Mayıs 1918 Azerbaycan Demokratik Cumhuriyeti\'nin kuruluş yıl dönümüdür.',
            date: DateTime(2026, 5, 28),
            category: DayCategory.national,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'AZ',
          ),
          SpecialDay(
            id: 'az_victory',
            title: 'Zəfər Günü (Zafer Günü)',
            description:
                '8 Kasım Karabağ Zaferi\'nin kutlandığı ulusal bayram ve resmî tatildir.',
            date: DateTime(2026, 11, 8),
            category: DayCategory.national,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'AZ',
          ),
          SpecialDay(
            id: 'az_flag',
            title: 'Dövlət Bayrağı Günü',
            description: 'Azerbaycan Devlet Bayrağı Günü ve resmî tatildir.',
            date: DateTime(2026, 11, 9),
            category: DayCategory.national,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'AZ',
          ),
        ],
      'DE' => [
          SpecialDay(
            id: 'de_neujahr',
            title: 'Neujahr (Yılbaşı)',
            description: 'Almanya genelinde federal resmî tatildir.',
            date: DateTime(2026, 1, 1),
            category: DayCategory.publicHoliday,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'DE',
          ),
          SpecialDay(
            id: 'de_arbeit',
            title: 'Tag der Arbeit (1 Mayıs İşçi Bayramı)',
            description: 'Almanya genelinde federal resmî tatildir.',
            date: DateTime(2026, 5, 1),
            category: DayCategory.publicHoliday,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'DE',
          ),
          SpecialDay(
            id: 'de_einheit',
            title: 'Tag der Deutschen Einheit (Alman Birliği Günü)',
            description:
                '3 Ekim Almanya\'nın ulusal birleşme bayramı ve federal resmî tatildir.',
            date: DateTime(2026, 10, 3),
            category: DayCategory.national,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'DE',
          ),
          SpecialDay(
            id: 'de_xmas1',
            title: '1. Weihnachtstag (Noel 1. Gün)',
            description: 'Almanya genelinde resmî tatildir.',
            date: DateTime(2026, 12, 25),
            category: DayCategory.publicHoliday,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'DE',
          ),
          SpecialDay(
            id: 'de_xmas2',
            title: '2. Weihnachtstag (Noel 2. Gün)',
            description: 'Almanya genelinde resmî tatildir.',
            date: DateTime(2026, 12, 26),
            category: DayCategory.publicHoliday,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'DE',
          ),
        ],
      'NL' => [
          SpecialDay(
            id: 'nl_new_year',
            title: 'Nieuwjaarsdag (Yılbaşı)',
            description: 'Hollanda genelinde resmî tatildir.',
            date: DateTime(2026, 1, 1),
            category: DayCategory.publicHoliday,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'NL',
          ),
          SpecialDay(
            id: 'nl_kings_day',
            title: 'Koningsdag (Kral Günü)',
            description:
                'Hollanda\'nın en büyük ulusal bayramı ve resmî tatilidir.',
            date: DateTime(2026, 4, 27),
            category: DayCategory.national,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'NL',
          ),
          SpecialDay(
            id: 'nl_liberation',
            title: 'Bevrijdingsdag (Kurtuluş Günü)',
            description: '5 Mayıs Hollanda Kurtuluş ve Özgürlük Günüdür.',
            date: DateTime(2026, 5, 5),
            category: DayCategory.national,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'NL',
          ),
          SpecialDay(
            id: 'nl_xmas1',
            title: 'Eerste Kerstdag',
            description: 'Hollanda genelinde resmî tatildir.',
            date: DateTime(2026, 12, 25),
            category: DayCategory.publicHoliday,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'NL',
          ),
          SpecialDay(
            id: 'nl_xmas2',
            title: 'Tweede Kerstdag',
            description: 'Hollanda genelinde resmî tatildir.',
            date: DateTime(2026, 12, 26),
            category: DayCategory.publicHoliday,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'NL',
          ),
        ],
      'GB' => [
          SpecialDay(
            id: 'gb_new_year',
            title: 'New Year\'s Day',
            description:
                'Birleşik Krallık genelinde resmî tatildir (Bank Holiday).',
            date: DateTime(2026, 1, 1),
            category: DayCategory.publicHoliday,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'GB',
          ),
          SpecialDay(
            id: 'gb_xmas',
            title: 'Christmas Day',
            description: 'Birleşik Krallık genelinde resmî tatildir.',
            date: DateTime(2026, 12, 25),
            category: DayCategory.publicHoliday,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'GB',
          ),
          SpecialDay(
            id: 'gb_boxing',
            title: 'Boxing Day',
            description: '26 Aralık Birleşik Krallık resmî tatil günüdür.',
            date: DateTime(2026, 12, 26),
            category: DayCategory.publicHoliday,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'GB',
          ),
        ],
      'US' => [
          SpecialDay(
            id: 'us_new_year',
            title: 'New Year\'s Day',
            description: 'ABD federal resmî tatil günüdür.',
            date: DateTime(2026, 1, 1),
            category: DayCategory.publicHoliday,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'US',
          ),
          SpecialDay(
            id: 'us_juneteenth',
            title: 'Juneteenth National Independence Day',
            description: '19 Haziran ABD federal özgürlük tatilidir.',
            date: DateTime(2026, 6, 19),
            category: DayCategory.national,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'US',
          ),
          SpecialDay(
            id: 'us_independence',
            title: 'Independence Day (4 Temmuz Bağımsızlık Günü)',
            description:
                'ABD Bağımsızlık Bildirgesi\'nin yıl dönümü ve ulusal tatildir.',
            date: DateTime(2026, 7, 4),
            category: DayCategory.national,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'US',
          ),
          SpecialDay(
            id: 'us_veterans',
            title: 'Veterans Day',
            description: '11 Kasım ABD Gaziler Günü federal tatilidir.',
            date: DateTime(2026, 11, 11),
            category: DayCategory.national,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'US',
          ),
          SpecialDay(
            id: 'us_xmas',
            title: 'Christmas Day',
            description: '25 Aralık ABD federal resmî tatilidir.',
            date: DateTime(2026, 12, 25),
            category: DayCategory.publicHoliday,
            holidayDuration: HolidayDuration.fullDay,
            isRecurringYearly: true,
            countryCode: 'US',
          ),
        ],
      _ => const [],
    };
  }
}
