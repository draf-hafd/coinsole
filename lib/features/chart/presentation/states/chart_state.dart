import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/features/chart/application/services/chart_service.dart';
import 'package:coinsole/features/chart/domain/models/account_expense.dart';
import 'package:coinsole/features/chart/domain/models/category_expense.dart';
import 'package:coinsole/features/chart/domain/models/chart_data.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/salary_period/domain/active_period.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';

enum ChartUnit { week, month, year }

enum ChartView { line, bar }

enum ChartBreakdownMode { account, category }

class ChartFilter {
  const ChartFilter({this.unit = ChartUnit.month, this.salaryPeriod});

  final ChartUnit unit;
  final SalaryPeriodModel? salaryPeriod;

  bool get isSalaryPeriod => salaryPeriod != null;

  factory ChartFilter.period(SalaryPeriodModel period) =>
      ChartFilter(salaryPeriod: period);

  @override
  bool operator ==(Object other) =>
      other is ChartFilter &&
      other.unit == unit &&
      other.salaryPeriod?.id == salaryPeriod?.id;

  @override
  int get hashCode => Object.hash(unit, salaryPeriod?.id);
}

ChartFilter _defaultFilter(List<SalaryPeriodModel>? periods, DateTime today) {
  final active = periods == null ? null : activePeriodFor(periods, today);
  return active == null ? const ChartFilter() : ChartFilter.period(active);
}

final chartFilterProvider = StateProvider<ChartFilter>((ref) {
  final today = ref.read(todayProvider);
  final initial = _defaultFilter(
    ref.read(salaryPeriodProvider).valueOrNull,
    today,
  );
  var resolved = ref.read(salaryPeriodProvider).hasValue;
  ref.listen(salaryPeriodProvider, (_, next) {
    if (resolved || !next.hasValue) return;
    resolved = true;
    if (ref.controller.state != initial) return;
    final resolvedFilter = _defaultFilter(next.value, today);
    if (resolvedFilter != initial) ref.controller.state = resolvedFilter;
  });
  return initial;
});

final chartBreakdownModeProvider = StateProvider<ChartBreakdownMode>(
  (ref) => ChartBreakdownMode.account,
);

final chartSelectedBucketProvider = StateProvider<int?>((ref) {
  ref.watch(chartFilterProvider);
  return null;
});

final chartViewProvider = StateProvider<ChartView>((ref) => ChartView.line);

final chartProvider = FutureProvider<ChartData>((ref) {
  ref.watch(transactionsRevisionProvider);
  final filter = ref.watch(chartFilterProvider);
  final service = ref.watch(chartServiceProvider);
  if (filter.salaryPeriod != null) {
    return service.chart(salaryPeriodId: filter.salaryPeriod!.id);
  }
  return service.chart(filter: filter.unit.name);
});

final expenseByAccountProvider = FutureProvider<List<AccountExpense>>((ref) {
  ref.watch(transactionsRevisionProvider);
  final filter = ref.watch(chartFilterProvider);
  final service = ref.watch(chartServiceProvider);
  if (filter.salaryPeriod != null) {
    return service.expenseByAccount(salaryPeriodId: filter.salaryPeriod!.id);
  }
  return service.expenseByAccount(filter: filter.unit.name);
});

final expenseByCategoryProvider = FutureProvider<List<CategoryExpense>>((ref) {
  ref.watch(transactionsRevisionProvider);
  final filter = ref.watch(chartFilterProvider);
  final service = ref.watch(chartServiceProvider);
  if (filter.salaryPeriod != null) {
    return service.expenseByCategory(salaryPeriodId: filter.salaryPeriod!.id);
  }
  return service.expenseByCategory(filter: filter.unit.name);
});
