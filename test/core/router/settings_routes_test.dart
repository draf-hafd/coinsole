import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/core/widgets/app_command_bar.dart';
import 'package:coinsole/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/budgets/domain/models/daily_allowance.dart';
import 'package:coinsole/features/budgets/presentation/states/budget_state.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/presentation/screens/categories_screen.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/dashboard/domain/models/transaction_summary.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/screens/salary_periods_screen.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pixelarticons/pixel.dart';

Widget _app() {
  final router = GoRouter(
    initialLocation: AppRoutes.settings,
    routes: [
      ...settingsChildRoutes,
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          for (final path in [
            AppRoutes.dashboard,
            AppRoutes.transactions,
            AppRoutes.chart,
          ])
            StatefulShellBranch(
              routes: [
                GoRoute(path: path, builder: (_, _) => const SizedBox()),
              ],
            ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, _) => Scaffold(
                  body: Column(
                    children: [
                      const Text('HUB'),
                      TextButton(
                        onPressed: () => context.push(AppRoutes.salaryPeriods),
                        child: const Text('go periods'),
                      ),
                      TextButton(
                        onPressed: () => context.push(AppRoutes.categories),
                        child: const Text('go categories'),
                      ),
                      TextButton(
                        onPressed: () => context.push(AppRoutes.accounts),
                        child: const Text('go accounts'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      dailyAllowanceProvider.overrideWith(
        (ref) async => const DailyAllowance(
          mode: AllowanceMode.current,
          basis: 1000,
          spent: 500,
          perDay: 100,
        ),
      ),
      dashboardSummaryProvider.overrideWith(
        (ref) async => const TransactionSummary(
          totalIncome: 0,
          totalExpense: 0,
          balance: 0,
          transactionCount: 0,
        ),
      ),
      salaryPeriodProvider.overrideWith(
        (ref) async => const <SalaryPeriodModel>[],
      ),
      categoriesProvider.overrideWith((ref) async => const <CategoryModel>[]),
      accountsProvider.overrideWith((ref) async => const <AccountModel>[]),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  Future<void> check(
    WidgetTester tester,
    String button,
    Type screen,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.text('HUB'), findsOneWidget);

    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
    expect(find.byType(screen), findsOneWidget);
    // Sub-view berada di luar shell: bar perintah tidak tampil.
    expect(find.byType(AppCommandBar), findsNothing);

    await tester.tap(find.byIcon(Pixel.arrowleft));
    await tester.pumpAndSettle();
    expect(find.text('HUB'), findsOneWidget);
    expect(find.byType(screen), findsNothing);
    // Hub tetap berbar perintah dengan tab Settings (indeks 3) aktif.
    expect(find.byType(AppCommandBar), findsOneWidget);
    expect(
      tester.widget<AppCommandBar>(find.byType(AppCommandBar)).currentIndex,
      3,
    );
  }

  testWidgets('rute salary-periods membuka layarnya dan kembali ke hub', (
    tester,
  ) => check(tester, 'go periods', SalaryPeriodsScreen));

  testWidgets('rute categories membuka layarnya dan kembali ke hub', (
    tester,
  ) => check(tester, 'go categories', CategoriesScreen));

  testWidgets('rute accounts membuka layarnya dan kembali ke hub', (
    tester,
  ) => check(tester, 'go accounts', AccountsScreen));
}
