import 'package:flutter_test/flutter_test.dart';
import 'package:specialdays/core/utils/date_formatter.dart';
import 'package:specialdays/core/utils/leave_planner.dart';
import 'package:specialdays/models/special_day.dart';

import 'support/catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<SpecialDay> days;
  setUpAll(() async => days = await loadTurkishCatalog());

  String date(DateTime d) => '${d.day}.${d.month}';

  /// "first day-last day: leave->days off [leave dates]"
  List<String> plan(int year) => [
        for (final o in LeavePlanner.buildOpportunitiesForYear(
            allDays: days, year: year))
          '${date(o.startDate)}-${date(o.endDate)}: '
              '${o.requiredLeaveDays}->${o.totalVacationDays} '
              '[${o.leaveDates.map(date).join(' ')}]',
      ];

  // Worked out by hand from a wall calendar, not by the code under test.
  test('plans 2027', () {
    expect(
      plan(2027),
      equals([
        '1.1-3.1: 0.0->3.0 []',
        '6.3-14.3: 1.5->9.0 [8.3 12.3]',
        '23.4-25.4: 0.0->3.0 []',
        '15.5-23.5: 2.0->9.0 [20.5 21.5]',
        '15.7-18.7: 1.0->4.0 [16.7]',
        '28.8-30.8: 0.0->3.0 []',
        '28.10-31.10: 0.0->3.5 []',
      ]),
    );
  });

  test('plans 2026', () {
    expect(
      plan(2026),
      equals([
        '1.1-4.1: 1.0->4.0 [2.1]',
        '19.3-22.3: 0.0->3.5 []',
        '23.4-26.4: 1.0->4.0 [24.4]',
        '1.5-3.5: 0.0->3.0 []',
        '16.5-19.5: 1.0->4.0 [18.5]',
        '23.5-31.5: 1.5->9.0 [25.5 26.5]',
        '15.7-19.7: 2.0->5.0 [16.7 17.7]',
        '28.10-1.11: 1.0->4.5 [30.10]',
      ]),
    );
  });

  test('plans 2025', () {
    expect(
      plan(2025),
      equals([
        '1.1-5.1: 2.0->5.0 [2.1 3.1]',
        '29.3-1.4: 0.0->4.0 []',
        '23.4-27.4: 2.0->5.0 [24.4 25.4]',
        '1.5-4.5: 1.0->4.0 [2.5]',
        '17.5-19.5: 0.0->3.0 []',
        '5.6-9.6: 0.0->4.5 []',
        '12.7-15.7: 1.0->4.0 [14.7]',
        '25.10-29.10: 1.5->5.0 [27.10 28.10]',
      ]),
    );
  });

  test('joins 1 May and Kurban Bayramı in 2028 and names both', () {
    final joined = LeavePlanner.buildOpportunitiesForYear(
      allDays: days,
      year: 2028,
    ).firstWhere((o) => o.startDate == DateTime(2028, 4, 29));

    expect(joined.endDate, equals(DateTime(2028, 5, 8)));
    expect(joined.requiredLeaveDays, equals(2.5));
    expect(joined.totalVacationDays, equals(10));
    expect(joined.title, equals('1 Mayıs ve Kurban Bayramı'));
  });

  test('gives each plan the short names of its holidays', () {
    final titles = LeavePlanner.buildOpportunitiesForYear(
      allDays: days,
      year: 2027,
    ).map((o) => o.title);

    expect(
      titles,
      equals([
        'Yılbaşı',
        'Ramazan Bayramı',
        '23 Nisan',
        'Kurban Bayramı ve 19 Mayıs',
        '15 Temmuz',
        '30 Ağustos',
        '29 Ekim',
      ]),
    );
  });

  test('says what each day of a plan is', () {
    final ramazan = LeavePlanner.buildOpportunitiesForYear(
      allDays: days,
      year: 2027,
    )[1];

    expect(
      ramazan.days.map((d) => (d.date.day, d.kind)),
      equals([
        (6, PlanDayKind.weekend),
        (7, PlanDayKind.weekend),
        (8, PlanDayKind.halfLeave),
        (9, PlanDayKind.holiday),
        (10, PlanDayKind.holiday),
        (11, PlanDayKind.holiday),
        (12, PlanDayKind.leave),
        (13, PlanDayKind.weekend),
        (14, PlanDayKind.weekend),
      ]),
    );
  });

  test('puts a plan into words', () {
    List<(String, String, String)> words(int year) => [
          for (final o in LeavePlanner.buildOpportunitiesForYear(
            allDays: days,
            year: year,
          ))
            (o.headline, o.dateRange, o.leaveDatesLabel),
        ];

    expect(
      words(2027),
      containsAllInOrder([
        ('İzinsiz 3 gün', '1–3 Ocak', ''),
        ('1,5 gün izinle 9 gün', '6–14 Mart', '8 Mart sabahı ve 12 Mart'),
        ('2 gün izinle 9 gün', '15–23 Mayıs', '20 ve 21 Mayıs'),
        ('1 gün izinle 4 gün', '15–18 Temmuz', '16 Temmuz'),
        ('İzinsiz 3,5 gün', '28–31 Ekim', ''),
      ]),
    );
    expect(words(2026).last.$2, equals('28 Ekim – 1 Kasım'));
    expect(
      words(2028),
      contains(
        (
          '2,5 gün izinle 10 gün',
          '29 Nisan – 8 Mayıs',
          '2 Mayıs, 3 Mayıs ve 4 Mayıs sabahı',
        ),
      ),
    );
  });

  test('finds the plan around a date, also around its bridge days', () {
    LeaveOpportunity? around(DateTime date) =>
        LeavePlanner.opportunityAround(allDays: days, date: date);

    expect(around(DateTime(2027, 5, 18))?.totalVacationDays, equals(9));
    expect(around(DateTime(2027, 5, 20))?.totalVacationDays, equals(9));
    expect(around(DateTime(2027, 5, 25)), isNull);
  });

  group('official days off in a year', () {
    // 19 Mayıs 2027 is also the fourth day of Kurban Bayramı.
    const totals = {2025: 15.5, 2026: 15.5, 2027: 14.5, 2028: 15.5};
    for (final MapEntry(key: year, value: total) in totals.entries) {
      test('$year has $total', () {
        expect(LeavePlanner.officialDaysOff(days, year), equals(total));
      });
    }
  });

  test('writes half days the Turkish way', () {
    expect(TurkishDateFormatter.formatDayCount(14.5), equals('14,5'));
    expect(TurkishDateFormatter.formatDayCount(9), equals('9'));
  });
}
