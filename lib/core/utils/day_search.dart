import '../../models/special_day.dart';
import 'date_formatter.dart';
import 'turkish_text.dart';

/// Other words people use for a day, by a piece of its folded title.
const Map<String, List<String>> _otherNames = {
  'yilbasi': ['yeni', 'yil'],
  'arefe': ['arife'],
  'regaib': ['regaip'],
  'berat kandili': ['beraat'],
  'mevlid': ['mevlit', 'mevlut'],
  'ramazan bayrami': ['seker'],
  '1 mayis': ['isci', 'bayrami'],
};

/// The [days] that match every word of [query]: coming days first, then past
/// ones from the latest back. [days] must be in date order.
List<SpecialDay> searchDays(
  Iterable<SpecialDay> days,
  String query, {
  required DateTime today,
}) {
  final tokens = _words(query);
  final start = TurkishDateFormatter.dateOnly(today);
  final coming = <SpecialDay>[];
  final past = <SpecialDay>[];
  for (final day in days) {
    if (!_matches(day, tokens)) continue;
    (day.normalizedDate.isBefore(start) ? past : coming).add(day);
  }
  return [...coming, ...past.reversed];
}

bool _matches(SpecialDay day, List<String> tokens) {
  final title = foldTurkish(day.title);
  final titleWords = _words(day.title);
  final names = {
    ...titleWords.where((word) => !_isDayNumber(word)),
    for (final MapEntry(:key, :value) in _otherNames.entries)
      if (title.contains(key)) ...value,
    ..._words(day.category.label),
    if (day.holidayDuration.isOfficial) ..._words(day.holidayDuration.label),
    '${day.date.year}',
  };

  // A number and a month have to belong together. Otherwise "10 kasım" would
  // also find a November day that is the 10th of a Hijri month, and "2 mayıs"
  // a "Kurban Bayramı (2. Gün)" in May.
  final readings = [
    {...names, ...titleWords},
    {
      ...names,
      '${day.date.day}',
      foldTurkish(TurkishDateFormatter.monthName(day.date.month)),
    },
    if (day.category == DayCategory.religious)
      {...names, ..._words(day.effectiveHijriLabel)},
  ];
  return readings.any((words) => _hasAll(words, tokens));
}

bool _hasAll(Set<String> words, List<String> tokens) =>
    tokens.every((token) => words.any((word) => _fits(word, token)));

/// Day numbers are matched whole: "2" is neither 2027 nor 20-29.
bool _fits(String word, String token) => _isDayNumber(token)
    ? word == token
    : word.startsWith(token) || word.startsWith(_stem(token));

bool _isDayNumber(String word) => word.length < 3 && int.tryParse(word) != null;

/// Drops the plural and the possessive: "tatilleri" becomes "tatil".
String _stem(String token) {
  final stem = token.replaceFirst(RegExp(r'(l[ae]r)?[iu]?$'), '');
  return stem.length < 3 ? token : stem;
}

/// Folded words of [text]; a suffix after an apostrophe ("2027'de") is left
/// out.
List<String> _words(String text) => foldTurkish(text)
    .replaceAll(RegExp(r"['’]\p{L}*", unicode: true), '')
    .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))
    .where((word) => word.isNotEmpty)
    .toList(growable: false);
