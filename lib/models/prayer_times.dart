class TurkishCity {
  final String id;
  final String name;
  final double latitude;
  final double longitude;

  const TurkishCity({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  static const List<TurkishCity> majorCities = [
    TurkishCity(
        id: 'istanbul',
        name: 'İstanbul',
        latitude: 41.0082,
        longitude: 28.9784),
    TurkishCity(
        id: 'ankara', name: 'Ankara', latitude: 39.9334, longitude: 32.8597),
    TurkishCity(
        id: 'izmir', name: 'İzmir', latitude: 38.4237, longitude: 27.1428),
    TurkishCity(
        id: 'bursa', name: 'Bursa', latitude: 40.1885, longitude: 29.0610),
    TurkishCity(
        id: 'antalya', name: 'Antalya', latitude: 36.8969, longitude: 30.7133),
    TurkishCity(
        id: 'adana', name: 'Adana', latitude: 37.0000, longitude: 35.3213),
    TurkishCity(
        id: 'konya', name: 'Konya', latitude: 37.8746, longitude: 32.4932),
    TurkishCity(
        id: 'gaziantep',
        name: 'Gaziantep',
        latitude: 37.0662,
        longitude: 37.3833),
    TurkishCity(
        id: 'sanliurfa',
        name: 'Şanlıurfa',
        latitude: 37.1591,
        longitude: 38.7969),
    TurkishCity(
        id: 'kocaeli', name: 'Kocaeli', latitude: 40.8533, longitude: 29.8815),
    TurkishCity(
        id: 'mersin', name: 'Mersin', latitude: 36.8121, longitude: 34.6415),
    TurkishCity(
        id: 'diyarbakir',
        name: 'Diyarbakır',
        latitude: 37.9144,
        longitude: 40.2306),
    TurkishCity(
        id: 'hatay', name: 'Hatay', latitude: 36.2021, longitude: 36.1606),
    TurkishCity(
        id: 'manisa', name: 'Manisa', latitude: 38.6191, longitude: 27.4289),
    TurkishCity(
        id: 'kayseri', name: 'Kayseri', latitude: 38.7312, longitude: 35.4787),
    TurkishCity(
        id: 'samsun', name: 'Samsun', latitude: 41.2867, longitude: 36.3300),
    TurkishCity(
        id: 'balikesir',
        name: 'Balıkesir',
        latitude: 39.6484,
        longitude: 27.8826),
    TurkishCity(
        id: 'kahramanmaras',
        name: 'Kahramanmaraş',
        latitude: 37.5858,
        longitude: 36.9371),
    TurkishCity(id: 'van', name: 'Van', latitude: 38.4891, longitude: 43.4089),
    TurkishCity(
        id: 'eskisehir',
        name: 'Eskişehir',
        latitude: 39.7767,
        longitude: 30.5206),
    TurkishCity(
        id: 'denizli', name: 'Denizli', latitude: 37.7765, longitude: 29.0864),
    TurkishCity(
        id: 'trabzon', name: 'Trabzon', latitude: 41.0027, longitude: 39.7168),
    TurkishCity(
        id: 'erzurum', name: 'Erzurum', latitude: 39.9055, longitude: 41.2658),
    TurkishCity(
        id: 'malatya', name: 'Malatya', latitude: 38.3552, longitude: 38.3095),
  ];

  static TurkishCity byId(String? id) {
    for (final city in majorCities) {
      if (city.id == id) return city;
    }
    return majorCities.first;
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
