import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';

DateTime _day(DateTime date) => DateTime.utc(date.year, date.month, date.day);

/// Apakah rentang [p] (inklusif) memuat tanggal [today] (tanpa jam).
bool periodCovers(SalaryPeriodModel p, DateTime today) {
  final start = _day(DateTime.parse(p.startDate));
  final end = _day(DateTime.parse(p.endDate));
  final day = _day(today);
  return !day.isBefore(start) && !day.isAfter(end);
}

/// Periode aktif untuk [today]: yang rentangnya memuat [today]; bila beberapa
/// periode memuatnya, yang tanggal mulainya paling akhir (tidak bergantung
/// urutan input).
SalaryPeriodModel? activePeriodFor(
  List<SalaryPeriodModel> periods,
  DateTime today,
) {
  SalaryPeriodModel? best;
  DateTime? bestStart;
  for (final p in periods) {
    if (!periodCovers(p, today)) continue;
    final start = _day(DateTime.parse(p.startDate));
    if (bestStart == null || start.isAfter(bestStart)) {
      best = p;
      bestStart = start;
    }
  }
  return best;
}

/// Jumlah hari dalam rentang [p] secara inklusif (`end - start + 1`).
int periodLengthDays(SalaryPeriodModel p) {
  final start = _day(DateTime.parse(p.startDate));
  final end = _day(DateTime.parse(p.endDate));
  return end.difference(start).inDays + 1;
}
