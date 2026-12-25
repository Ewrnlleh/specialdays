import '../../models/special_day.dart';
import 'greeting_messages.dart';

extension DayLabels on SpecialDay {
  /// The title for narrow places: "Kurban Bayramı 4. gün" instead of
  /// "Kurban Bayramı (4. Gün)".
  String get compactTitle => title.replaceFirstMapped(
        RegExp(r'\((\d)\. Gün\)$'),
        (match) => '${match[1]}.\u00A0gün',
      );

  /// What this day is, in a few words: "Resmî tatil", "Anma günü".
  String get kindLabel {
    if (holidayDuration.isOfficial) return holidayDuration.label;
    if (GreetingHelper.isMemorial(this)) return 'Anma günü';
    return switch (category) {
      DayCategory.cultural => 'Özel gün',
      DayCategory.personal => 'Kişisel gün',
      _ => category.label,
    };
  }
}
