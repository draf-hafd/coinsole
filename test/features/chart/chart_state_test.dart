import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/features/chart/presentation/states/chart_state.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';

String _fmt(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> addPeriod(int id, DateTime start, DateTime end) => db
      .into(db.salaryPeriods)
      .insert(
        SalaryPeriodsCompanion.insert(
          id: Value(id),
          name: 'P$id',
          startDate: _fmt(start),
          endDate: _fmt(end),
        ),
      );

  group('default filter', () {
    test('is the current salary period when one covers today', () async {
      await addPeriod(
        1,
        today.subtract(const Duration(days: 5)),
        today.add(const Duration(days: 20)),
      );
      await container.read(salaryPeriodProvider.future);
      final filter = container.read(chartFilterProvider);
      expect(filter.isSalaryPeriod, isTrue);
      expect(filter.salaryPeriod!.id, 1);
    });

    test('is the month when no period covers today', () async {
      await addPeriod(
        1,
        today.subtract(const Duration(days: 60)),
        today.subtract(const Duration(days: 30)),
      );
      await container.read(salaryPeriodProvider.future);
      final filter = container.read(chartFilterProvider);
      expect(filter.isSalaryPeriod, isFalse);
      expect(filter.unit, ChartUnit.month);
    });

    test(
      'applies once periods load without overriding a user choice',
      () async {
        await addPeriod(
          1,
          today.subtract(const Duration(days: 5)),
          today.add(const Duration(days: 20)),
        );
        container.listen(chartFilterProvider, (_, _) {});
        expect(container.read(chartFilterProvider).isSalaryPeriod, isFalse);
        await container.read(salaryPeriodProvider.future);
        await Future<void>.delayed(Duration.zero);
        expect(container.read(chartFilterProvider).isSalaryPeriod, isTrue);

        container.read(chartFilterProvider.notifier).state = const ChartFilter(
          unit: ChartUnit.year,
        );
        await container.read(salaryPeriodProvider.future);
        expect(container.read(chartFilterProvider).unit, ChartUnit.year);
      },
    );
  });

  test('selected bucket resets when the range changes', () {
    container.listen(chartSelectedBucketProvider, (_, _) {});
    container.read(chartSelectedBucketProvider.notifier).state = 3;
    expect(container.read(chartSelectedBucketProvider), 3);
    container.read(chartFilterProvider.notifier).state = const ChartFilter(
      unit: ChartUnit.week,
    );
    expect(container.read(chartSelectedBucketProvider), isNull);
  });

  test('breakdown mode starts on account', () {
    expect(
      container.read(chartBreakdownModeProvider),
      ChartBreakdownMode.account,
    );
  });

  test('category provider follows the filter', () async {
    await db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            transactionDate: _fmt(today),
            transactionType: 'expense',
            amount: 100,
          ),
        );
    container.read(chartFilterProvider.notifier).state = const ChartFilter();
    final items = await container.read(expenseByCategoryProvider.future);
    expect(items.single.total, 100);
  });
}
