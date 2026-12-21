import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/features/transactions/application/services/transaction_service.dart';
import 'package:coinsole/features/transactions/data/datasources/transaction_dao.dart';
import 'package:coinsole/features/transactions/data/repositories/transaction_repository.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_filter.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _BrokenRepository implements TransactionRepository {
  @override
  Future<TransactionModel> create(TransactionModel transaction) async =>
      throw StateError('disk full');

  @override
  Future<TransactionModel> createTransfer(
    TransactionModel transfer, {
    double fee = 0,
  }) async => throw StateError('disk full');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('transfer dengan biaya admin menyimpan baris biaya admin', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    for (final (id, name) in [(1, 'BCA'), (2, 'Jago')]) {
      await db
          .into(db.accounts)
          .insert(AccountsCompanion.insert(id: Value(id), name: name));
    }
    final service = TransactionService(
      TransactionRepository(TransactionDao(db)),
    );

    await service.createTransfer(
      transactionDate: '2026-12-06',
      amount: 500000,
      fromAccountId: 1,
      toAccountId: 2,
      fee: 2500,
    );

    final rows = await service.list(const TransactionFilter(limit: 10));
    final transfer = rows.singleWhere((t) => t.isTransfer);
    final fee = rows.singleWhere((t) => t.isAdminFee);
    expect(fee.amount, 2500);
    expect(fee.accountId, 1);
    expect(fee.linkedTransactionId, transfer.id);
  });

  test('kegagalan penyimpanan menjadi Failure', () async {
    final service = TransactionService(_BrokenRepository());
    await expectLater(
      service.create(
        transactionDate: '2026-12-06',
        transactionType: 'expense',
        amount: 1,
      ),
      throwsA(isA<Failure>()),
    );
    await expectLater(
      service.createTransfer(
        transactionDate: '2026-12-06',
        amount: 1,
        fromAccountId: 1,
        toAccountId: 2,
      ),
      throwsA(isA<Failure>()),
    );
  });
}
