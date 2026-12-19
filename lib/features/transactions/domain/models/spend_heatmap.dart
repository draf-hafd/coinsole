class SpendHeatmap {
  const SpendHeatmap({
    required this.start,
    required this.today,
    required this.daily,
    required this.average,
  });

  final DateTime start;
  final DateTime today;
  final Map<String, double> daily;
  final double average;
}
