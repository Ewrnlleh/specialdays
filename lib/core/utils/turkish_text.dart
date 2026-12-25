const Map<String, String> _plainLetters = {
  'ğ': 'g',
  'ü': 'u',
  'ş': 's',
  'ö': 'o',
  'ç': 'c',
  'â': 'a',
  'î': 'i',
  'û': 'u',
};

/// Lower-cases [input] and drops Turkish diacritics, so that "YILBAŞI",
/// "Yılbaşı" and "yilbasi" all compare equal.
String foldTurkish(String input) {
  // Dart lower-cases "I" to "i" and "İ" to "i" plus a combining dot, so every
  // form of the letter is settled before the rest.
  return input
      .replaceAll(RegExp('[İIı]'), 'i')
      .toLowerCase()
      .replaceAllMapped(RegExp('[ğüşöçâîû]'), (m) => _plainLetters[m[0]]!);
}

/// "A", "A ve B", "A, B ve C"
String joinWithAnd(List<String> items) => items.length < 2
    ? items.join()
    : '${items.take(items.length - 1).join(', ')} ve ${items.last}';

/// Keeps "Mescid-i" and "Kur’an-ı" in one piece at the end of a line, with a
/// hyphen after which no line breaks.
String keepSuffixes(String text) => text.replaceAll(
      RegExp(r'(?<=\p{L})-(?=(?:[iıuü]|[uü]l)(?!\p{L}))', unicode: true),
      '\u2011',
    );
