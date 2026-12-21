import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/features/backup/application/auto_backup_coordinator.dart';
import 'package:coinsole/features/transactions/application/services/transaction_service.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';

class TransactionsController
    extends AutoDisposeAsyncNotifier<List<TransactionModel>> {
  static const int pageSize = 10;

  static const int _searchPageSize = 100;

  static const int _maxSearchPages = 50;

  int _page = 1;
  bool _hasMore = true;
  bool _loadingMore = false;

  bool get hasMore => _hasMore;

  bool get isLoadingMore => _loadingMore;

  @override
  Future<List<TransactionModel>> build() async {
    final range = ref.watch(rangeFilterProvider);
    final query = ref.watch(transactionSearchProvider).trim();
    final type = ref.watch(historyTypeFilterProvider);
    _page = 1;

    if (_isSearching(query, type)) {
      _hasMore = false;
      final all = await _fetchAllInRange(range);
      return _filter(all, query, type);
    }

    final items = await _service.list(range.toFilter(page: 1, limit: pageSize));
    _hasMore = items.length == pageSize;
    return items;
  }

  TransactionService get _service => ref.read(transactionServiceProvider);

  Future<List<TransactionModel>> _fetchAllInRange(RangeFilter range) async {
    final all = <TransactionModel>[];
    for (var page = 1; page <= _maxSearchPages; page++) {
      final batch = await _service.list(
        range.toFilter(page: page, limit: _searchPageSize),
      );
      all.addAll(batch);
      if (batch.length < _searchPageSize) break;
    }
    return all;
  }

  static bool _isSearching(String query, HistoryTypeFilter type) =>
      query.isNotEmpty || type != HistoryTypeFilter.all;

  static bool _matchesType(TransactionModel t, HistoryTypeFilter type) =>
      switch (type) {
        HistoryTypeFilter.all => true,
        HistoryTypeFilter.expense => t.isExpense,
        HistoryTypeFilter.income => t.isIncome,
        HistoryTypeFilter.transfer => t.isTransfer,
      };

  List<TransactionModel> _filter(
    List<TransactionModel> items,
    String query,
    HistoryTypeFilter type,
  ) {
    final q = query.toLowerCase();
    return items
        .where((t) {
          if (!_matchesType(t, type)) return false;
          final desc = t.description?.toLowerCase() ?? '';
          final category = t.categoryName?.toLowerCase() ?? '';
          return desc.contains(q) || category.contains(q);
        })
        .toList(growable: false);
  }

  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore || !state.hasValue) return;
    _loadingMore = true;
    try {
      final range = ref.read(rangeFilterProvider);
      final next = await _service.list(
        range.toFilter(page: _page + 1, limit: pageSize),
      );
      _page += 1;
      _hasMore = next.length == pageSize;
      state = AsyncData([...?state.valueOrNull, ...next]);
    } catch (_) {
    } finally {
      _loadingMore = false;
    }
  }

  Future<bool> create({
    required String transactionDate,
    required String transactionType,
    required double amount,
    int? categoryId,
    String? description,
    int? accountId,
  }) {
    return _mutateThenReload(
      () => _service.create(
        transactionDate: transactionDate,
        transactionType: transactionType,
        amount: amount,
        categoryId: categoryId,
        description: description,
        accountId: accountId,
      ),
    );
  }

  Future<LineSaveResult> saveEntries(ResolvedSession session) async {
    final entries = session.entriesToSave;
    if (entries.isEmpty) {
      return LineSaveResult(saved: 0, remaining: session.pendingLines);
    }
    state = const AsyncLoading<List<TransactionModel>>().copyWithPrevious(
      state,
    );
    try {
      await _service.saveEntries(entries);
    } on Failure catch (e, st) {
      state = AsyncError<List<TransactionModel>>(e, st).copyWithPrevious(state);
      return LineSaveResult(
        saved: 0,
        remaining: [
          for (final l in session.lines)
            if (l.isCounted) l,
        ],
        failureMessage: e.message,
      );
    }

    unawaited(ref.read(autoBackupCoordinatorProvider).markDirty());
    ref.read(transactionsRevisionProvider.notifier).state++;
    state = await _loadFirstPage();
    return LineSaveResult(
      saved: entries.length,
      remaining: session.pendingLines,
    );
  }

  Future<bool> edit({
    required int id,
    required String transactionDate,
    required String transactionType,
    required double amount,
    int? categoryId,
    String? description,
    int? accountId,
  }) {
    return _mutateThenReload(
      () => _service.update(
        id: id,
        transactionDate: transactionDate,
        transactionType: transactionType,
        amount: amount,
        categoryId: categoryId,
        description: description,
        accountId: accountId,
      ),
    );
  }

  Future<bool> createTransfer({
    required String transactionDate,
    required double amount,
    required int? fromAccountId,
    required int? toAccountId,
    double fee = 0,
    String? description,
  }) {
    return _mutateThenReload(
      () => _service.createTransfer(
        transactionDate: transactionDate,
        amount: amount,
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        fee: fee,
        description: description,
      ),
    );
  }

  Future<bool> editTransfer({
    required int id,
    required String transactionDate,
    required double amount,
    required int? fromAccountId,
    required int? toAccountId,
    double fee = 0,
    String? description,
  }) {
    return _mutateThenReload(
      () => _service.updateTransfer(
        id: id,
        transactionDate: transactionDate,
        amount: amount,
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        fee: fee,
        description: description,
      ),
    );
  }

  Future<bool> delete(int id) async {
    state = const AsyncLoading<List<TransactionModel>>().copyWithPrevious(
      state,
    );
    try {
      await _service.delete(id);
    } on Failure catch (e, st) {
      state = AsyncError<List<TransactionModel>>(e, st).copyWithPrevious(state);
      return false;
    }

    unawaited(ref.read(autoBackupCoordinatorProvider).markDirty());
    ref.read(transactionsRevisionProvider.notifier).state++;

    final current = state.valueOrNull ?? const [];
    state = AsyncData(
      current
          .where((t) => t.id != id && t.linkedTransactionId != id)
          .toList(growable: false),
    );
    final fresh = await _loadFirstPage();
    if (fresh.hasValue) state = fresh;
    return true;
  }

  Future<bool> _mutateThenReload(Future<void> Function() action) async {
    state = const AsyncLoading<List<TransactionModel>>().copyWithPrevious(
      state,
    );
    try {
      await action();
    } on Failure catch (e, st) {
      state = AsyncError<List<TransactionModel>>(e, st).copyWithPrevious(state);
      return false;
    }

    unawaited(ref.read(autoBackupCoordinatorProvider).markDirty());
    ref.read(transactionsRevisionProvider.notifier).state++;

    state = await _loadFirstPage();
    return !state.hasError;
  }

  Future<AsyncValue<List<TransactionModel>>> _loadFirstPage() async {
    final range = ref.read(rangeFilterProvider);
    final query = ref.read(transactionSearchProvider).trim();
    final type = ref.read(historyTypeFilterProvider);
    _page = 1;

    if (_isSearching(query, type)) {
      _hasMore = false;
      return AsyncValue.guard(
        () async => _filter(await _fetchAllInRange(range), query, type),
      );
    }

    final result = await AsyncValue.guard(
      () => _service.list(range.toFilter(page: 1, limit: pageSize)),
    );
    if (!result.hasError) {
      _hasMore = (result.valueOrNull?.length ?? 0) == pageSize;
    }
    return result;
  }
}

final transactionsControllerProvider =
    AutoDisposeAsyncNotifierProvider<
      TransactionsController,
      List<TransactionModel>
    >(TransactionsController.new);
