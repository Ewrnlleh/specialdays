class TurkishCity {
  final int plateCode;
  final String id;
  final String name;
  final double latitude;
  final double longitude;

  const TurkishCity({
    required this.plateCode,
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  String get plateLabel => plateCode.toString().padLeft(2, '0');

  static const List<TurkishCity> allProvinces = [
    TurkishCity(
      plateCode: 1,
      id: 'adana',
      name: 'Adana',
      latitude: 37.0000,
      longitude: 35.3213,
    ),
    TurkishCity(
      plateCode: 2,
      id: 'adiyaman',
      name: 'Adıyaman',
      latitude: 37.7648,
      longitude: 38.2786,
    ),
    TurkishCity(
      plateCode: 3,
      id: 'afyonkarahisar',
      name: 'Afyonkarahisar',
      latitude: 38.7507,
      longitude: 30.5567,
    ),
    TurkishCity(
      plateCode: 4,
      id: 'agri',
      name: 'Ağrı',
      latitude: 39.7191,
      longitude: 43.0503,
    ),
    TurkishCity(
      plateCode: 5,
      id: 'amasya',
      name: 'Amasya',
      latitude: 40.6499,
      longitude: 35.8353,
    ),
    TurkishCity(
      plateCode: 6,
      id: 'ankara',
      name: 'Ankara',
      latitude: 39.9334,
      longitude: 32.8597,
    ),
    TurkishCity(
      plateCode: 7,
      id: 'antalya',
      name: 'Antalya',
      latitude: 36.8969,
      longitude: 30.7133,
    ),
    TurkishCity(
      plateCode: 8,
      id: 'artvin',
      name: 'Artvin',
      latitude: 41.1828,
      longitude: 41.8183,
    ),
    TurkishCity(
      plateCode: 9,
      id: 'aydin',
      name: 'Aydın',
      latitude: 37.8560,
      longitude: 27.8416,
    ),
    TurkishCity(
      plateCode: 10,
      id: 'balikesir',
      name: 'Balıkesir',
      latitude: 39.6484,
      longitude: 27.8826,
    ),
    TurkishCity(
      plateCode: 11,
      id: 'bilecik',
      name: 'Bilecik',
      latitude: 40.1451,
      longitude: 29.9799,
    ),
    TurkishCity(
      plateCode: 12,
      id: 'bingol',
      name: 'Bingöl',
      latitude: 38.8855,
      longitude: 40.4966,
    ),
    TurkishCity(
      plateCode: 13,
      id: 'bitlis',
      name: 'Bitlis',
      latitude: 38.4006,
      longitude: 42.1095,
    ),
    TurkishCity(
      plateCode: 14,
      id: 'bolu',
      name: 'Bolu',
      latitude: 40.7392,
      longitude: 31.6089,
    ),
    TurkishCity(
      plateCode: 15,
      id: 'burdur',
      name: 'Burdur',
      latitude: 37.7203,
      longitude: 30.2908,
    ),
    TurkishCity(
      plateCode: 16,
      id: 'bursa',
      name: 'Bursa',
      latitude: 40.1885,
      longitude: 29.0610,
    ),
    TurkishCity(
      plateCode: 17,
      id: 'canakkale',
      name: 'Çanakkale',
      latitude: 40.1553,
      longitude: 26.4142,
    ),
    TurkishCity(
      plateCode: 18,
      id: 'cankiri',
      name: 'Çankırı',
      latitude: 40.6013,
      longitude: 33.6134,
    ),
    TurkishCity(
      plateCode: 19,
      id: 'corum',
      name: 'Çorum',
      latitude: 40.5506,
      longitude: 34.9556,
    ),
    TurkishCity(
      plateCode: 20,
      id: 'denizli',
      name: 'Denizli',
      latitude: 37.7765,
      longitude: 29.0864,
    ),
    TurkishCity(
      plateCode: 21,
      id: 'diyarbakir',
      name: 'Diyarbakır',
      latitude: 37.9144,
      longitude: 40.2306,
    ),
    TurkishCity(
      plateCode: 22,
      id: 'edirne',
      name: 'Edirne',
      latitude: 41.6771,
      longitude: 26.5557,
    ),
    TurkishCity(
      plateCode: 23,
      id: 'elazig',
      name: 'Elazığ',
      latitude: 38.6810,
      longitude: 39.2264,
    ),
    TurkishCity(
      plateCode: 24,
      id: 'erzincan',
      name: 'Erzincan',
      latitude: 39.7500,
      longitude: 39.5000,
    ),
    TurkishCity(
      plateCode: 25,
      id: 'erzurum',
      name: 'Erzurum',
      latitude: 39.9055,
      longitude: 41.2658,
    ),
    TurkishCity(
      plateCode: 26,
      id: 'eskisehir',
      name: 'Eskişehir',
      latitude: 39.7767,
      longitude: 30.5206,
    ),
    TurkishCity(
      plateCode: 27,
      id: 'gaziantep',
      name: 'Gaziantep',
      latitude: 37.0662,
      longitude: 37.3833,
    ),
    TurkishCity(
      plateCode: 28,
      id: 'giresun',
      name: 'Giresun',
      latitude: 40.9128,
      longitude: 38.3895,
    ),
    TurkishCity(
      plateCode: 29,
      id: 'gumushane',
      name: 'Gümüşhane',
      latitude: 40.4603,
      longitude: 39.4814,
    ),
    TurkishCity(
      plateCode: 30,
      id: 'hakkari',
      name: 'Hakkâri',
      latitude: 37.5833,
      longitude: 43.7333,
    ),
    TurkishCity(
      plateCode: 31,
      id: 'hatay',
      name: 'Hatay',
      latitude: 36.2021,
      longitude: 36.1606,
    ),
    TurkishCity(
      plateCode: 32,
      id: 'isparta',
      name: 'Isparta',
      latitude: 37.7648,
      longitude: 30.5566,
    ),
    TurkishCity(
      plateCode: 33,
      id: 'mersin',
      name: 'Mersin',
      latitude: 36.8121,
      longitude: 34.6415,
    ),
    TurkishCity(
      plateCode: 34,
      id: 'istanbul',
      name: 'İstanbul',
      latitude: 41.0082,
      longitude: 28.9784,
    ),
    TurkishCity(
      plateCode: 35,
      id: 'izmir',
      name: 'İzmir',
      latitude: 38.4237,
      longitude: 27.1428,
    ),
    TurkishCity(
      plateCode: 36,
      id: 'kars',
      name: 'Kars',
      latitude: 40.6013,
      longitude: 43.0975,
    ),
    TurkishCity(
      plateCode: 37,
      id: 'kastamonu',
      name: 'Kastamonu',
      latitude: 41.3887,
      longitude: 33.7827,
    ),
    TurkishCity(
      plateCode: 38,
      id: 'kayseri',
      name: 'Kayseri',
      latitude: 38.7312,
      longitude: 35.4787,
    ),
    TurkishCity(
      plateCode: 39,
      id: 'kirklareli',
      name: 'Kırklareli',
      latitude: 41.7333,
      longitude: 27.2167,
    ),
    TurkishCity(
      plateCode: 40,
      id: 'kirsehir',
      name: 'Kırşehir',
      latitude: 39.1425,
      longitude: 34.1709,
    ),
    TurkishCity(
      plateCode: 41,
      id: 'kocaeli',
      name: 'Kocaeli',
      latitude: 40.8533,
      longitude: 29.8815,
    ),
    TurkishCity(
      plateCode: 42,
      id: 'konya',
      name: 'Konya',
      latitude: 37.8746,
      longitude: 32.4932,
    ),
    TurkishCity(
      plateCode: 43,
      id: 'kutahya',
      name: 'Kütahya',
      latitude: 39.4167,
      longitude: 29.9833,
    ),
    TurkishCity(
      plateCode: 44,
      id: 'malatya',
      name: 'Malatya',
      latitude: 38.3552,
      longitude: 38.3095,
    ),
    TurkishCity(
      plateCode: 45,
      id: 'manisa',
      name: 'Manisa',
      latitude: 38.6191,
      longitude: 27.4289,
    ),
    TurkishCity(
      plateCode: 46,
      id: 'kahramanmaras',
      name: 'Kahramanmaraş',
      latitude: 37.5858,
      longitude: 36.9371,
    ),
    TurkishCity(
      plateCode: 47,
      id: 'mardin',
      name: 'Mardin',
      latitude: 37.3212,
      longitude: 40.7245,
    ),
    TurkishCity(
      plateCode: 48,
      id: 'mugla',
      name: 'Muğla',
      latitude: 37.2153,
      longitude: 28.3636,
    ),
    TurkishCity(
      plateCode: 49,
      id: 'mus',
      name: 'Muş',
      latitude: 38.7432,
      longitude: 41.5064,
    ),
    TurkishCity(
      plateCode: 50,
      id: 'nevsehir',
      name: 'Nevşehir',
      latitude: 38.6244,
      longitude: 34.7239,
    ),
    TurkishCity(
      plateCode: 51,
      id: 'nigde',
      name: 'Niğde',
      latitude: 37.9667,
      longitude: 34.6833,
    ),
    TurkishCity(
      plateCode: 52,
      id: 'ordu',
      name: 'Ordu',
      latitude: 40.9839,
      longitude: 37.8764,
    ),
    TurkishCity(
      plateCode: 53,
      id: 'rize',
      name: 'Rize',
      latitude: 41.0201,
      longitude: 40.5234,
    ),
    TurkishCity(
      plateCode: 54,
      id: 'sakarya',
      name: 'Sakarya',
      latitude: 40.7569,
      longitude: 30.3783,
    ),
    TurkishCity(
      plateCode: 55,
      id: 'samsun',
      name: 'Samsun',
      latitude: 41.2867,
      longitude: 36.3300,
    ),
    TurkishCity(
      plateCode: 56,
      id: 'siirt',
      name: 'Siirt',
      latitude: 37.9333,
      longitude: 41.9500,
    ),
    TurkishCity(
      plateCode: 57,
      id: 'sinop',
      name: 'Sinop',
      latitude: 42.0231,
      longitude: 35.1531,
    ),
    TurkishCity(
      plateCode: 58,
      id: 'sivas',
      name: 'Sivas',
      latitude: 39.7477,
      longitude: 37.0179,
    ),
    TurkishCity(
      plateCode: 59,
      id: 'tekirdag',
      name: 'Tekirdağ',
      latitude: 40.9833,
      longitude: 27.5167,
    ),
    TurkishCity(
      plateCode: 60,
      id: 'tokat',
      name: 'Tokat',
      latitude: 40.3167,
      longitude: 36.5500,
    ),
    TurkishCity(
      plateCode: 61,
      id: 'trabzon',
      name: 'Trabzon',
      latitude: 41.0027,
      longitude: 39.7168,
    ),
    TurkishCity(
      plateCode: 62,
      id: 'tunceli',
      name: 'Tunceli',
      latitude: 39.1079,
      longitude: 39.5401,
    ),
    TurkishCity(
      plateCode: 63,
      id: 'sanliurfa',
      name: 'Şanlıurfa',
      latitude: 37.1591,
      longitude: 38.7969,
    ),
    TurkishCity(
      plateCode: 64,
      id: 'usak',
      name: 'Uşak',
      latitude: 38.6823,
      longitude: 29.4082,
    ),
    TurkishCity(
      plateCode: 65,
      id: 'van',
      name: 'Van',
      latitude: 38.4891,
      longitude: 43.4089,
    ),
    TurkishCity(
      plateCode: 66,
      id: 'yozgat',
      name: 'Yozgat',
      latitude: 39.8181,
      longitude: 34.8147,
    ),
    TurkishCity(
      plateCode: 67,
      id: 'zonguldak',
      name: 'Zonguldak',
      latitude: 41.4564,
      longitude: 31.7987,
    ),
    TurkishCity(
      plateCode: 68,
      id: 'aksaray',
      name: 'Aksaray',
      latitude: 38.3687,
      longitude: 34.0370,
    ),
    TurkishCity(
      plateCode: 69,
      id: 'bayburt',
      name: 'Bayburt',
      latitude: 40.2552,
      longitude: 40.2249,
    ),
    TurkishCity(
      plateCode: 70,
      id: 'karaman',
      name: 'Karaman',
      latitude: 37.1759,
      longitude: 33.2287,
    ),
    TurkishCity(
      plateCode: 71,
      id: 'kirikkale',
      name: 'Kırıkkale',
      latitude: 39.8468,
      longitude: 33.5153,
    ),
    TurkishCity(
      plateCode: 72,
      id: 'batman',
      name: 'Batman',
      latitude: 37.8812,
      longitude: 41.1351,
    ),
    TurkishCity(
      plateCode: 73,
      id: 'sirnak',
      name: 'Şırnak',
      latitude: 37.5164,
      longitude: 42.4611,
    ),
    TurkishCity(
      plateCode: 74,
      id: 'bartin',
      name: 'Bartın',
      latitude: 41.6344,
      longitude: 32.3375,
    ),
    TurkishCity(
      plateCode: 75,
      id: 'ardahan',
      name: 'Ardahan',
      latitude: 41.1105,
      longitude: 42.7022,
    ),
    TurkishCity(
      plateCode: 76,
      id: 'igdir',
      name: 'Iğdır',
      latitude: 39.9167,
      longitude: 44.0333,
    ),
    TurkishCity(
      plateCode: 77,
      id: 'yalova',
      name: 'Yalova',
      latitude: 40.6500,
      longitude: 29.2667,
    ),
    TurkishCity(
      plateCode: 78,
      id: 'karabuk',
      name: 'Karabük',
      latitude: 41.2061,
      longitude: 32.6204,
    ),
    TurkishCity(
      plateCode: 79,
      id: 'kilis',
      name: 'Kilis',
      latitude: 36.7184,
      longitude: 37.1212,
    ),
    TurkishCity(
      plateCode: 80,
      id: 'osmaniye',
      name: 'Osmaniye',
      latitude: 37.0742,
      longitude: 36.2464,
    ),
    TurkishCity(
      plateCode: 81,
      id: 'duzce',
      name: 'Düzce',
      latitude: 40.8438,
      longitude: 31.1565,
    ),
  ];

  static List<TurkishCity> get majorCities => allProvinces;

  static const List<String> _pinnedIds = ['istanbul', 'ankara', 'izmir'];

  static TurkishCity byId(String? id) {
    for (final city in allProvinces) {
      if (city.id == id) return city;
    }
    return allProvinces.firstWhere((c) => c.id == 'istanbul');
  }

  static List<TurkishCity> search(String rawQuery) {
    final q = _foldTurkish(rawQuery.trim());
    if (q.isEmpty) {
      final pinned = _pinnedIds.map(byId).toList();
      final rest = allProvinces
          .where((c) => !_pinnedIds.contains(c.id))
          .toList()
        ..sort((a, b) => a.plateCode.compareTo(b.plateCode));
      return [...pinned, ...rest];
    }

    return allProvinces.where((city) {
      return _foldTurkish(city.name).contains(q) ||
          city.id.contains(q) ||
          city.plateLabel.contains(q) ||
          '${city.plateCode}' == q;
    }).toList(growable: false);
  }

  static String _foldTurkish(String input) {
    return input
        .replaceAll('İ', 'i')
        .replaceAll('I', 'i')
        .replaceAll('ı', 'i')
        .toLowerCase()
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ş', 's')
        .replaceAll('ö', 'o')
        .replaceAll('ç', 'c')
        .replaceAll('â', 'a')
        .replaceAll('î', 'i')
        .replaceAll('û', 'u');
  }
}

class DailyPrayerTimes {
  final DateTime date;
  final TurkishCity city;
  final DateTime imsak;
  final DateTime gunes;
  final DateTime ogle;
  final DateTime ikindi;
  final DateTime aksam;
  final DateTime yatsi;

  const DailyPrayerTimes({
    required this.date,
    required this.city,
    required this.imsak,
    required this.gunes,
    required this.ogle,
    required this.ikindi,
    required this.aksam,
    required this.yatsi,
  });

  List<({String label, DateTime time})> get entries => [
        (label: 'İmsak', time: imsak),
        (label: 'Güneş', time: gunes),
        (label: 'Öğle', time: ogle),
        (label: 'İkindi', time: ikindi),
        (label: 'Akşam', time: aksam),
        (label: 'Yatsı', time: yatsi),
      ];

  ({String label, DateTime time})? nextPrayerAfter(DateTime now) {
    for (final entry in entries) {
      if (entry.time.isAfter(now)) return entry;
    }
    return null;
  }

  static String formatHm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
