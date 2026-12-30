import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/features/transactions/data/repositories/transaction_repository.dart';
import 'package:coinsole/features/transactions/domain/models/day_totals.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_filter.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';

class TransactionService {
  TransactionService(this._repo);

  final TransactionRepository _repo;

  Future<List<TransactionModel>> list(TransactionFilter filter) =>
      _repo.getAll(filter);

  Future<DayTotals> totals(TransactionFilter filter) => _repo.getTotals(filter);

  Future<Map<String, double>> dailyExpense(String start, String end) =>
      _repo.getDailyExpense(start, end);

  Future<Map<String, Set<double>>> amountsByDate(Set<String> dates) =>
      _repo.amountsByDate(dates);

  Future<Map<({String date, String type, double amount}), int>> countsByDate(
    Set<String> dates,
  ) => _repo.countsByDate(dates);

  Future<Map<String, DayTotals>> dayTotals(List<String> dates) =>
      _repo.getDayTotals(dates);

  Future<TransactionModel> getById(int id) => _repo.getById(id);

  Future<List<double>> frequentAmounts(String type, {DateTime? today}) {
    final now = today ?? DateTime.now();
    final since = DateTime(now.year, now.month, now.day - 90);
    return _repo.frequentAmounts(
      type: type,
      since: DateFormat('yyyy-MM-dd').format(since),
    );
  }

  Future<Map<String, int>> suggestCategoryIds(
    List<({String key, String type})> requests,
  ) => requests.isEmpty
      ? Future.value(const {})
      : _repo.suggestCategoryIds(requests);

  Future<int?> latestNonTransferAccountId() =>
      _repo.latestNonTransferAccountId();

  Future<List<TransactionModel>> saveEntries(List<EntryToSave> entries) async {
    if (entries.isEmpty) return const [];
    for (final e in entries) {
      if (e.amount <= 0) {
        throw const Failure(message: 'Enter a valid amount.');
      }
      if (e.isTransfer) {
        _validateTransfer(
          amount: e.amount,
          fromAccountId: e.accountId,
          toAccountId: e.toAccountId,
          fee: e.fee,
        );
      }
    }
    try {
      return await _repo.createBatch(entries);
    } catch (e) {
      throw asFailure(e);
    }
  }

  Future<TransactionModel> create({
    required String transactionDate,
    required String transactionType,
    required double amount,
    int? categoryId,
    String? description,
    int? accountId,
  }) async {
    final transaction = TransactionModel(
      id: 0,
      transactionDate: transactionDate,
      transactionType: transactionType,
      amount: amount,
      categoryId: categoryId,
      description: description,
      accountId: accountId,
    );
    try {
      return await _repo.create(transaction);
    } catch (e) {
      throw asFailure(e);
    }
  }

  Future<TransactionModel> update({
    required int id,
    required String transactionDate,
    required String transactionType,
    required double amount,
    int? categoryId,
    String? description,
    int? accountId,
  }) {
    final transaction = TransactionModel(
      id: id,
      transactionDate: transactionDate,
      transactionType: transactionType,
      amount: amount,
      categoryId: categoryId,
      description: description,
      accountId: accountId,
    );
    return _repo.update(transaction);
  }

  Future<TransactionModel> createTransfer({
    required String transactionDate,
    required double amount,
    required int? fromAccountId,
    required int? toAccountId,
    double fee = 0,
    String? description,
  }) async {
    _validateTransfer(
      amount: amount,
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      fee: fee,
    );
    try {
      return await _repo.createTransfer(
        _transfer(
          id: 0,
          transactionDate: transactionDate,
          amount: amount,
          fromAccountId: fromAccountId,
          toAccountId: toAccountId,
          description: description,
        ),
        fee: fee,
      );
    } catch (e) {
      throw asFailure(e);
    }
  }

  Future<TransactionModel> updateTransfer({
    required int id,
    required String transactionDate,
    required double amount,
    required int? fromAccountId,
    required int? toAccountId,
    double fee = 0,
    String? description,
  }) async {
    _validateTransfer(
      amount: amount,
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      fee: fee,
    );
    return _repo.updateTransfer(
      _transfer(
        id: id,
        transactionDate: transactionDate,
        amount: amount,
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        description: description,
      ),
      fee: fee,
    );
  }

  Future<void> delete(int id) => _repo.delete(id);

  TransactionModel _transfer({
    required int id,
    required String transactionDate,
    required double amount,
    required int? fromAccountId,
    required int? toAccountId,
    String? description,
  }) => TransactionModel(
    id: id,
    transactionDate: transactionDate,
    transactionType: 'transfer',
    amount: amount,
    accountId: fromAccountId,
    toAccountId: toAccountId,
    description: description,
  );

  void _validateTransfer({
    required double amount,
    required int? fromAccountId,
    required int? toAccountId,
    required double fee,
  }) {
    if (fromAccountId == null) {
      throw const Failure(message: 'Select the account to transfer from.');
    }
    if (toAccountId == null) {
      throw const Failure(message: 'Select the account to transfer to.');
    }
    if (fromAccountId == toAccountId) {
      throw const Failure(message: 'Choose two different accounts.');
    }
    if (amount <= 0) {
      throw const Failure(message: 'Enter a valid amount.');
    }
    if (fee < 0) {
      throw const Failure(message: 'Admin fee cannot be negative.');
    }
  }
}

final transactionServiceProvider = Provider<TransactionService>(
  (ref) => TransactionService(ref.watch(transactionRepositoryProvider)),
);
