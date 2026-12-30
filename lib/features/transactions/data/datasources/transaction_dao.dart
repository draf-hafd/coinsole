import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/features/transactions/domain/models/day_totals.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_filter.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';

class TransactionDao {
  TransactionDao(this._db);

  final AppDatabase _db;

  late final $AccountsTable _fromAccount = _db.alias(
    _db.accounts,
    'from_account',
  );
  late final $AccountsTable _toAccount = _db.alias(_db.accounts, 'to_account');
  late final $TransactionsTable _fee = _db.alias(_db.transactions, 'fee');

  Future<List<TransactionModel>> getAll(TransactionFilter filter) async {
    final t = _db.transactions;
    final query = _joined();
    final range = await _resolveRange(filter);
    for (final condition in _conditions(filter, range)) {
      query.where(condition);
    }

    query
      ..orderBy([
        OrderingTerm(expression: t.transactionDate, mode: OrderingMode.desc),
        OrderingTerm(expression: t.id, mode: OrderingMode.desc),
      ])
      ..limit(filter.limit, offset: (filter.page - 1) * filter.limit);

    final rows = await query.get();
    return rows.map(_toModel).toList();
  }

  Future<DayTotals> getTotals(TransactionFilter filter) async {
    final t = _db.transactions;
    final range = await _resolveRange(filter);
    final income = _sumOf('income');
    final expense = _sumOf('expense');
    final count = t.id.count();
    final query = _db.selectOnly(t)..addColumns([income, expense, count]);
    for (final condition in _conditions(filter, range)) {
      query.where(condition);
    }
    final row = await query.getSingle();
    return DayTotals(
      income: row.read(income) ?? 0,
      expense: row.read(expense) ?? 0,
      count: row.read(count) ?? 0,
    );
  }

  Future<Map<String, double>> getDailyExpense(String start, String end) async {
    final t = _db.transactions;
    final total = t.amount.sum();
    final query = _db.selectOnly(t)
      ..addColumns([t.transactionDate, total])
      ..where(
        t.transactionType.equals('expense') &
            t.transactionDate.isBiggerOrEqualValue(start) &
            t.transactionDate.isSmallerOrEqualValue(end),
      )
      ..groupBy([t.transactionDate]);
    final rows = await query.get();
    return {
      for (final row in rows) row.read(t.transactionDate)!: row.read(total) ?? 0,
    };
  }

  /// Nominal pengeluaran dan transfer per tanggal, untuk cek dobel hasil scan.
  Future<Map<String, Set<double>>> amountsByDate(Set<String> dates) async {
    if (dates.isEmpty) return const {};
    final t = _db.transactions;
    final query = _db.selectOnly(t, distinct: true)
      ..addColumns([t.transactionDate, t.amount])
      ..where(
        t.transactionDate.isIn(dates) &
            t.transactionType.isIn(const ['expense', 'transfer']),
      );
    final result = <String, Set<double>>{};
    for (final row in await query.get()) {
      final date = row.read(t.transactionDate)!;
      result.putIfAbsent(date, () => {}).add(row.read(t.amount)!);
    }
    return result;
  }

  /// Banyaknya transaksi per tanggal, jenis, dan nominal, untuk mencocokkan
  /// baris riwayat hasil scan.
  Future<Map<({String date, String type, double amount}), int>> countsByDate(
    Set<String> dates,
  ) async {
    if (dates.isEmpty) return const {};
    final t = _db.transactions;
    final count = t.id.count();
    final query = _db.selectOnly(t)
      ..addColumns([t.transactionDate, t.transactionType, t.amount, count])
      ..where(
        t.transactionDate.isIn(dates) &
            t.transactionType.isIn(const ['expense', 'income', 'transfer']),
      )
      ..groupBy([t.transactionDate, t.transactionType, t.amount]);
    return {
      for (final row in await query.get())
        (
          date: row.read(t.transactionDate)!,
          type: row.read(t.transactionType)!,
          amount: row.read(t.amount)!,
        ): row.read(count)!,
    };
  }

  Future<Map<String, DayTotals>> getDayTotals(List<String> dates) async {
    if (dates.isEmpty) return const {};
    final t = _db.transactions;
    final income = _sumOf('income');
    final expense = _sumOf('expense');
    final count = t.id.count();
    final query = _db.selectOnly(t)
      ..addColumns([t.transactionDate, income, expense, count])
      ..where(t.transactionDate.isIn(dates))
      ..groupBy([t.transactionDate]);
    final rows = await query.get();
    return {
      for (final row in rows)
        row.read(t.transactionDate)!: DayTotals(
          income: row.read(income) ?? 0,
          expense: row.read(expense) ?? 0,
          count: row.read(count) ?? 0,
        ),
    };
  }

  Expression<double> _sumOf(String type) {
    final t = _db.transactions;
    return t.amount.sum(filter: t.transactionType.equals(type));
  }

  Future<({String? start, String? end})> _resolveRange(
    TransactionFilter filter,
  ) async {
    var start = filter.startDate;
    var end = filter.endDate;
    if (filter.salaryPeriodId != null) {
      final period = await (_db.select(
        _db.salaryPeriods,
      )..where((p) => p.id.equals(filter.salaryPeriodId!))).getSingleOrNull();
      if (period != null) {
        start = period.startDate;
        end = period.endDate;
      }
    }
    return (start: start, end: end);
  }

  List<Expression<bool>> _conditions(
    TransactionFilter filter,
    ({String? start, String? end}) range,
  ) {
    final t = _db.transactions;
    return [
      if (range.start != null)
        t.transactionDate.isBiggerOrEqualValue(range.start!),
      if (range.end != null)
        t.transactionDate.isSmallerOrEqualValue(range.end!),
      if (filter.transactionType != null)
        t.transactionType.equals(filter.transactionType!),
      if (filter.categoryId != null) t.categoryId.equals(filter.categoryId!),
      if (filter.accountId != null)
        t.accountId.equals(filter.accountId!) |
            t.toAccountId.equals(filter.accountId!),
    ];
  }

  Future<TransactionModel> getById(int id) => _byId(id);

  Future<List<double>> frequentAmounts({
    required String type,
    required String since,
    int limit = 4,
  }) async {
    final t = _db.transactions;
    final uses = t.id.count();
    final lastId = t.id.max();
    final query = _db.selectOnly(t)
      ..addColumns([t.amount, uses, lastId])
      ..where(
        t.transactionType.equals(type) &
            t.linkedTransactionId.isNull() &
            t.transactionDate.isBiggerOrEqualValue(since),
      )
      ..groupBy([t.amount])
      ..orderBy([OrderingTerm.desc(uses), OrderingTerm.desc(lastId)])
      ..limit(limit);
    final rows = await query.get();
    return [for (final row in rows) row.read(t.amount)!];
  }

  Future<Map<String, int>> suggestCategoryIds(
    List<({String key, String type})> requests,
  ) async {
    final result = <String, int>{};
    for (final r in requests) {
      final row = await _db
          .customSelect(
            'SELECT t.category_id FROM transactions t '
            'JOIN categories c ON c.id = t.category_id '
            'WHERE LOWER(TRIM(t.description)) = ? AND t.transaction_type = ? '
            'AND t.linked_transaction_id IS NULL AND c.is_archived = 0 '
            'ORDER BY t.id DESC LIMIT 1',
            variables: [
              Variable.withString(r.key),
              Variable.withString(r.type),
            ],
            readsFrom: {_db.transactions, _db.categories},
          )
          .getSingleOrNull();
      final id = row?.read<int>('category_id');
      if (id != null) result['${r.key}|${r.type}'] = id;
    }
    return result;
  }

  Future<int?> latestNonTransferAccountId() async {
    final t = _db.transactions;
    final row =
        await (_db.select(t)
              ..where(
                (r) =>
                    r.transactionType.isIn(const ['income', 'expense']) &
                    r.accountId.isNotNull() &
                    r.linkedTransactionId.isNull(),
              )
              ..orderBy([(r) => OrderingTerm.desc(r.id)])
              ..limit(1))
            .getSingleOrNull();
    return row?.accountId;
  }

  Future<List<TransactionModel>> createBatch(List<EntryToSave> entries) {
    return _db.transaction(() async {
      final saved = <TransactionModel>[];
      for (final e in entries) {
        if (e.isTransfer) {
          saved.add(
            await createTransfer(
              TransactionModel(
                id: 0,
                transactionDate: e.date,
                transactionType: 'transfer',
                amount: e.amount,
                accountId: e.accountId,
                toAccountId: e.toAccountId,
                description: e.description,
              ),
              fee: e.fee,
            ),
          );
        } else {
          saved.add(
            await create(
              TransactionModel(
                id: 0,
                transactionDate: e.date,
                transactionType: e.type,
                amount: e.amount,
                categoryId: e.categoryId,
                description: e.description,
                accountId: e.accountId,
              ),
            ),
          );
        }
      }
      return saved;
    });
  }

  Future<TransactionModel> create(TransactionModel m) async {
    final now = DateTime.now().toIso8601String();
    final id = await _db
        .into(_db.transactions)
        .insert(
          TransactionsCompanion.insert(
            transactionDate: m.transactionDate,
            transactionType: m.transactionType,
            amount: m.amount,
            categoryId: Value(m.categoryId),
            description: Value(m.description),
            accountId: Value(m.accountId),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return _byId(id);
  }

  Future<TransactionModel> update(TransactionModel m) async {
    await (_db.update(_db.transactions)..where((t) => t.id.equals(m.id))).write(
      TransactionsCompanion(
        transactionDate: Value(m.transactionDate),
        transactionType: Value(m.transactionType),
        amount: Value(m.amount),
        categoryId: Value(m.categoryId),
        description: Value(m.description),
        accountId: Value(m.accountId),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
    return _byId(m.id);
  }

  Future<TransactionModel> createTransfer(
    TransactionModel transfer, {
    double fee = 0,
  }) async {
    final id = await _db.transaction(() async {
      final now = DateTime.now().toIso8601String();
      final id = await _db
          .into(_db.transactions)
          .insert(
            TransactionsCompanion.insert(
              transactionDate: transfer.transactionDate,
              transactionType: 'transfer',
              amount: transfer.amount,
              accountId: Value(transfer.accountId),
              toAccountId: Value(transfer.toAccountId),
              description: Value(transfer.description),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      if (fee > 0) {
        await _insertFee(
          transferId: id,
          transfer: transfer,
          fee: fee,
          now: now,
        );
      }
      return id;
    });
    return _byId(id);
  }

  Future<TransactionModel> updateTransfer(
    TransactionModel transfer, {
    double fee = 0,
  }) async {
    await _db.transaction(() async {
      final now = DateTime.now().toIso8601String();
      await (_db.update(
        _db.transactions,
      )..where((t) => t.id.equals(transfer.id))).write(
        TransactionsCompanion(
          transactionDate: Value(transfer.transactionDate),
          transactionType: const Value('transfer'),
          amount: Value(transfer.amount),
          categoryId: const Value(null),
          accountId: Value(transfer.accountId),
          toAccountId: Value(transfer.toAccountId),
          description: Value(transfer.description),
          updatedAt: Value(now),
        ),
      );
      final existingFee =
          await (_db.select(_db.transactions)
                ..where((t) => t.linkedTransactionId.equals(transfer.id)))
              .getSingleOrNull();
      if (fee <= 0) {
        if (existingFee != null) {
          await (_db.delete(
            _db.transactions,
          )..where((t) => t.id.equals(existingFee.id))).go();
        }
        return;
      }
      if (existingFee == null) {
        await _insertFee(
          transferId: transfer.id,
          transfer: transfer,
          fee: fee,
          now: now,
        );
        return;
      }
      await (_db.update(
        _db.transactions,
      )..where((t) => t.id.equals(existingFee.id))).write(
        TransactionsCompanion(
          transactionDate: Value(transfer.transactionDate),
          amount: Value(fee),
          accountId: Value(transfer.accountId),
          updatedAt: Value(now),
        ),
      );
    });
    return _byId(transfer.id);
  }

  Future<void> delete(int id) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.transactions,
      )..where((t) => t.linkedTransactionId.equals(id))).go();
      await (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
    });
  }

  Future<void> _insertFee({
    required int transferId,
    required TransactionModel transfer,
    required double fee,
    required String now,
  }) async {
    final categoryId = await _db.adminFeeCategoryId();
    await _db
        .into(_db.transactions)
        .insert(
          TransactionsCompanion.insert(
            transactionDate: transfer.transactionDate,
            transactionType: 'expense',
            amount: fee,
            categoryId: Value(categoryId),
            accountId: Value(transfer.accountId),
            linkedTransactionId: Value(transferId),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joined() {
    final t = _db.transactions;
    final c = _db.categories;
    return _db.select(t).join([
      leftOuterJoin(c, c.id.equalsExp(t.categoryId)),
      leftOuterJoin(_fromAccount, _fromAccount.id.equalsExp(t.accountId)),
      leftOuterJoin(_toAccount, _toAccount.id.equalsExp(t.toAccountId)),
      leftOuterJoin(_fee, _fee.linkedTransactionId.equalsExp(t.id)),
    ]);
  }

  Future<TransactionModel> _byId(int id) async {
    final row = await (_joined()..where(_db.transactions.id.equals(id)))
        .getSingleOrNull();

    if (row == null) {
      throw const Failure(
        message: 'Transaction not found.',
        type: FailureType.notFound,
      );
    }
    return _toModel(row);
  }

  TransactionModel _toModel(TypedResult row) {
    final tx = row.readTable(_db.transactions);
    final cat = row.readTableOrNull(_db.categories);
    final from = row.readTableOrNull(_fromAccount);
    final to = row.readTableOrNull(_toAccount);
    final fee = row.readTableOrNull(_fee);
    return TransactionModel(
      id: tx.id,
      transactionDate: tx.transactionDate,
      transactionType: tx.transactionType,
      amount: tx.amount,
      categoryId: tx.categoryId,
      description: tx.description,
      categoryName: cat?.name,
      categoryColor: cat?.color,
      accountId: tx.accountId,
      accountName: from?.name,
      toAccountId: tx.toAccountId,
      toAccountName: to?.name,
      linkedTransactionId: tx.linkedTransactionId,
      feeAmount: fee?.amount,
      createdAt: tx.createdAt,
      updatedAt: tx.updatedAt,
    );
  }
}

final transactionDaoProvider = Provider<TransactionDao>(
  (ref) => TransactionDao(ref.watch(appDatabaseProvider)),
);
