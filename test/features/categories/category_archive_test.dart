import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/features/budgets/presentation/states/budget_state.dart';
import 'package:coinsole/features/categories/application/services/category_service.dart';
import 'package:coinsole/features/categories/presentation/controllers/category_controller.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/chart/data/datasources/chart_dao.dart';
import 'package:coinsole/features/dashboard/data/datasources/summary_dao.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/transactions/data/datasources/transaction_dao.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_filter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  const coffee = 1;
  const meal = 2;
  const salary = 3;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    for (final (id, name, type) in [
      (coffee, 'Coffee', 'expense'),
      (meal, 'Meal', 'expense'),
      (salary, 'Salary', 'income'),
    ]) {
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(id: Value(id), name: name, type: type),
          );
    }
    await db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            transactionDate: '2026-12-01',
            transactionType: 'expense',
            amount: 18000,
            categoryId: const Value(coffee),
          ),
        );
    for (final category in [coffee, meal]) {
      await db
          .into(db.budgets)
          .insert(
            BudgetsCompanion.insert(
              periodId: 4,
              categoryId: category,
              amount: 1000,
            ),
          );
    }
    container = ProviderContainer(
      overrides: [
        todayProvider.overrideWithValue(DateTime(2026, 12, 21)),
        appDatabaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  CategoryController controller() => container.read(categoryControllerProvider);

  Future<Map<String, bool>> archivedByName() async => {
    for (final c in await container.read(categoriesProvider.future))
      c.name: c.isArchived,
  };

  Future<List<int>> budgetCategories() async =>
      (await db.select(db.budgets).get()).map((b) => b.categoryId).toList();

  group('remove', () {
    test('archives a used category and keeps its budget', () async {
      expect(await controller().isUsed(coffee), isTrue);
      expect(await controller().remove(coffee), CategoryRemoval.archived);

      expect((await archivedByName())['Coffee'], isTrue);
      expect(await budgetCategories(), [coffee, meal]);
      expect((await db.select(db.transactions).getSingle()).categoryId, coffee);
    });

    test('deletes an unused category together with its budget', () async {
      expect(await controller().isUsed(meal), isFalse);
      expect(await controller().remove(meal), CategoryRemoval.deleted);

      expect((await archivedByName()).keys, ['Coffee', 'Salary']);
      expect(await budgetCategories(), [coffee]);
    });

    test('bumps the budget revision', () async {
      final before = container.read(budgetsRevisionProvider);
      await controller().remove(coffee);
      expect(container.read(budgetsRevisionProvider), before + 1);
    });

    test('restore activates the category again', () async {
      await controller().remove(coffee);
      await controller().restore(coffee);
      expect((await archivedByName())['Coffee'], isFalse);
    });
  });

  group('archived names', () {
    setUp(() async => controller().remove(coffee));

    Matcher rejected() => throwsA(
      isA<Failure>().having(
        (f) => f.message,
        'message',
        '"Coffee" is archived. Restore it instead.',
      ),
    );

    test(
      'cannot be created again, whatever the case, spaces or type',
      () async {
        for (final (name, type) in [
          ('coffee', 'expense'),
          ('  COFFEE ', 'expense'),
          ('Coffee', 'income'),
        ]) {
          await expectLater(
            controller().create(name: name, color: '#111111', type: type),
            rejected(),
          );
        }
        expect((await archivedByName()).length, 3);
      },
    );

    test('cannot be taken by renaming another category', () async {
      await expectLater(
        controller().update(
          id: meal,
          name: ' coffee ',
          color: '#111111',
          type: 'expense',
        ),
        rejected(),
      );
      expect((await archivedByName()).keys, contains('Meal'));
    });

    test('do not block edits that keep a duplicate name', () async {
      // Nama kembar antar kategori aktif sudah mungkin sebelum ada arsip.
      final id = await db
          .into(db.categories)
          .insert(CategoriesCompanion.insert(name: 'Coffee', type: 'expense'));
      await controller().update(
        id: id,
        name: 'Coffee',
        color: '#222222',
        type: 'expense',
      );
    });
  });

  test('pickers only see active categories', () async {
    container.listen(expenseCategoriesProvider, (_, _) {});
    await controller().remove(coffee);

    Future<List<String>> names(
      FutureProvider<List<dynamic>> provider,
    ) async => [
      for (final c in await container.read(provider.future)) c.name as String,
    ];

    expect(await names(activeCategoriesProvider), ['Meal', 'Salary']);
    expect(await names(expenseCategoriesProvider), ['Meal']);
    expect(await names(incomeCategoriesProvider), ['Salary']);
    expect(await names(categoriesProvider), ['Coffee', 'Meal', 'Salary']);
  });

  test(
    'history, Home, Chart and the budget card keep the archived name',
    () async {
      await db
          .into(db.salaryPeriods)
          .insert(
            SalaryPeriodsCompanion.insert(
              id: const Value(4),
              name: 'Dec',
              startDate: '2026-11-25',
              endDate: '2026-12-24',
            ),
          );
      await (db.update(db.categories)..where((c) => c.id.equals(coffee))).write(
        const CategoriesCompanion(color: Value('#112233')),
      );
      await controller().remove(coffee);

      final tx = (await TransactionDao(
        db,
      ).getAll(const TransactionFilter())).single;
      expect((tx.categoryName, tx.categoryColor), ('Coffee', '#112233'));

      final home = await SummaryDao(db).getByCategory(4);
      expect((home.single.name, home.single.colorHex), ('Coffee', '#112233'));

      final chart = await ChartDao(db).getExpenseByCategory(salaryPeriodId: 4);
      expect((chart.single.name, chart.single.colorHex), ('Coffee', '#112233'));

      container.listen(budgetProgressProvider, (_, _) {});
      final progress = await container.read(budgetProgressProvider.future);
      expect(
        progress.map((p) => (p.name, p.budget)),
        contains(('Coffee', 1000.0)),
      );
    },
  );
}
