import 'dart:convert';
import 'dart:io';

import 'package:specialdays/core/utils/date_formatter.dart';
import 'package:specialdays/core/utils/day_labels.dart';
import 'package:specialdays/models/special_day.dart';

/// Writes the days of the calendar into `web/index.html` as plain text, for
/// search engines and for visitors who are still waiting for the app.
///
/// To be run whenever the data has changed: `dart run tool/update_index.dart`
void main() {
  final page = File('web/index.html');
  final data = File('assets/data/tr_special_days.json');
  page.writeAsStringSync(
    withDays(page.readAsStringSync(), data.readAsStringSync()),
  );
}

const String _start = '<!-- days, written by tool/update_index.dart -->';
const String _end = '<!-- /days -->';

/// [page] with the days in [data] between its two marks.
String withDays(String page, String data) {
  final json = jsonDecode(data) as Map<String, dynamic>;
  final years = (json['supportedYears'] as List<dynamic>).cast<int>();
  final days = SpecialDay.acrossYears(
    (json['days'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(SpecialDay.fromJson),
    years,
  )..sort(SpecialDay.compare);

  return page.replaceRange(
    page.indexOf(_start) + _start.length,
    page.indexOf(_end),
    '\n${[
      for (final year in years)
        _table(year, days.where((day) => day.date.year == year)),
    ].join()}',
  );
}

String _table(int year, Iterable<SpecialDay> days) => '''
<section>
<h2>$year resmî tatilleri ve özel günleri</h2>
<table>
${days.map(_row).join('\n')}
</table>
</section>
''';

String _row(SpecialDay day) {
  final date = day.date;
  final iso = date.toIso8601String().substring(0, 10);
  final text = '${date.day} ${TurkishDateFormatter.monthName(date.month)} '
      '${TurkishDateFormatter.weekdayName(date)}';
  final off = switch (day.holidayDuration) {
    HolidayDuration.fullDay => ' class="off"',
    HolidayDuration.halfDay => ' class="half"',
    HolidayDuration.none => '',
  };
  const escape = HtmlEscape(HtmlEscapeMode.element);
  return '<tr$off><td><time datetime="$iso">$text</time></td>'
      '<td>${escape.convert(day.title)}</td><td>${day.kindLabel}</td></tr>';
}
