import 'package:flutter_test/flutter_test.dart';
import 'package:specialdays/core/utils/turkish_text.dart';

void main() {
  test('folds Turkish letters and case so that spellings compare equal', () {
    expect(foldTurkish('YILBAŞI'), equals('yilbasi'));
    expect(foldTurkish('Yılbaşı'), equals('yilbasi'));
    expect(foldTurkish('İkindi'), equals('ikindi'));
    expect(foldTurkish('Dinî Gün'), equals('dini gun'));
    expect(foldTurkish('ÇĞÖÜŞ çğöüş âîû'), equals('cgous cgous aiu'));
  });

  test('keeps the suffix of a compound on its line', () {
    // U+2011 looks like a hyphen, but no line breaks after it.
    expect(keepSuffixes('Mescid-i Aksa’ya'), equals('Mescid\u2011i Aksa’ya'));
    expect(keepSuffixes('Kur’an-ı Kerim'), equals('Kur’an\u2011ı Kerim'));
    expect(keepSuffixes('Leyle-ül Kadr'), equals('Leyle\u2011ül Kadr'));
    expect(keepSuffixes('gece-gündüz'), equals('gece-gündüz'));
    expect(keepSuffixes('hal-hatır'), equals('hal-hatır'));
  });
}
