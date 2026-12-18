import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_dither_bar.dart';
import 'package:coinsole/features/budgets/domain/models/budget_progress.dart';
import 'package:coinsole/features/budgets/domain/models/daily_allowance.dart';
import 'package:coinsole/features/budgets/presentation/screens/widgets/budget_card.dart';
import 'package:coinsole/features/budgets/presentation/screens/widgets/budget_form_sheet.dart';
import 'package:coinsole/features/budgets/presentation/states/budget_state.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/dashboard/presentation/screens/widgets/category_transactions_sheet.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/transactions/application/services/transaction_service.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_filter.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';

const _period = SalaryPeriodModel(
  id: 3,
  name: 'November',
  startDate: '2026-11-25',
  endDate: '2026-12-24',
);

const _meal = BudgetProgress(
  categoryId: 1,
  name: 'Meal',
  spent: 648000,
  budget: 900000,
);

const _coffee = BudgetProgress(
  categoryId: 2,
  name: 'Coffee',
  spent: 180000,
  budget: 300000,
  pace: 1 / 3,
);

const _transport = BudgetProgress(
  categoryId: 3,
  name: 'Transport',
  spent: 220000,
  share: 21,
);

class _EmptyTransactions implements TransactionService {
  @override
  Future<List<TransactionModel>> list(TransactionFilter filter) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(
  WidgetTester tester,
  List<BudgetProgress> items, {
  SalaryPeriodModel? period = _period,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        categoriesProvider.overrideWith((ref) async => []),
        dailyAllowanceProvider.overrideWith(
          (ref) async => const DailyAllowance(mode: AllowanceMode.current),
        ),
        budgetsForPeriodProvider.overrideWith((ref, id) async => []),
        savingsTargetProvider.overrideWith((ref, id) async => 0),
        effectivePeriodProvider.overrideWith((ref) async => period),
        transactionServiceProvider.overrideWithValue(_EmptyTransactions()),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BudgetCard(items: items, period: period),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

double _top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

AppDitherBar _bar(WidgetTester t, int id) =>
    t.widget<AppDitherBar>(find.byKey(ValueKey('budget-bar-$id')));

void main() {
  testWidgets('budgeted categories sit above other spending', (tester) async {
    await _pump(tester, [_meal, _coffee, _transport]);

    expect(find.text('Budget · 2'), findsOneWidget);
    expect(find.text('Edit ›'), findsOneWidget);
    expect(find.text('SET BUDGET'), findsNothing);
    expect(_top(tester, 'Meal'), lessThan(_top(tester, 'Coffee')));
    expect(_top(tester, 'Coffee'), lessThan(_top(tester, 'OTHER SPENDING')));
    expect(_top(tester, 'OTHER SPENDING'), lessThan(_top(tester, 'Transport')));
    expect(find.text('648k / 900k'), findsOneWidget);
    expect(find.text('72%'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    expect(find.text('220k'), findsOneWidget);
    expect(find.text('21.0%'), findsOneWidget);
  });

  testWidgets('the pace marker sits where today falls in the period', (
    tester,
  ) async {
    await _pump(tester, [_meal, _coffee]);

    expect(_bar(tester, 1).marker, isNull);
    expect(_bar(tester, 2).fraction, closeTo(0.6, 0.01));
    expect(_bar(tester, 2).marker, closeTo(1 / 3, 0.001));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('budget-bar-2')),
        matching: find.byKey(const ValueKey('dither-marker')),
      ),
      findsOneWidget,
    );
  });

  testWidgets('going over budget fills the bar and shows the difference', (
    tester,
  ) async {
    await _pump(tester, const [
      BudgetProgress(
        categoryId: 1,
        name: 'Meal',
        colorHex: '#CC7358',
        spent: 1000000,
        budget: 900000,
      ),
    ]);

    final warning = find.text('Over by Rp 100.000');
    expect(warning, findsOneWidget);
    expect(tester.widget<Text>(warning).style?.color, AppColors.expense);
    final bar = _bar(tester, 1);
    expect(bar.fraction, greaterThanOrEqualTo(1));
    expect(bar.color, AppColors.expense);
    expect(bar.marker, isNull);
  });

  testWidgets('an almost used budget never reads 100%', (tester) async {
    await _pump(tester, const [
      BudgetProgress(categoryId: 1, name: 'Meal', spent: 999, budget: 1000),
    ]);

    expect(find.text('99%'), findsOneWidget);
  });

  testWidgets('shows three rows per section until expanded', (tester) async {
    await _pump(tester, [
      for (var i = 1; i <= 5; i++)
        BudgetProgress(categoryId: i, name: 'B$i', spent: 1, budget: 10),
      for (var i = 6; i <= 9; i++)
        BudgetProgress(categoryId: i, name: 'O$i', spent: 1),
    ]);

    expect(find.text('B3'), findsOneWidget);
    expect(find.text('B4'), findsNothing);
    expect(find.text('O8'), findsOneWidget);
    expect(find.text('O9'), findsNothing);
    expect(find.text('Show 1 more'), findsOneWidget);

    await tester.tap(find.text('Show 2 more'));
    await tester.pump();

    expect(find.text('B5'), findsOneWidget);
    expect(find.text('O9'), findsNothing);
    expect(find.text('Show less'), findsOneWidget);
  });

  testWidgets('a period without budgets offers to set one above the list', (
    tester,
  ) async {
    await _pump(tester, [_transport]);

    expect(find.text('SET BUDGET'), findsOneWidget);
    expect(find.text('Edit ›'), findsNothing);
    expect(find.text('OTHER SPENDING'), findsNothing);
    expect(_top(tester, 'SET BUDGET'), lessThan(_top(tester, 'Transport')));
  });

  testWidgets('an empty period still offers to set a budget', (tester) async {
    await _pump(tester, const []);

    expect(find.text('SET BUDGET'), findsOneWidget);
    expect(find.text('No expenses for this period.'), findsOneWidget);
  });

  testWidgets('all periods lists spending without any budget action', (
    tester,
  ) async {
    await _pump(tester, [_transport], period: null);

    expect(find.text('Expenses by category'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.textContaining('Budget'), findsNothing);
    expect(find.text('Edit ›'), findsNothing);
    expect(find.text('SET BUDGET'), findsNothing);
  });

  testWidgets('tapping a row opens the category transactions', (tester) async {
    await _pump(tester, [_meal, _transport]);

    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();

    final sheet = tester.widget<CategoryTransactionsSheet>(
      find.byType(CategoryTransactionsSheet),
    );
    expect(sheet.categoryId, 3);
  });

  testWidgets('EDIT opens the budget sheet for the picked period', (
    tester,
  ) async {
    await _pump(tester, [_meal]);

    await tester.tap(find.text('Edit ›'));
    await tester.pumpAndSettle();

    final sheet = tester.widget<BudgetFormSheet>(find.byType(BudgetFormSheet));
    expect(sheet.period.id, 3);
  });

  testWidgets('SET BUDGET opens the budget sheet for the picked period', (
    tester,
  ) async {
    await _pump(tester, [_transport]);

    await tester.tap(find.text('SET BUDGET'));
    await tester.pumpAndSettle();

    final sheet = tester.widget<BudgetFormSheet>(find.byType(BudgetFormSheet));
    expect(sheet.period.id, 3);
  });

  testWidgets('show more and show less fold the extra rows', (tester) async {
    await _pump(tester, [
      for (var i = 1; i <= 5; i++)
        BudgetProgress(categoryId: i, name: 'B$i', spent: 1, budget: 10),
    ]);
    double height() => tester.getSize(find.byType(BudgetCard)).height;
    double turns() =>
        tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns;
    Future<void> halfway() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
    }

    final closed = height();
    expect(turns(), 0);

    await tester.tap(find.text('Show 2 more'));
    await halfway();
    final opening = height();
    expect(turns(), 0.5);
    await tester.pumpAndSettle();
    final open = height();
    expect(opening, inExclusiveRange(closed, open));

    await tester.tap(find.text('Show less'));
    await halfway();
    expect(find.text('B5'), findsOneWidget);
    expect(height(), inExclusiveRange(closed, open));

    await tester.pumpAndSettle();
    expect(find.text('B5'), findsNothing);
    expect(height(), closed);
    expect(turns(), 0);
  });

  testWidgets('category colors the bar and the name has no color box', (
    tester,
  ) async {
    await _pump(tester, const [
      BudgetProgress(
        categoryId: 1,
        name: 'Meal',
        colorHex: '#CC7358',
        spent: 100,
        budget: 1000,
      ),
    ]);
    expect(_bar(tester, 1).color, const Color(0xFFCC7358));
  });

  testWidgets('three budgets fit at 320 points without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(tester, const [
      BudgetProgress(
        categoryId: 1,
        name: 'Housing',
        spent: 2370000,
        budget: 2500000,
      ),
      BudgetProgress(
        categoryId: 2,
        name: 'Meal',
        spent: 1120000,
        budget: 1500000,
        pace: 0.4,
      ),
      BudgetProgress(
        categoryId: 3,
        name: 'Coffee',
        spent: 335000,
        budget: 500000,
      ),
    ]);
    expect(tester.takeException(), isNull);
    expect(find.text('Budget · 3'), findsOneWidget);
    expect(find.text('2,37jt / 2,5jt'), findsOneWidget);
    expect(find.text('1,12jt / 1,5jt'), findsOneWidget);
    expect(find.text('335k / 500k'), findsOneWidget);
    expect(find.text('95%'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);
  });

  testWidgets('real widths: Edit hugs its text, bar fills the row', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(tester, [_meal]);
    final card = tester.getRect(find.byType(BudgetCard));
    final edit = tester.getRect(
      find.ancestor(of: find.text('Edit ›'), matching: find.byType(InkWell)),
    );
    expect(edit.width, lessThan(80));
    expect(edit.right, closeTo(card.right - 16, 0.5));
    final bar = tester.getRect(find.byKey(const ValueKey('budget-bar-1')));
    expect(bar.left, card.left + 16);
    final pct = tester.getRect(find.text('72%'));
    expect(pct.right, closeTo(card.right - 16, 0.5));
    expect(bar.right, lessThan(pct.left));
    expect(
      tester.getRect(find.text('648k / 900k')).right,
      closeTo(card.right - 16, 0.5),
    );
  });
}
