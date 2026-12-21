import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/database/app_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('wipeAllData clears transactions, salary periods, accounts and '
      'categories, then reseeds the first run data', () async {
    await db.seedDefaultCategoriesIfEmpty();
    await db.into(db.salaryPeriods).insert(
          SalaryPeriodsCompanion.insert(
            name: 'Jul',
            startDate: '2026-07-01',
            endDate: '2026-07-31',
          ),
        );
    await db.into(db.accounts).insert(AccountsCompanion.insert(name: 'BCA'));
    await db.into(db.transactions).insert(
          TransactionsCompanion.insert(
            transactionDate: '2026-07-05',
            transactionType: 'expense',
            amount: 12,
          ),
        );

    await db.into(db.budgets).insert(
          BudgetsCompanion.insert(periodId: 1, categoryId: 1, amount: 900000),
        );

    await db.into(db.savingsTargets).insert(
          SavingsTargetsCompanion.insert(
            periodId: const Value(1),
            amount: 1000000,
          ),
        );

    await db.wipeAllData(today: DateTime(2026, 12, 21));

    expect(await db.select(db.savingsTargets).get(), isEmpty);
    expect(await db.select(db.budgets).get(), isEmpty);
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(
      (await db.select(db.salaryPeriods).get()).single.name,
      'Dec 2026',
    );
    expect((await db.select(db.accounts).get()).map((a) => a.name), [
      'Cash',
      'Bank',
    ]);
    final cats = await db.select(db.categories).get();
    expect(cats.length, 12);
  });

  test('wipeAllData works even when called on an already-empty database', () async {
    await db.wipeAllData();

    final cats = await db.select(db.categories).get();
    expect(cats.length, 12);
  });
}
