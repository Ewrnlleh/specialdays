import '../../models/special_day.dart';
import 'date_formatter.dart';

class LeaveOpportunity {
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final double requiredLeaveDays;
  final double totalVacationDays;
  final String explanation;

  const LeaveOpportunity({
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.requiredLeaveDays,
    required this.totalVacationDays,
    required this.explanation,
  });

  String get dateRangeLabel =>
      '${startDate.day} ${TurkishDateFormatter.shortMonthName(startDate.month)} – '
      '${endDate.day} ${TurkishDateFormatter.shortMonthName(endDate.month)} ${endDate.year}';

  String get leaveBadge => _fmtDays(requiredLeaveDays, 'Gün İzin');
  String get vacationBadge => _fmtDays(totalVacationDays, 'Gün Tatil');

  static String _fmtDays(double val, String suffix) {
    final text =
        val == val.roundToDouble() ? '${val.toInt()}' : val.toStringAsFixed(1);
    return '$text $suffix';
  }
}

/// Analyzes official holidays in a calendar year to find contiguous multi-day
/// vacation blocks achievable with 0 to 2.5 days of annual leave.
class LeavePlanner {
  static List<LeaveOpportunity> buildOpportunitiesForYear({
    required List<SpecialDay> allDays,
    required int year,
  }) {
    final officialByDate = <DateTime, SpecialDay>{};
    for (final day in allDays) {
      if (day.date.year == year && day.isOfficialHoliday) {
        final key = day.normalizedDate;
        final existing = officialByDate[key];
        if (existing == null ||
            day.holidayDuration.dayCount > existing.holidayDuration.dayCount) {
          officialByDate[key] = day;
        }
      }
    }

    if (officialByDate.isEmpty) return const [];

    // Group official holidays that are within 4 days of each other into clusters
    final sortedDates = officialByDate.keys.toList()..sort();
    final clusters = <List<DateTime>>[];
    for (final d in sortedDates) {
      if (clusters.isEmpty ||
          TurkishDateFormatter.daysBetween(clusters.last.last, d) > 4) {
        clusters.add([d]);
      } else {
        clusters.last.add(d);
      }
    }

    final results = <LeaveOpportunity>[];

    for (final cluster in clusters) {
      DateTime blockStart = cluster.first;
      DateTime blockEnd = cluster.last;

      // Expand backward if cluster starts on Tuesday (bridge Monday) or Monday (attach weekend)
      if (blockStart.weekday == DateTime.tuesday) {
        blockStart = blockStart.subtract(const Duration(days: 3)); // Saturday
      } else if (blockStart.weekday == DateTime.monday) {
        blockStart = blockStart.subtract(const Duration(days: 2)); // Saturday
      } else if (blockStart.weekday == DateTime.wednesday &&
          officialByDate[blockStart]?.holidayDuration ==
              HolidayDuration.halfDay) {
        // e.g., Wednesday half-day Arefe + Thursday holiday -> bridge Friday into weekend
      } else if (blockStart.weekday == DateTime.sunday) {
        blockStart = blockStart.subtract(const Duration(days: 1)); // Saturday
      }

      // Expand forward if cluster ends on Thursday (bridge Friday) or Friday (attach weekend)
      if (blockEnd.weekday == DateTime.thursday) {
        blockEnd = blockEnd.add(const Duration(days: 3)); // Sunday
      } else if (blockEnd.weekday == DateTime.friday) {
        blockEnd = blockEnd.add(const Duration(days: 2)); // Sunday
      } else if (blockEnd.weekday == DateTime.saturday) {
        blockEnd = blockEnd.add(const Duration(days: 1)); // Sunday
      }

      final totalSpanDays =
          TurkishDateFormatter.daysBetween(blockStart, blockEnd) + 1;
      if (totalSpanDays < 3) continue;

      double leaveNeeded = 0;
      double effectiveVacation = 0;

      for (int i = 0; i < totalSpanDays; i++) {
        final d = DateTime(
          blockStart.year,
          blockStart.month,
          blockStart.day + i,
        );
        final isWeekend = d.weekday >= DateTime.saturday;
        final holiday = officialByDate[d];

        if (isWeekend) {
          effectiveVacation += 1.0;
        } else if (holiday != null) {
          if (holiday.holidayDuration == HolidayDuration.fullDay) {
            effectiveVacation += 1.0;
          } else if (holiday.holidayDuration == HolidayDuration.halfDay) {
            // If half-day is inside a bridged block, taking 0.5 day morning leave makes it a full day;
            // if it's the first day of the block, it starts at 13:00 (0.5 vacation, 0 leave).
            if (i == 0) {
              effectiveVacation += 0.5;
            } else {
              leaveNeeded += 0.5;
              effectiveVacation += 1.0;
            }
          }
        } else {
          leaveNeeded += 1.0;
          effectiveVacation += 1.0;
        }
      }

      if (leaveNeeded > 2.5) continue;

      // Pick representative title from first full-day holiday in cluster
      SpecialDay primaryDay = officialByDate[cluster.first]!;
      for (final d in cluster) {
        final candidate = officialByDate[d]!;
        if (candidate.holidayDuration == HolidayDuration.fullDay) {
          primaryDay = candidate;
          break;
        }
      }

      final cleanTitle = primaryDay.title.replaceAll(' (1. Gün)', '').trim();
      final explanation = leaveNeeded == 0
          ? 'Ek yıllık izin kullanmadan hafta sonu birleşimiyle kesintisiz tatil.'
          : '${LeaveOpportunity._fmtDays(leaveNeeded, 'gün yıllık izin')} kullanarak toplam '
              '${LeaveOpportunity._fmtDays(effectiveVacation, 'gün blok tatil')} elde edilebilir.';

      results.add(
        LeaveOpportunity(
          title: cleanTitle,
          startDate: blockStart,
          endDate: blockEnd,
          requiredLeaveDays: leaveNeeded,
          totalVacationDays: effectiveVacation,
          explanation: explanation,
        ),
      );
    }

    return results;
  }
}
