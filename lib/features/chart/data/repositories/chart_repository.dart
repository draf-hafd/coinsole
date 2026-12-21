import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/features/chart/data/datasources/chart_dao.dart';
import 'package:coinsole/features/chart/domain/models/account_expense.dart';
import 'package:coinsole/features/chart/domain/models/category_expense.dart';
import 'package:coinsole/features/chart/domain/models/chart_data.dart';

class ChartRepository {
  ChartRepository(this._dao);

  final ChartDao _dao;

  Future<ChartData> getChart({String? filter, int? salaryPeriodId}) =>
      _dao.getChart(filter: filter, salaryPeriodId: salaryPeriodId);

  Future<List<AccountExpense>> getExpenseByAccount({
    String? filter,
    int? salaryPeriodId,
  }) =>
      _dao.getExpenseByAccount(filter: filter, salaryPeriodId: salaryPeriodId);

  Future<List<CategoryExpense>> getExpenseByCategory({
    String? filter,
    int? salaryPeriodId,
  }) =>
      _dao.getExpenseByCategory(filter: filter, salaryPeriodId: salaryPeriodId);
}

final chartRepositoryProvider = Provider<ChartRepository>(
  (ref) => ChartRepository(ref.watch(chartDaoProvider)),
);
