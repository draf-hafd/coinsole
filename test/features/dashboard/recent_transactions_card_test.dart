import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/features/dashboard/presentation/screens/widgets/recent_transaction_row.dart';
import 'package:coinsole/features/dashboard/presentation/screens/widgets/recent_transactions_card.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';

TransactionModel _tx({
  String type = 'expense',
  double amount = 67000,
  String date = '2026-06-12',
  String? description,
  String? category,
  String? account,
  String? toAccount,
}) => TransactionModel(
  id: 1,
  transactionDate: date,
  transactionType: type,
  amount: amount,
  description: description,
  categoryName: category,
  accountName: account,
  toAccountName: toAccount,
);

Future<void> _pumpRow(WidgetTester t, TransactionModel tx) => t.pumpWidget(
  MaterialApp(
    home: Scaffold(body: RecentTransactionRow(transaction: tx)),
  ),
);

Color _color(WidgetTester t, String text) =>
    t.widget<Text>(find.text(text)).style!.color!;

void main() {
  testWidgets('expense with description: title · dd/MM, category · account', (
    t,
  ) async {
    await _pumpRow(
      t,
      _tx(description: 'Ramen', category: 'Meal', account: 'DANA'),
    );
    expect(find.text('Ramen · 12/06'), findsOneWidget);
    expect(find.text('Meal · DANA'), findsOneWidget);
    expect(find.text('-67.000'), findsOneWidget);
    expect(_color(t, '-67.000'), AppColors.textPrimary);
  });

  testWidgets('without description: category as title, account below', (
    t,
  ) async {
    await _pumpRow(
      t,
      _tx(date: '2026-06-11', category: 'Coffee', account: 'GoPay'),
    );
    expect(find.text('Coffee · 11/06'), findsOneWidget);
    expect(find.text('GoPay'), findsOneWidget);
  });

  testWidgets('transfer: route title and no sign', (t) async {
    await _pumpRow(
      t,
      _tx(
        type: 'transfer',
        amount: 500000,
        date: '2026-06-10',
        account: 'BCA',
        toAccount: 'DANA',
      ),
    );
    expect(find.text('BCA → DANA · 10/06'), findsOneWidget);
    expect(find.text('500.000'), findsOneWidget);
    expect(_color(t, '500.000'), AppColors.textSecondary);
  });

  testWidgets('income: plus sign in green', (t) async {
    await _pumpRow(
      t,
      _tx(
        type: 'income',
        amount: 12500000,
        date: '2026-11-25',
        category: 'Salary',
        account: 'BCA',
      ),
    );
    expect(find.text('+12.500.000'), findsOneWidget);
    expect(_color(t, '+12.500.000'), AppColors.income);
  });

  testWidgets('adjustment: signed amount in secondary', (t) async {
    await _pumpRow(t, _tx(type: 'adjustment', amount: -2000, account: 'Cash'));
    expect(find.text('Adjustment · 12/06'), findsOneWidget);
    expect(find.text('-2.000'), findsOneWidget);
    expect(_color(t, '-2.000'), AppColors.textSecondary);
  });

  testWidgets('card: title, History link, dash line, three rows', (t) async {
    var opened = 0;
    t.view.physicalSize = const Size(320, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RecentTransactionsCard(
            onHistory: () => opened++,
            items: [
              _tx(description: 'Ramen', category: 'Meal', account: 'DANA'),
              _tx(description: 'Kopi', category: 'Coffee', account: 'GoPay'),
              _tx(description: 'Nasi uduk', category: 'Meal', account: 'Cash'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('RECENT'), findsOneWidget);
    expect(find.byKey(const ValueKey('receipt-dash')), findsOneWidget);
    expect(find.byType(RecentTransactionRow), findsNWidgets(3));
    expect(t.takeException(), isNull);
    await t.tap(find.text('History ›'));
    expect(opened, 1);
  });

  testWidgets('real widths: History hugs text, amount sits at right edge', (
    t,
  ) async {
    t.view.physicalSize = const Size(390, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RecentTransactionsCard(
            onHistory: () {},
            items: [
              _tx(description: 'Ramen', category: 'Meal', account: 'DANA'),
            ],
          ),
        ),
      ),
    );
    final card = t.getRect(find.byType(RecentTransactionsCard));
    final link = t.getRect(
      find.ancestor(of: find.text('History ›'), matching: find.byType(InkWell)),
    );
    expect(link.width, lessThan(100));
    expect(link.right, closeTo(card.right - 16, 0.5));
    expect(
      t.getRect(find.text('-67.000')).right,
      closeTo(card.right - 16, 0.5),
    );
    expect(
      t.getSize(find.byKey(const ValueKey('receipt-dash'))).width,
      card.width - 32,
    );
  });
}
