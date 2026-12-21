import 'package:intl/intl.dart';

const int heatmapWeeks = 16;
const int heatmapRows = 7;

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

String heatmapDateKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

({DateTime start, int weeks}) heatmapWindow(DateTime today) {
  final day = _day(today);
  final monday = DateTime(day.year, day.month, day.day - (day.weekday - 1));
  return (
    start: DateTime(
      monday.year,
      monday.month,
      monday.day - 7 * (heatmapWeeks - 1),
    ),
    weeks: heatmapWeeks,
  );
}

DateTime heatmapDateOf(DateTime start, int col, int row) =>
    DateTime(start.year, start.month, start.day + col * 7 + row);

int heatmapLevel(double amount, double average) {
  if (average <= 0 || amount <= 0) return 0;
  final ratio = amount / average;
  if (ratio < 0.5) return 1;
  if (ratio < 1) return 2;
  if (ratio <= 2) return 3;
  return 4;
}

double heatmapAverage(
  Map<String, double> daily,
  DateTime start,
  DateTime today,
) {
  final fromKey = heatmapDateKey(_day(start));
  final toKey = heatmapDateKey(_day(today));
  var total = 0.0;
  var spendDays = 0;
  daily.forEach((key, value) {
    if (value > 0 && key.compareTo(fromKey) >= 0 && key.compareTo(toKey) <= 0) {
      total += value;
      spendDays++;
    }
  });
  return spendDays == 0 ? 0 : total / spendDays;
}

double? heatmapMultiple(double amount, double average) {
  if (average <= 0) return null;
  return (amount / average * 10).round() / 10;
}

({int col, int row})? heatmapCellAt(
  double x,
  double y, {
  required double cell,
  required double gap,
  required double left,
  required double top,
  int weeks = heatmapWeeks,
}) {
  final pitch = cell + gap;
  final dx = x - left;
  final dy = y - top;
  if (dx < 0 || dy < 0) return null;
  final col = (dx / pitch).floor();
  final row = (dy / pitch).floor();
  if (col >= weeks || row >= heatmapRows) return null;
  return (col: col, row: row);
}

Map<int, String> heatmapMonthLabels(
  DateTime start, {
  int weeks = heatmapWeeks,
}) {
  final fmt = DateFormat('MMM');
  final labels = <int, String>{};
  var current = DateTime(start.year, start.month, start.day + 3);
  labels[0] = fmt.format(current);
  var currentMonth = current.month;
  for (var col = 1; col < weeks; col++) {
    for (var row = 0; row < heatmapRows; row++) {
      final date = heatmapDateOf(start, col, row);
      if (date.day == 1 && date.month != currentMonth) {
        labels[col] = fmt.format(date);
        currentMonth = date.month;
        break;
      }
    }
  }
  if (labels.length > 1 && labels.keys.toList()[1] < 2) labels.remove(0);
  return labels;
}
