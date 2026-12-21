typedef ChartBucketRange = ({DateTime start, DateTime end});

class ChartData {
  final List<String> labels;
  final List<String> captions;
  final List<ChartBucketRange> ranges;
  final List<double> income;
  final List<double> expense;

  const ChartData({
    required this.labels,
    required this.income,
    required this.expense,
    this.captions = const [],
    this.ranges = const [],
  });

  bool get isEmpty => labels.isEmpty;

  double get maxValue {
    final values = [...income, ...expense];
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a > b ? a : b);
  }

  double get totalIncome => income.fold(0, (sum, v) => sum + v);

  double get totalExpense => expense.fold(0, (sum, v) => sum + v);

  bool get hasActivity => totalIncome > 0 || totalExpense > 0;

  double get net => totalIncome - totalExpense;
}
