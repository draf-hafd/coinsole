import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/features/transactions/data/datasources/transaction_dao.dart';
import 'package:coinsole/features/transactions/domain/models/day_totals.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_filter.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';

class TransactionRepository {
  TransactionRepository(this._dao);

  final TransactionDao _dao;

  Future<List<TransactionModel>> getAll(TransactionFilter filter) =>
      _dao.getAll(filter);

  Future<DayTotals> getTotals(TransactionFilter filter) =>
      _dao.getTotals(filter);

  Future<Map<String, double>> getDailyExpense(String start, String end) =>
      _dao.getDailyExpense(start, end);

  Future<Map<String, Set<double>>> amountsByDate(Set<String> dates) =>
      _dao.amountsByDate(dates);

  Future<Map<({String date, String type, double amount}), int>> countsByDate(
    Set<String> dates,
  ) => _dao.countsByDate(dates);

  Future<Map<String, DayTotals>> getDayTotals(List<String> dates) =>
      _dao.getDayTotals(dates);

  Future<TransactionModel> getById(int id) => _dao.getById(id);

  Future<List<double>> frequentAmounts({
    required String type,
    required String since,
  }) => _dao.frequentAmounts(type: type, since: since);

  Future<Map<String, int>> suggestCategoryIds(
    List<({String key, String type})> requests,
  ) => _dao.suggestCategoryIds(requests);

  Future<int?> latestNonTransferAccountId() =>
      _dao.latestNonTransferAccountId();

  Future<List<TransactionModel>> createBatch(List<EntryToSave> entries) =>
      _dao.createBatch(entries);

  Future<TransactionModel> create(TransactionModel transaction) =>
      _dao.create(transaction);

  Future<TransactionModel> update(TransactionModel transaction) =>
      _dao.update(transaction);

  Future<TransactionModel> createTransfer(
    TransactionModel transfer, {
    double fee = 0,
  }) => _dao.createTransfer(transfer, fee: fee);

  Future<TransactionModel> updateTransfer(
    TransactionModel transfer, {
    double fee = 0,
  }) => _dao.updateTransfer(transfer, fee: fee);

  Future<void> delete(int id) => _dao.delete(id);
}

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepository(ref.watch(transactionDaoProvider)),
);
