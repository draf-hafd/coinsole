import 'dart:math' as math;

import 'package:coinsole/features/chart/domain/models/chart_data.dart';

typedef ChartSaveLabel = ({String text, bool positive});

ChartSaveLabel? chartSaveLabel(double income, double expense) {
  if (income <= 0) return null;
  final net = income - expense;
  if (net < 0) return (text: 'overspent', positive: false);
  return (text: '${(net / income * 100).round()}% saved', positive: true);
}

const _niceSteps = [1.0, 2.0, 4.0, 5.0, 10.0];

List<double> chartAxisTicks(double maxValue) {
  final raw = maxValue <= 0 ? 100000.0 : maxValue / 3;
  final exp = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  final mantissa = raw / exp;
  final step =
      _niceSteps.firstWhere((s) => s >= mantissa - 1e-9, orElse: () => 10) *
      exp;
  return [0, step, step * 2, step * 3];
}

int chartLabelEvery(int count, double plotWidth, double labelWidth) {
  if (count <= 0 || plotWidth <= 0) return 1;
  return math.max(1, (count * labelWidth / plotWidth).ceil());
}

int? chartBucketAt(double x, double plotLeft, double plotWidth, int count) {
  if (count <= 0 || plotWidth <= 0) return null;
  final dx = x - plotLeft;
  if (dx < 0 || dx > plotWidth) return null;
  return math.min(count - 1, (dx / (plotWidth / count)).floor());
}

int chartInitialBucket(List<ChartBucketRange> ranges, DateTime today) {
  if (ranges.isEmpty) return 0;
  final day = DateTime(today.year, today.month, today.day);
  for (var i = 0; i < ranges.length; i++) {
    if (!day.isBefore(ranges[i].start) && !day.isAfter(ranges[i].end)) {
      return i;
    }
  }
  return ranges.length - 1;
}
