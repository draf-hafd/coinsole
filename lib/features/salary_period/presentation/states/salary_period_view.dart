import 'package:intl/intl.dart';
import 'package:coinsole/features/salary_period/domain/active_period.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';

class PeriodYearGroup {
  const PeriodYearGroup({
    required this.year,
    required this.periods,
    required this.allPast,
  });

  final String year;
  final List<SalaryPeriodModel> periods;
  final bool allPast;

  String get expandedLabel {
    final count = periods.length;
    return allPast ? '$year · $count past' : '$year · $count periods';
  }

  String get collapsedCountLabel => '${periods.length} periods';
}

DateTime _day(DateTime date) => DateTime.utc(date.year, date.month, date.day);

/// Menentukan periode aktif untuk [today] lalu mengelompokkan sisa periode
/// per tahun `endDate` (tahun terbaru lebih dulu, di dalam grup urut
/// `startDate` terbaru lebih dulu).
({SalaryPeriodModel? active, List<PeriodYearGroup> groups}) groupPeriods(
  List<SalaryPeriodModel> periods,
  DateTime today,
) {
  final active = activePeriodFor(periods, today);
  final day = _day(today);
  final byYear = <String, List<SalaryPeriodModel>>{};

  for (final p in periods) {
    if (active != null && p.id == active.id) continue;
    final end = _day(DateTime.parse(p.endDate));
    final year = end.year.toString();
    byYear.putIfAbsent(year, () => []).add(p);
  }

  final years = byYear.keys.toList()..sort((a, b) => b.compareTo(a));
  final groups = <PeriodYearGroup>[];

  for (final year in years) {
    final list = byYear[year]!
      ..sort((a, b) {
        final cmp = b.startDate.compareTo(a.startDate);
        return cmp != 0 ? cmp : b.id.compareTo(a.id);
      });
    final allPast = list.every(
      (p) => _day(DateTime.parse(p.endDate)).isBefore(day),
    );
    groups.add(PeriodYearGroup(year: year, periods: list, allPast: allPast));
  }

  return (active: active, groups: groups);
}

/// Tahun yang terbuka secara default saat layar dibuka: tahun berjalan bila
/// ada grupnya, selain itu grup tahun terbaru (atau string kosong bila kosong).
String defaultExpandedYear(List<PeriodYearGroup> groups, DateTime today) {
  if (groups.isEmpty) return '';
  final currentYear = today.year.toString();
  for (final g in groups) {
    if (g.year == currentYear) return currentYear;
  }
  return groups.first.year;
}

final DateFormat _shortDateFormat = DateFormat('d MMM', 'en_US');

/// Format rentang tanggal ringkas dengan en dash (U+2013), mis. `25 Nov – 24 Dec`.
String periodRangeLabel(SalaryPeriodModel p) {
  final start = DateTime.parse(p.startDate);
  final end = DateTime.parse(p.endDate);
  return '${_shortDateFormat.format(start)} \u2013 ${_shortDateFormat.format(end)}';
}
