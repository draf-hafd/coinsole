import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/utils/today_provider.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/transactions/application/services/spend_heatmap.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  Future<void> addTx(
    String date,
    String type,
    double amount, {
    String? description,
  }) => db
      .into(db.transactions)
      .insert(
        TransactionsCompanion.insert(
          transactionDate: date,
          transactionType: type,
          amount: amount,
          description: Value(description),
        ),
      );

  group('default range', () {
    test('is today, before and after the periods load', () async {
      await addPeriod(
        1,
        today.subtract(const Duration(days: 5)),
        today.add(const Duration(days: 20)),
      );
      container.listen(rangeFilterProvider, (_, _) {});
      final day = RangeFilter(unit: RangeUnit.day, anchor: today);
      expect(container.read(rangeFilterProvider), day);
      await container.read(salaryPeriodProvider.future);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(rangeFilterProvider), day);
      expect(container.read(rangeFilterProvider).defaultEntryDate, today);
    });

    group('when the day changes', () {
      var clock = DateTime(2026, 12, 26);
      late ProviderContainer own;

      setUp(() {
        clock = DateTime(2026, 12, 26);
        own = ProviderContainer(
          overrides: [todayProvider.overrideWith((ref) => clock)],
        );
        addTearDown(own.dispose);
      });

      Future<void> nextDay() async {
        clock = DateTime(2026, 12, 27);
        own.invalidate(todayProvider);
        await own.pump();
      }

      RangeFilter day(int d) =>
          RangeFilter(unit: RangeUnit.day, anchor: DateTime(2026, 12, d));

      test('today moves along, with or without a listener', () async {
        expect(own.read(rangeFilterProvider), day(26));
        await nextDay();
        expect(own.read(rangeFilterProvider), day(27));
      });

      test('another day or range stays', () async {
        for (final picked in [
          day(6),
          RangeFilter(unit: RangeUnit.month, anchor: DateTime(2026, 12, 26)),
        ]) {
          clock = DateTime(2026, 12, 26);
          own.invalidate(todayProvider);
          await own.pump();
          own.read(rangeFilterProvider.notifier).state = picked;
          await nextDay();
          expect(own.read(rangeFilterProvider), picked);
        }
      });

      test('the day kept for closing the search moves along', () async {
        own.read(rangeFilterProvider.notifier).state = RangeFilter.now(
          RangeUnit.month,
        );
        own.read(historySearchDayProvider.notifier).state = DateTime(
          2026,
          12,
          26,
        );
        await nextDay();
        expect(own.read(historySearchDayProvider), DateTime(2026, 12, 27));
      });
    });
  });

  group('type filter', () {
    setUp(() async {
      container.listen(transactionsControllerProvider, (_, _) {});
      await addTx(_fmt(today), 'expense', 10, description: 'coffee');
      await addTx(_fmt(today), 'income', 20, description: 'coffee gift');
      await addTx(_fmt(today), 'transfer', 30, description: 'coffee fund');
    });

    Future<List<String>> types() async => [
      for (final t in await container.read(
        transactionsControllerProvider.future,
      ))
        t.transactionType,
    ];

    test('expense chip keeps only expenses', () async {
      container.read(transactionSearchProvider.notifier).state = 'coffee';
      container.read(historyTypeFilterProvider.notifier).state =
          HistoryTypeFilter.expense;
      expect(await types(), ['expense']);
    });

    test('transfer and income chips', () async {
      container.read(transactionSearchProvider.notifier).state = 'coffee';
      container.read(historyTypeFilterProvider.notifier).state =
          HistoryTypeFilter.transfer;
      expect(await types(), ['transfer']);
      container.read(historyTypeFilterProvider.notifier).state =
          HistoryTypeFilter.income;
      expect(await types(), ['income']);
    });

    test('all chip keeps every match', () async {
      container.read(transactionSearchProvider.notifier).state = 'coffee';
      expect(await types(), hasLength(3));
    });

    test(
      'a chip without text loads the whole range filtered by type',
      () async {
        container.read(historyTypeFilterProvider.notifier).state =
            HistoryTypeFilter.income;
        expect(await types(), ['income']);
      },
    );
  });

  group('range totals', () {
    test('cover the whole range and follow mutations', () async {
      container.listen(rangeTotalsProvider, (_, _) {});
      container.listen(transactionsControllerProvider, (_, _) {});
      container.read(rangeFilterProvider.notifier).state = RangeFilter.now(
        RangeUnit.day,
      );
      for (var i = 0; i < 12; i++) {
        await addTx(_fmt(today), 'expense', 10);
      }
      await addTx(_fmt(today), 'income', 500);
      await addTx(_fmt(today), 'transfer', 999);
      final totals = await container.read(rangeTotalsProvider.future);
      expect(totals.expense, 120);
      expect(totals.net, 380);

      await container
          .read(transactionsControllerProvider.notifier)
          .create(
            transactionDate: _fmt(today),
            transactionType: 'expense',
            amount: 80,
          );
      final after = await container.read(rangeTotalsProvider.future);
      expect(after.expense, 200);
    });

    test('day totals include rows beyond the loaded page', () async {
      for (var i = 0; i < 14; i++) {
        await addTx(_fmt(today), 'expense', 10);
      }
      final key = dayTotalsKey([_fmt(today), _fmt(today)]);
      expect(key, _fmt(today));
      final days = await container.read(dayTotalsProvider(key).future);
      expect(days[_fmt(today)]!.expense, 140);
    });
  });

  group('spend heatmap provider', () {
    test('averages the window and follows mutations', () async {
      final today0 = container.read(todayProvider);
      final window = heatmapWindow(today0);
      final days = today0.difference(window.start).inDays + 1;
      await addTx(_fmt(today0), 'expense', days * 1000.0);
      await addTx(_fmt(today0), 'transfer', 999999);
      await addTx(
        _fmt(window.start.subtract(const Duration(days: 1))),
        'expense',
        5000,
      );
      container.listen(spendHeatmapProvider, (_, _) {});
      container.listen(transactionsControllerProvider, (_, _) {});
      final heat = await container.read(spendHeatmapProvider.future);
      expect(heat.start, window.start);
      expect(heat.daily[_fmt(today0)], days * 1000.0);
      expect(heat.average, days * 1000.0);

      await container
          .read(transactionsControllerProvider.notifier)
          .create(
            transactionDate: _fmt(today0),
            transactionType: 'expense',
            amount: days * 1000.0,
          );
      final after = await container.read(spendHeatmapProvider.future);
      expect(after.average, days * 2000.0);
    });
  });
}
