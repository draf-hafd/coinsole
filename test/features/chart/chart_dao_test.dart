import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/features/chart/data/datasources/chart_dao.dart';

void main() {
  late AppDatabase db;
  late ChartDao dao;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = ChartDao(db);
    Future<void> add(String type, double amt, String date) => db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            transactionDate: date,
            transactionType: type,
            amount: amt,
          ),
        );
    await add('income', 500, '2026-07-10');
    await add('expense', 200, '2026-07-10');
    await add('expense', 50, '2026-07-12');
  });
  tearDown(() => db.close());

  test('month filter returns weekly buckets with the last one cut', () async {
    final data = await dao.getChart(
      filter: 'month',
      today: DateTime(2026, 7, 15),
    );
    expect(data.labels, ['W1', 'W2', 'W3', 'W4', 'W5']);
    expect(data.captions, [
      '1\u20137 Jul',
      '8\u201314 Jul',
      '15\u201321 Jul',
      '22\u201328 Jul',
      '29\u201331 Jul',
    ]);
    expect(data.ranges.last, (
      start: DateTime(2026, 7, 29),
      end: DateTime(2026, 7, 31),
    ));
    expect(data.income, [0, 500, 0, 0, 0]);
    expect(data.expense, [0, 250, 0, 0, 0]);
  });

  test('week filter returns seven daily buckets Monday to Sunday', () async {
    final data = await dao.getChart(
      filter: 'week',
      today: DateTime(2026, 7, 15),
    );
    expect(data.labels, ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']);
    expect(data.captions.first, 'Mon, 13 Jul');
    expect(data.captions.last, 'Sun, 19 Jul');
    expect(data.income, [0, 0, 0, 0, 0, 0, 0]);
    final prev = await dao.getChart(
      filter: 'week',
      today: DateTime(2026, 7, 10),
    );
    expect(prev.captions.first, 'Mon, 6 Jul');
    expect(prev.income[4], 500);
    expect(prev.expense[4], 200);
  });

  test('year filter returns 12 monthly buckets Jan to Dec', () async {
    final data = await dao.getChart(
      filter: 'year',
      today: DateTime(2026, 7, 15),
    );
    expect(data.labels.first, 'Jan');
    expect(data.labels.last, 'Dec');
    expect(data.labels.length, 12);
    expect(data.captions[6], 'Jul 2026');
    expect(data.ranges[1], (
      start: DateTime(2026, 2, 1),
      end: DateTime(2026, 2, 28),
    ));
    expect(data.expense[6], 250);
    expect(data.income[6], 500);
  });

  test('salary period starts weekly buckets at its own start date', () async {
    await db
        .into(db.salaryPeriods)
        .insert(
          SalaryPeriodsCompanion.insert(
            id: const Value(3),
            name: 'P',
            startDate: '2026-06-25',
            endDate: '2026-07-24',
          ),
        );
    final data = await dao.getChart(
      salaryPeriodId: 3,
      today: DateTime(2026, 7, 15),
    );
    expect(data.labels, ['W1', 'W2', 'W3', 'W4', 'W5']);
    expect(data.captions.first, '25 Jun\u20131 Jul');
    expect(data.captions[1], '2\u20138 Jul');
    expect(data.captions.last, '23\u201324 Jul');
    expect(data.expense, [0, 0, 250, 0, 0]);
    expect(data.income, [0, 0, 500, 0, 0]);
  });

  test(
    'one day period yields a single bucket with a single day caption',
    () async {
      await db
          .into(db.salaryPeriods)
          .insert(
            SalaryPeriodsCompanion.insert(
              id: const Value(4),
              name: 'P',
              startDate: '2026-07-12',
              endDate: '2026-07-12',
            ),
          );
      final data = await dao.getChart(salaryPeriodId: 4);
      expect(data.labels, ['W1']);
      expect(data.captions, ['12 Jul']);
      expect(data.expense, [50]);
    },
  );

  test('period crossing a year boundary keeps buckets in order', () async {
    await db
        .into(db.salaryPeriods)
        .insert(
          SalaryPeriodsCompanion.insert(
            id: const Value(5),
            name: 'P',
            startDate: '2025-12-25',
            endDate: '2026-01-10',
          ),
        );
    await db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            transactionDate: '2026-01-02',
            transactionType: 'income',
            amount: 700,
          ),
        );
    final data = await dao.getChart(salaryPeriodId: 5);
    expect(data.labels, ['W1', 'W2', 'W3']);
    expect(data.captions.last, '8\u201310 Jan');
    expect(data.captions.first, '25\u201331 Dec');
    expect(data.captions[1], '1\u20137 Jan');
    expect(data.income, [0, 700, 0]);
  });

  test('transfers and adjustments are not plotted', () async {
    await db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            transactionDate: '2026-07-10',
            transactionType: 'transfer',
            amount: 999,
            accountId: const Value(1),
            toAccountId: const Value(2),
          ),
        );
    await db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            transactionDate: '2026-07-10',
            transactionType: 'adjustment',
            amount: -999,
            accountId: const Value(1),
          ),
        );

    final data = await dao.getChart(
      filter: 'month',
      today: DateTime(2026, 7, 15),
    );
    expect(data.income[1], 500);
    expect(data.expense[1], 250);
  });

  test(
    'expense by account follows the range and keeps legacy rows as No account',
    () async {
      final bca = await db
          .into(db.accounts)
          .insert(
            AccountsCompanion.insert(
              name: 'BCA',
              color: const Value('#123456'),
            ),
          );
      final gopay = await db
          .into(db.accounts)
          .insert(AccountsCompanion.insert(name: 'GoPay'));
      Future<void> add(
        String type,
        double amt,
        String date, {
        int? account,
        int? to,
      }) => db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              transactionDate: date,
              transactionType: type,
              amount: amt,
              accountId: Value(account),
              toAccountId: Value(to),
            ),
          );
      await add('expense', 300, '2026-07-11', account: gopay);
      await add('expense', 100, '2026-07-11', account: bca);
      await add('transfer', 9999, '2026-07-11', account: bca, to: gopay);
      await add('adjustment', -9999, '2026-07-11', account: bca);
      await add('expense', 999, '2026-06-30', account: bca);

      final items = await dao.getExpenseByAccount(
        filter: 'month',
        today: DateTime(2026, 7, 15),
      );
      final byName = {for (final i in items) i.name: i};
      expect(byName.keys, unorderedEquals(['GoPay', 'BCA', 'No account']));
      expect(byName['GoPay']!.total, 300);
      expect(byName['BCA']!.total, 100);
      expect(byName['BCA']!.colorHex, '#123456');
      expect(byName['No account']!.total, 250);
      expect(byName['No account']!.hasAccount, isFalse);
      expect(byName['GoPay']!.percentage, closeTo(300 / 650 * 100, 0.001));
    },
  );

  test('expense by account uses salary period bounds', () async {
    await db
        .into(db.salaryPeriods)
        .insert(
          SalaryPeriodsCompanion.insert(
            id: const Value(3),
            name: 'P',
            startDate: '2026-07-12',
            endDate: '2026-07-12',
          ),
        );
    final items = await dao.getExpenseByAccount(
      salaryPeriodId: 3,
      today: DateTime(2026, 7, 15),
    );
    expect(items.single.total, 50);
  });

  test(
    'expense by category groups, colors and keeps null as No category',
    () async {
      final food = await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              name: 'Food',
              color: const Value('#112233'),
              type: 'expense',
            ),
          );
      final rent = await db
          .into(db.categories)
          .insert(CategoriesCompanion.insert(name: 'Rent', type: 'expense'));
      Future<void> add(String type, double amt, String date, {int? cat}) => db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              transactionDate: date,
              transactionType: type,
              amount: amt,
              categoryId: Value(cat),
            ),
          );
      await add('expense', 300, '2026-07-11', cat: food);
      await add('expense', 100, '2026-07-11', cat: food);
      await add('expense', 100, '2026-07-12', cat: rent);
      await add('income', 5000, '2026-07-12', cat: food);
      await add('expense', 999, '2026-06-30', cat: rent);

      final items = await dao.getExpenseByCategory(
        filter: 'month',
        today: DateTime(2026, 7, 15),
      );
      final byName = {for (final i in items) i.name: i};
      expect(byName.keys, unorderedEquals(['Food', 'Rent', 'No category']));
      expect(byName['Food']!.total, 400);
      expect(byName['Food']!.colorHex, '#112233');
      expect(byName['Rent']!.total, 100);
      expect(byName['No category']!.total, 250);
      expect(byName['No category']!.hasCategory, isFalse);
      expect(byName['Food']!.percentage, closeTo(400 / 750 * 100, 0.001));
    },
  );

  test('expense by category uses salary period bounds', () async {
    await db
        .into(db.salaryPeriods)
        .insert(
          SalaryPeriodsCompanion.insert(
            id: const Value(3),
            name: 'P',
            startDate: '2026-07-12',
            endDate: '2026-07-12',
          ),
        );
    final items = await dao.getExpenseByCategory(salaryPeriodId: 3);
    expect(items.single.total, 50);
  });
}
