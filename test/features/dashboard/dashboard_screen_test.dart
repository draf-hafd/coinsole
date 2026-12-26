import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/core/utils/today_provider.dart';
import 'package:coinsole/features/accounts/domain/models/account_balance.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/budgets/domain/models/budget_model.dart';
import 'package:coinsole/features/budgets/presentation/states/budget_state.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/dashboard/domain/models/category_summary.dart';
import 'package:coinsole/features/dashboard/domain/models/transaction_summary.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:coinsole/features/dashboard/presentation/screens/widgets/period_selector.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_nav_row.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_range_dropdown.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';
import 'package:pixelarticons/pixelarticons.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _day(int offset) {
  final now = DateTime.now();
  return DateFormat(
    'yyyy-MM-dd',
  ).format(DateTime(now.year, now.month, now.day + offset));
}

void main() {
  late int budgetLoads;
  late bool expensesFail;
  late bool hasBudget;

  setUp(() {
    budgetLoads = 0;
    expensesFail = false;
    hasBudget = true;
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(500, 1400),
    DateTime Function()? today,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          if (today != null) todayProvider.overrideWith((ref) => today()),
          salaryPeriodProvider.overrideWith(
            (ref) async => [
              SalaryPeriodModel(
                id: 1,
                name: 'This period',
                startDate: _day(-5),
                endDate: _day(4),
              ),
            ],
          ),
          dashboardSummaryProvider.overrideWith(
            (ref) async => const TransactionSummary(
              totalIncome: 1000000,
              totalExpense: 250000,
              balance: 750000,
              transactionCount: 2,
            ),
          ),
          expensesByCategoryProvider.overrideWith((ref) async {
            if (expensesFail) throw Exception('boom');
            return const [
              CategorySummary(
                categoryId: 1,
                name: 'Meal',
                colorHex: '#CC7358',
                type: 'expense',
                total: 250000,
                percentage: 100,
                count: 1,
              ),
            ];
          }),
          recentTransactionsProvider.overrideWith(
            (ref) async => const [
              TransactionModel(
                id: 1,
                transactionDate: '2026-06-12',
                transactionType: 'expense',
                amount: 67000,
                description: 'Ramen',
                categoryName: 'Meal',
                accountName: 'BCA',
              ),
            ],
          ),
          accountBalancesProvider.overrideWith(
            (ref) async => const [
              AccountBalance(
                account: AccountModel(id: 1, name: 'BCA'),
                balance: 500000,
              ),
            ],
          ),
          accountBalancesUntilProvider.overrideWith(
            (ref, date) async => [
              AccountBalance(
                account: const AccountModel(id: 1, name: 'BCA'),
                balance: date == '2020-01-30' ? 200000 : -1,
              ),
            ],
          ),
          categoriesProvider.overrideWith(
            (ref) async => const [
              CategoryModel(id: 1, name: 'Meal', type: 'expense'),
            ],
          ),
          budgetsForPeriodProvider.overrideWith((ref, periodId) async {
            budgetLoads++;
            return [
              if (hasBudget)
                const BudgetModel(periodId: 1, categoryId: 1, amount: 500000),
            ];
          }),
          savingsTargetProvider.overrideWith((ref, periodId) async => 0),
          periodSavingsProvider.overrideWith(
            (ref, period) async => (target: 0.0, saved: 0.0),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: GoRouter(
            routes: [
              GoRoute(path: '/', builder: (_, _) => const DashboardScreen()),
              GoRoute(
                path: AppRoutes.transactions,
                builder: (_, _) => const Scaffold(body: Text('HISTORY STUB')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  testWidgets('stacks header, allowance, accounts, budget and recent', (
    tester,
  ) async {
    await pump(tester);

    final order = [
      'This period',
      "Today's allowance",
      'Accounts · 1',
      'Budget · 1',
      'RECENT',
    ].map((text) => top(tester, text)).toList();
    expect(order, [...order]..sort());
    expect(find.text('Rp 150.000 / day'), findsOneWidget);
    expect(find.text('250k / 500k'), findsOneWidget);
    expect(find.text('BCA'), findsNothing);
    expect(find.text('EXPENSES BY CATEGORY'), findsNothing);
    expect(find.textContaining('SPENT'), findsNothing);
  });

  testWidgets('only a finished period shows its closing balances', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Accounts · 1'), findsOneWidget);
    expect(find.textContaining('at '), findsNothing);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(DashboardScreen)),
    );
    container
        .read(selectedPeriodProvider.notifier)
        .state = const SpecificPeriod(
      SalaryPeriodModel(
        id: 2,
        name: 'Finished',
        startDate: '2020-01-01',
        endDate: '2020-01-30',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Period result'), findsOneWidget);
    expect(find.text('at 30 Jan'), findsOneWidget);
    container.read(balanceHiddenProvider.notifier).state = false;
    await tester.pumpAndSettle();
    expect(find.text('Rp 200.000'), findsOneWidget);

    container.read(selectedPeriodProvider.notifier).state = const AllPeriods();
    await tester.pumpAndSettle();
    expect(find.textContaining('at '), findsNothing);
    expect(find.text('Rp 500.000'), findsOneWidget);
  });

  testWidgets('History › past midnight opens the new day', (tester) async {
    var clock = DateTime(2026, 12, 26);
    await pump(tester, today: () => clock);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DashboardScreen)),
    );
    expect(container.read(rangeFilterProvider).anchor, clock);

    clock = DateTime(2026, 12, 27);
    await tester.tap(find.text('History ›'));
    await tester.pumpAndSettle();

    expect(find.text('HISTORY STUB'), findsOneWidget);
    expect(container.read(rangeFilterProvider).anchor, clock);
  });

  group('History ›', () {
    const ended = SalaryPeriodModel(
      id: 2,
      name: 'Finished',
      startDate: '2026-11-27',
      endDate: '2026-12-25',
    );

    Future<ProviderContainer> open(
      WidgetTester tester,
      PeriodSelection selection, {
      RangeFilter? range,
    }) async {
      await pump(tester, today: () => DateTime(2026, 12, 26));
      final container = ProviderScope.containerOf(
        tester.element(find.byType(DashboardScreen)),
      );
      if (range != null) {
        container.read(rangeFilterProvider.notifier).state = range;
      }
      container.read(selectedPeriodProvider.notifier).state = selection;
      await tester.pumpAndSettle();
      await tester.tap(find.text('History ›'));
      await tester.pumpAndSettle();
      expect(find.text('HISTORY STUB'), findsOneWidget);
      return container;
    }

    testWidgets('opens the finished period shown on Home', (tester) async {
      final container = await open(tester, const SpecificPeriod(ended));
      final range = container.read(rangeFilterProvider);
      expect(range, RangeFilter.period(ended));
      expect(HistoryRangeChoice.of(range), HistoryRangeChoice.period);
      expect(historyRangeLabel(range), '27 Nov – 25 Dec');
    });

    testWidgets('opens today from a running period', (tester) async {
      final container = await open(
        tester,
        const SpecificPeriod(
          SalaryPeriodModel(
            id: 3,
            name: 'Running',
            startDate: '2026-12-26',
            endDate: '2027-01-25',
          ),
        ),
      );
      expect(
        container.read(rangeFilterProvider),
        RangeFilter(unit: RangeUnit.day, anchor: DateTime(2026, 12, 26)),
      );
    });

    testWidgets('keeps a picked range from other selections', (tester) async {
      final month = RangeFilter(
        unit: RangeUnit.month,
        anchor: DateTime(2026, 12, 26),
      );
      final container = await open(tester, const AllPeriods(), range: month);
      expect(container.read(rangeFilterProvider), month);
    });
  });

  testWidgets('header has the brand and the period selector, no lock', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('~\$ coinsole.log'), findsOneWidget);
    expect(find.byType(PeriodSelector), findsOneWidget);
    expect(find.byIcon(Pixel.lock), findsNothing);
    expect(find.text('PERIOD'), findsNothing);
    expect(
      tester.getTopLeft(find.text('~\$ coinsole.log')).dx,
      lessThan(tester.getTopLeft(find.byType(PeriodSelector)).dx),
    );
  });

  testWidgets('Home margin is 22 at 390 points', (tester) async {
    await pump(tester, size: const Size(390, 1400));

    expect(tester.getTopLeft(find.text('~\$ coinsole.log')).dx, 22);
    expect(tester.getTopRight(find.byType(PeriodSelector)).dx, 390 - 22);
    expect(tester.getTopLeft(find.text("Today's allowance")).dx, 22);
  });

  testWidgets('header does not overflow at 320 points', (tester) async {
    // Semua kartu Home (termasuk Accounts, Budget, Recent) tanpa overflow.
    final original = FlutterError.onError;
    final mine = <String>[];
    FlutterError.onError = (details) {
      final text = details.toString();
      mine.add(text);
    };
    try {
      await pump(tester, size: const Size(320, 1400));
    } finally {
      FlutterError.onError = original;
    }

    expect(mine, isEmpty);
    final brand = find.text('~\$ coinsole.log');
    final selector = tester.getRect(find.byType(PeriodSelector));
    expect(tester.getRect(brand).right, lessThanOrEqualTo(selector.left));
    expect(selector.right, lessThanOrEqualTo(320 - 22 + 0.5));
    expect(
      tester.getRect(brand).height,
      lessThan(30),
      reason: 'brand stays on one line',
    );
  });

  test('other screens keep the global screen margin', () {
    expect(AppSpacing.screen, const EdgeInsets.symmetric(horizontal: 16));
    expect(homeMargin, 22);
  });

  testWidgets('pull to refresh loads the budgets again', (tester) async {
    await pump(tester);
    expect(budgetLoads, 1);

    await tester.fling(find.byType(ListView), const Offset(0, 500), 1000);
    await tester.pumpAndSettle();

    expect(budgetLoads, 2);
  });

  testWidgets('a failing budget section leaves the allowance in place', (
    tester,
  ) async {
    expensesFail = true;
    await pump(tester);

    expect(find.text('Rp 150.000 / day'), findsOneWidget);
    expect(find.text('Budget · 1'), findsNothing);

    expensesFail = false;
    await tester.tap(find.text('TRY AGAIN'));
    await tester.pumpAndSettle();

    expect(find.text('Budget · 1'), findsOneWidget);
  });

  testWidgets('SET BUDGET on Home opens the sheet for the current period', (
    tester,
  ) async {
    hasBudget = false;
    await pump(tester);

    await tester.tap(find.text('SET BUDGET'));
    await tester.pumpAndSettle();

    expect(find.text('BUDGET · THIS PERIOD'), findsOneWidget);
    expect(find.text('SAVE BUDGET'), findsOneWidget);
  });
}
