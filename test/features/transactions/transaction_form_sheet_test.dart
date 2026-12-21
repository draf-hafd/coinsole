import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/core/widgets/app_numpad.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/transaction_form_sheet.dart';

class _FakeTransactions extends TransactionsController {
  _FakeTransactions({this.ok = true});

  bool ok;
  Map<String, Object?>? editCall;
  Map<String, Object?>? transferCall;
  int? deletedId;

  @override
  Future<List<TransactionModel>> build() async => const [];

  void _fail(String message) {
    state = AsyncError<List<TransactionModel>>(
      Failure(message: message),
      StackTrace.empty,
    ).copyWithPrevious(state);
  }

  @override
  Future<bool> edit({
    required int id,
    required String transactionDate,
    required String transactionType,
    required double amount,
    int? categoryId,
    String? description,
    int? accountId,
  }) async {
    editCall = {
      'id': id,
      'date': transactionDate,
      'type': transactionType,
      'amount': amount,
      'categoryId': categoryId,
      'description': description,
      'accountId': accountId,
    };
    if (!ok) _fail('Save exploded');
    return ok;
  }

  @override
  Future<bool> editTransfer({
    required int id,
    required String transactionDate,
    required double amount,
    required int? fromAccountId,
    required int? toAccountId,
    double fee = 0,
    String? description,
  }) async {
    transferCall = {
      'id': id,
      'date': transactionDate,
      'amount': amount,
      'from': fromAccountId,
      'to': toAccountId,
      'fee': fee,
      'description': description,
    };
    if (!ok) _fail('Save exploded');
    return ok;
  }

  @override
  Future<bool> delete(int id) async {
    deletedId = id;
    if (!ok) _fail('Delete exploded');
    return ok;
  }
}

const _bca = AccountModel(id: 1, name: 'BCA', color: '#4A90D9');
const _gopay = AccountModel(id: 2, name: 'GoPay', color: '#2EA043');
const _old = AccountModel(id: 3, name: 'Old', isArchived: true);

const _meal = CategoryModel(
  id: 1,
  name: 'Meal',
  color: '#F06464',
  type: 'expense',
);
const _salary = CategoryModel(
  id: 2,
  name: 'Salary',
  color: '#2EA043',
  type: 'income',
);
const _misc = CategoryModel(
  id: 3,
  name: 'Misc',
  color: '#8C8C7B',
  type: 'both',
);
const _adminFee = CategoryModel(
  id: 4,
  name: 'Admin Fee',
  color: '#8C8C7B',
  type: 'expense',
);
const _categories = [_meal, _salary, _misc, _adminFee];

const _expense = TransactionModel(
  id: 7,
  transactionDate: '2026-12-06',
  transactionType: 'expense',
  amount: 67000,
  categoryId: 1,
  accountId: 2,
  description: 'Ramen',
);

const _income = TransactionModel(
  id: 8,
  transactionDate: '2026-12-06',
  transactionType: 'income',
  amount: 8000000,
  categoryId: 2,
  accountId: 1,
);

const _transfer = TransactionModel(
  id: 9,
  transactionDate: '2026-06-11',
  transactionType: 'transfer',
  amount: 500000,
  accountId: 1,
  toAccountId: 2,
  feeAmount: 2500,
  description: 'Top up bulanan',
);

const _legacy = TransactionModel(
  id: 10,
  transactionDate: '2026-07-01',
  transactionType: 'expense',
  amount: 12000,
  categoryId: 1,
);

TransactionFormResult? _result;
bool _closed = false;

Future<_FakeTransactions> _open(
  WidgetTester tester,
  TransactionModel existing, {
  List<AccountModel> accounts = const [_bca, _gopay],
  List<CategoryModel> categories = _categories,
  bool ok = true,
  Size size = const Size(390, 844),
  double keyboard = 0,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  _result = null;
  _closed = false;
  final fake = _FakeTransactions(ok: ok);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        categoriesProvider.overrideWith((ref) async => categories),
        accountsProvider.overrideWith((ref) async => accounts),
        transactionsControllerProvider.overrideWith(() => fake),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () async {
                  _result = await TransactionFormSheet.show(
                    context,
                    existing: existing,
                  );
                  _closed = true;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  if (keyboard > 0) {
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();
  }
  return fake;
}

Finder _row(String key) => find.byKey(ValueKey(key));

Finder _in(String key, String text) =>
    find.descendant(of: _row(key), matching: find.text(text));

Future<void> _pickFromList(
  WidgetTester tester,
  String rowKey,
  String item,
) async {
  await tester.tap(_row(rowKey));
  await tester.pumpAndSettle();
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

Future<void> _openTypeMenu(WidgetTester tester) async {
  await tester.tap(_row('row-type'));
  await tester.pump();
  await tester.pump();
}

Future<void> _chooseType(WidgetTester tester, String type) async {
  await _openTypeMenu(tester);
  await tester.tap(find.byKey(ValueKey('type-option-$type')));
  await tester.pumpAndSettle();
}

Finder _swatch(Finder within, Color color) => find.descendant(
  of: within,
  matching: find.byWidgetPredicate((w) => w is Container && w.color == color),
);

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.text('Save Changes'));
  await tester.pumpAndSettle();
}

String _snack(WidgetTester tester) => tester
    .widget<Text>(
      find
          .descendant(of: find.byType(SnackBar), matching: find.byType(Text))
          .first,
    )
    .data!;

void main() {
  group('structure', () {
    testWidgets('an expense shows header, open hero and ledger', (
      tester,
    ) async {
      await _open(tester, _expense);
      expect(find.text('Edit entry'), findsOneWidget);
      expect(find.byType(AppSheetDeleteAction), findsOneWidget);
      expect(find.text('− Rp 67.000'), findsOneWidget);
      expect(find.text('Ramen'), findsOneWidget);
      expect(_in('row-type', 'Expense'), findsOneWidget);
      expect(_in('row-account', 'GoPay'), findsOneWidget);
      expect(_in('row-category', 'Meal'), findsOneWidget);
      expect(_in('row-date', '6 Dec 2026'), findsOneWidget);
      expect(find.text('Save Changes'), findsOneWidget);
      expect(find.text('Cancel'), findsNothing);
    });

    testWidgets('an income shows a plus sign and Income type', (tester) async {
      await _open(tester, _income);
      expect(find.text('+ Rp 8.000.000'), findsOneWidget);
      expect(_in('row-type', 'Income'), findsOneWidget);
    });

    testWidgets('an empty description shows the dim placeholder', (
      tester,
    ) async {
      await _open(tester, _income);
      expect(find.text('Add description...'), findsOneWidget);
    });

    testWidgets('a transfer shows From, To, Admin fee and Date only', (
      tester,
    ) async {
      await _open(tester, _transfer);
      expect(find.text('Edit transfer'), findsOneWidget);
      expect(find.text('→ Rp 500.000'), findsOneWidget);
      expect(find.text('Top up bulanan'), findsOneWidget);
      expect(_in('row-from', 'BCA'), findsOneWidget);
      expect(_in('row-to', 'GoPay'), findsOneWidget);
      expect(_in('row-fee', 'Rp 2.500'), findsOneWidget);
      expect(_in('row-date', '11 Jun 2026'), findsOneWidget);
      expect(_row('row-type'), findsNothing);
      expect(_row('row-category'), findsNothing);
    });

    testWidgets('a transfer without a fee shows a dash', (tester) async {
      await _open(
        tester,
        const TransactionModel(
          id: 11,
          transactionDate: '2026-06-11',
          transactionType: 'transfer',
          amount: 1000,
          accountId: 1,
          toAccountId: 2,
        ),
      );
      expect(_in('row-fee', '—'), findsOneWidget);
    });

    testWidgets('a legacy transaction without an account shows No account', (
      tester,
    ) async {
      await _open(tester, _legacy);
      expect(_in('row-account', 'No account'), findsOneWidget);
    });

    testWidgets('an archived account in use stays shown', (tester) async {
      await _open(
        tester,
        const TransactionModel(
          id: 12,
          transactionDate: '2026-07-01',
          transactionType: 'expense',
          amount: 12000,
          categoryId: 1,
          accountId: 3,
        ),
        accounts: const [_bca, _old],
      );
      expect(_in('row-account', 'Old'), findsOneWidget);
    });
  });

  group('pickers', () {
    testWidgets('the account list offers active accounts only', (tester) async {
      await _open(tester, _expense, accounts: const [_bca, _gopay, _old]);
      await tester.tap(_row('row-account'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('picker-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('picker-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('picker-3')), findsNothing);
    });

    testWidgets('the account list keeps the archived account in use', (
      tester,
    ) async {
      await _open(
        tester,
        const TransactionModel(
          id: 12,
          transactionDate: '2026-07-01',
          transactionType: 'expense',
          amount: 12000,
          categoryId: 1,
          accountId: 3,
        ),
        accounts: const [_bca, _gopay, _old],
      );
      await tester.tap(_row('row-account'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('picker-3')), findsOneWidget);
      expect(find.byKey(const ValueKey('picker-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('picker-2')), findsOneWidget);
    });

    testWidgets('a legacy transaction can keep No account in the list', (
      tester,
    ) async {
      await _open(tester, _legacy);
      await tester.tap(_row('row-account'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('picker--1')), findsOneWidget);
    });

    testWidgets('choosing an account updates the row', (tester) async {
      await _open(tester, _expense);
      await _pickFromList(tester, 'row-account', 'BCA');
      expect(_in('row-account', 'BCA'), findsOneWidget);
    });

    testWidgets('the To list never offers the From account', (tester) async {
      await _open(tester, _transfer);
      await tester.tap(_row('row-to'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('picker-1')), findsNothing);
      expect(find.byKey(const ValueKey('picker-2')), findsOneWidget);
    });

    testWidgets('the category list matches the type and skips Admin Fee', (
      tester,
    ) async {
      await _open(tester, _expense);
      await tester.tap(_row('row-category'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('picker-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('picker-3')), findsOneWidget);
      expect(find.byKey(const ValueKey('picker-2')), findsNothing);
      expect(find.byKey(const ValueKey('picker-4')), findsNothing);
    });

    testWidgets('Type opens a small dropdown anchored under the row', (
      tester,
    ) async {
      await _open(tester, _expense);
      await _openTypeMenu(tester);
      final row = tester.getRect(_row('row-type'));
      final expense = tester.getRect(
        find.byKey(const ValueKey('type-option-expense')),
      );
      final income = tester.getRect(
        find.byKey(const ValueKey('type-option-income')),
      );
      expect(expense.top, greaterThanOrEqualTo(row.bottom));
      expect(income.top, greaterThanOrEqualTo(expense.bottom));
      expect(expense.width, lessThan(row.width));
      expect(find.byKey(const ValueKey('picker-1')), findsNothing);
      expect(find.byType(AppBottomSheetFrame), findsOneWidget);
    });

    testWidgets('the Type chevron flips while the dropdown is open', (
      tester,
    ) async {
      await _open(tester, _expense);
      double turns() => tester
          .widget<AnimatedRotation>(
            find.byKey(const ValueKey('row-type-chevron')),
          )
          .turns;
      expect(turns(), 0);
      await _openTypeMenu(tester);
      expect(turns(), 0.5);
      await tester.tap(find.byKey(const ValueKey('type-option-income')));
      await tester.pumpAndSettle();
      expect(turns(), 0);
      await _openTypeMenu(tester);
      expect(turns(), 0.5);
      await tester.tap(
        find.byKey(const ValueKey('popover-barrier')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(turns(), 0);
    });

    testWidgets('other chevrons never rotate', (tester) async {
      await _open(tester, _expense);
      final rotation = tester.widget<AnimatedRotation>(
        find.byKey(const ValueKey('row-account-chevron')),
      );
      expect(rotation.turns, 0);
    });

    testWidgets('the dropdown items carry red and green swatches', (
      tester,
    ) async {
      await _open(tester, _expense);
      await _openTypeMenu(tester);
      final expense = find.byKey(const ValueKey('type-option-expense'));
      final income = find.byKey(const ValueKey('type-option-income'));
      expect(_swatch(expense, AppColors.expense), findsOneWidget);
      expect(_swatch(income, AppColors.income), findsOneWidget);
      expect(
        find.descendant(of: expense, matching: find.text('Expense')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: income, matching: find.text('Income')),
        findsOneWidget,
      );
    });

    testWidgets('the Type value shows a red or green swatch', (tester) async {
      await _open(tester, _expense);
      expect(_swatch(_row('row-type'), AppColors.expense), findsOneWidget);
      expect(_swatch(_row('row-type'), AppColors.income), findsNothing);
      await _chooseType(tester, 'income');
      expect(_swatch(_row('row-type'), AppColors.income), findsOneWidget);
      expect(_swatch(_row('row-type'), AppColors.expense), findsNothing);
    });

    testWidgets('choosing closes the dropdown, tapping outside dismisses it', (
      tester,
    ) async {
      await _open(tester, _expense);
      await _chooseType(tester, 'income');
      expect(find.byKey(const ValueKey('type-option-income')), findsNothing);
      await _openTypeMenu(tester);
      await tester.tap(
        find.byKey(const ValueKey('popover-barrier')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('type-option-income')), findsNothing);
      expect(_in('row-type', 'Income'), findsOneWidget);
    });

    testWidgets('changing the type clears the category', (tester) async {
      await _open(tester, _expense);
      await _chooseType(tester, 'income');
      expect(_in('row-type', 'Income'), findsOneWidget);
      expect(find.text('+ Rp 67.000'), findsOneWidget);
      expect(_in('row-category', 'Select'), findsOneWidget);

      await tester.tap(_row('row-category'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('picker-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('picker-1')), findsNothing);
    });

    testWidgets('picking the same type keeps the category', (tester) async {
      await _open(tester, _expense);
      await _chooseType(tester, 'expense');
      expect(_in('row-category', 'Meal'), findsOneWidget);
    });

    testWidgets('the date picker changes the date', (tester) async {
      await _open(tester, _expense);
      await tester.tap(_row('row-date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('20'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(_in('row-date', '20 Dec 2026'), findsOneWidget);
    });
  });

  group('save', () {
    testWidgets('saving an entry calls edit and closes with saved', (
      tester,
    ) async {
      final fake = await _open(tester, _expense);
      await _save(tester);
      expect(fake.editCall, {
        'id': 7,
        'date': '2026-12-06',
        'type': 'expense',
        'amount': 67000.0,
        'categoryId': 1,
        'description': 'Ramen',
        'accountId': 2,
      });
      expect(_closed, isTrue);
      expect(_result, TransactionFormResult.saved);
    });

    testWidgets('saving an entry sends the edited fields', (tester) async {
      final fake = await _open(tester, _expense);
      await _chooseType(tester, 'income');
      await _pickFromList(tester, 'row-category', 'Salary');
      await _pickFromList(tester, 'row-account', 'BCA');
      await _save(tester);
      expect(fake.editCall!['type'], 'income');
      expect(fake.editCall!['categoryId'], 2);
      expect(fake.editCall!['accountId'], 1);
    });

    testWidgets('saving a transfer calls editTransfer with the fee', (
      tester,
    ) async {
      final fake = await _open(tester, _transfer);
      await _save(tester);
      expect(fake.transferCall, {
        'id': 9,
        'date': '2026-06-11',
        'amount': 500000.0,
        'from': 1,
        'to': 2,
        'fee': 2500.0,
        'description': 'Top up bulanan',
      });
      expect(fake.editCall, isNull);
      expect(_result, TransactionFormResult.saved);
    });

    testWidgets('a legacy transaction saves without an account', (
      tester,
    ) async {
      final fake = await _open(tester, _legacy);
      await _save(tester);
      expect(fake.editCall!['accountId'], isNull);
      expect(_result, TransactionFormResult.saved);
    });

    testWidgets('a transaction with an archived account saves unchanged', (
      tester,
    ) async {
      final fake = await _open(
        tester,
        const TransactionModel(
          id: 12,
          transactionDate: '2026-07-01',
          transactionType: 'expense',
          amount: 12000,
          categoryId: 1,
          accountId: 3,
        ),
        accounts: const [_bca, _old],
      );
      await _save(tester);
      expect(fake.editCall!['accountId'], 3);
    });

    testWidgets('a blank description is saved as null', (tester) async {
      final fake = await _open(tester, _income);
      await _save(tester);
      expect(fake.editCall!['description'], isNull);
    });

    testWidgets('a zero amount is rejected and the sheet stays', (
      tester,
    ) async {
      final fake = await _open(tester, _expense);
      await tester.tap(find.byKey(const ValueKey('hero-amount')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('amount-clear')));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pump();
      await _save(tester);
      expect(_snack(tester), 'Enter a valid amount');
      expect(fake.editCall, isNull);
      expect(_closed, isFalse);
    });

    testWidgets('an entry without a category is rejected', (tester) async {
      final fake = await _open(tester, _expense);
      await _chooseType(tester, 'income');
      await _save(tester);
      expect(_snack(tester), 'Please select a category first');
      expect(fake.editCall, isNull);
      expect(_closed, isFalse);
    });

    testWidgets('a transfer whose To was cleared is rejected', (tester) async {
      final fake = await _open(tester, _transfer);
      await _pickFromList(tester, 'row-from', 'GoPay');
      expect(_in('row-to', 'Select'), findsOneWidget);
      await _save(tester);
      expect(_snack(tester), 'Please select both accounts first');
      expect(fake.transferCall, isNull);
      expect(_closed, isFalse);
    });

    testWidgets('a failed save shows the message and keeps the sheet', (
      tester,
    ) async {
      final fake = await _open(tester, _expense, ok: false);
      await _save(tester);
      expect(fake.editCall, isNotNull);
      expect(_snack(tester), 'Save exploded');
      expect(_closed, isFalse);
      expect(find.text('− Rp 67.000'), findsOneWidget);
    });
  });

  group('delete', () {
    testWidgets('confirming deletes and closes with deleted', (tester) async {
      final fake = await _open(tester, _expense);
      await tester.tap(find.byType(AppSheetDeleteAction));
      await tester.pumpAndSettle();
      expect(find.text('Delete transaction?'), findsOneWidget);
      await tester.tap(find.text('DELETE'));
      await tester.pumpAndSettle();
      expect(fake.deletedId, 7);
      expect(_result, TransactionFormResult.deleted);
    });

    testWidgets('cancelling keeps the sheet open', (tester) async {
      final fake = await _open(tester, _expense);
      await tester.tap(find.byType(AppSheetDeleteAction));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CANCEL'));
      await tester.pumpAndSettle();
      expect(fake.deletedId, isNull);
      expect(_closed, isFalse);
      expect(find.text('Edit entry'), findsOneWidget);
    });

    testWidgets('a failed delete shows the message and keeps the sheet', (
      tester,
    ) async {
      await _open(tester, _expense, ok: false);
      await tester.tap(find.byType(AppSheetDeleteAction));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DELETE'));
      await tester.pumpAndSettle();
      expect(_snack(tester), 'Delete exploded');
      expect(_closed, isFalse);
    });
  });

  group('layout', () {
    void expectSaveVisible(
      WidgetTester tester,
      Size size, {
      double keyboard = 0,
    }) {
      expect(tester.takeException(), isNull);
      final rect = tester.getRect(find.byKey(const ValueKey('dock-save')));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(size.width));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.bottom, lessThanOrEqualTo(size.height - keyboard));
    }

    for (final size in const [Size(390, 844), Size(320, 568), Size(320, 480)]) {
      testWidgets('an expense fits ${size.width}x${size.height}', (
        tester,
      ) async {
        await _open(tester, _expense, size: size);
        expectSaveVisible(tester, size);
      });

      testWidgets('a transfer fits ${size.width}x${size.height}', (
        tester,
      ) async {
        await _open(tester, _transfer, size: size);
        expectSaveVisible(tester, size);
      });
    }

    testWidgets('long account and category names do not overflow at 320', (
      tester,
    ) async {
      await _open(
        tester,
        _expense,
        size: const Size(320, 568),
        accounts: const [
          AccountModel(id: 2, name: 'A very long account name that goes on'),
        ],
        categories: const [
          CategoryModel(
            id: 1,
            name: 'An equally long category name for overflow',
            color: '#F06464',
            type: 'expense',
          ),
        ],
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('inline editing', () {
    Future<void> keys(WidgetTester tester, List<String> ids) async {
      for (final id in ids) {
        await tester.tap(find.byKey(ValueKey('numpad-$id')));
        await tester.pump();
      }
    }

    Future<void> openAmount(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('hero-amount')));
      await tester.pump();
    }

    testWidgets('tapping the amount shows the numpad and dims the ledger', (
      tester,
    ) async {
      await _open(tester, _expense);
      await openAmount(tester);
      expect(find.byType(AppNumpad), findsOneWidget);
      expect(find.byKey(const ValueKey('dock-save')), findsNothing);
      expect(find.byKey(const ValueKey('block-cursor')), findsOneWidget);
      expect(find.byKey(const ValueKey('amount-clear')), findsOneWidget);
      final dimmed = tester
          .widgetList<Opacity>(find.byType(Opacity))
          .where((o) => o.opacity == 0.45);
      expect(dimmed, isNotEmpty);
    });

    testWidgets('the ledger ignores taps while editing', (tester) async {
      await _open(tester, _expense);
      await openAmount(tester);
      await tester.tap(_row('row-type'), warnIfMissed: false);
      await tester.pump();
      expect(find.byKey(const ValueKey('picker-1')), findsNothing);
    });

    testWidgets('7, 5, 000 over 67.000 gives 75.000 and Done restores', (
      tester,
    ) async {
      await _open(tester, _expense);
      await openAmount(tester);
      await keys(tester, ['7', '5', '000']);
      expect(find.text('− Rp 75.000'), findsOneWidget);
      await keys(tester, ['done']);
      expect(find.text('− Rp 75.000'), findsOneWidget);
      expect(find.byType(AppNumpad), findsNothing);
      expect(find.byKey(const ValueKey('dock-save')), findsOneWidget);
    });

    testWidgets('the first digit replaces the old value', (tester) async {
      await _open(tester, _expense);
      await openAmount(tester);
      await keys(tester, ['9']);
      expect(find.text('− Rp 9'), findsOneWidget);
      await keys(tester, ['1']);
      expect(find.text('− Rp 91'), findsOneWidget);
    });

    testWidgets('a utility acts on the current value before any digit', (
      tester,
    ) async {
      await _open(tester, _expense);
      await openAmount(tester);
      await keys(tester, ['000']);
      expect(find.text('− Rp 67.000.000'), findsOneWidget);
    });

    testWidgets('k and jt multiply what was typed', (tester) async {
      await _open(tester, _expense);
      await openAmount(tester);
      await keys(tester, ['7', '5', 'k']);
      expect(find.text('− Rp 75.000'), findsOneWidget);
      await keys(tester, ['jt']);
      expect(find.text('− Rp 75.000.000.000'), findsOneWidget);
    });

    testWidgets('the clear button empties and the next digit is new', (
      tester,
    ) async {
      await _open(tester, _expense);
      await openAmount(tester);
      await tester.tap(find.byKey(const ValueKey('amount-clear')));
      await tester.pump();
      expect(find.text('− Rp 0'), findsOneWidget);
      expect(find.byKey(const ValueKey('amount-clear')), findsNothing);
      await keys(tester, ['4']);
      expect(find.text('− Rp 4'), findsOneWidget);
    });

    testWidgets('backspace removes a digit', (tester) async {
      await _open(tester, _expense);
      await openAmount(tester);
      await keys(tester, ['backspace']);
      expect(find.text('− Rp 6.700'), findsOneWidget);
    });

    testWidgets('the edited amount is saved', (tester) async {
      final fake = await _open(tester, _expense);
      await openAmount(tester);
      await keys(tester, ['7', '5', '000', 'done']);
      await _save(tester);
      expect(fake.editCall!['amount'], 75000.0);
    });

    testWidgets('a cleared amount is rejected on save', (tester) async {
      final fake = await _open(tester, _expense);
      await openAmount(tester);
      await tester.tap(find.byKey(const ValueKey('amount-clear')));
      await keys(tester, ['done']);
      await _save(tester);
      expect(_snack(tester), 'Enter a valid amount');
      expect(fake.editCall, isNull);
    });

    testWidgets('tapping the description edits it with the system keyboard', (
      tester,
    ) async {
      final fake = await _open(tester, _expense);
      await tester.tap(find.byKey(const ValueKey('hero-description')));
      await tester.pump();
      expect(find.byKey(const ValueKey('description-editor')), findsOneWidget);
      expect(find.byType(AppNumpad), findsNothing);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('description-editor')),
          matching: find.byType(TextField),
        ),
        'Ramen pedas level 2',
      );
      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(find.text('Ramen pedas level 2'), findsOneWidget);
      await _save(tester);
      expect(fake.editCall!['description'], 'Ramen pedas level 2');
    });

    testWidgets('tapping Admin fee edits the fee with the numpad', (
      tester,
    ) async {
      final fake = await _open(
        tester,
        const TransactionModel(
          id: 11,
          transactionDate: '2026-06-11',
          transactionType: 'transfer',
          amount: 1000,
          accountId: 1,
          toAccountId: 2,
        ),
      );
      await tester.tap(_row('row-fee'));
      await tester.pump();
      expect(find.byType(AppNumpad), findsOneWidget);
      await keys(tester, ['2', '5', '00', 'done']);
      expect(_in('row-fee', 'Rp 2.500'), findsOneWidget);
      await _save(tester);
      expect(fake.transferCall!['fee'], 2500.0);
    });

    testWidgets('the first digit replaces an existing fee', (tester) async {
      await _open(tester, _transfer);
      await tester.tap(_row('row-fee'));
      await tester.pump();
      await keys(tester, ['1']);
      expect(find.text('Rp 1'), findsOneWidget);
    });

    testWidgets('the amount hero dims while the fee is edited', (tester) async {
      await _open(tester, _transfer);
      await tester.tap(_row('row-fee'));
      await tester.pump();
      final dimmed = tester
          .widgetList<Opacity>(find.byType(Opacity))
          .where((o) => o.opacity == 0.45);
      expect(dimmed, isNotEmpty);
    });

    for (final size in const [Size(390, 844), Size(320, 568), Size(320, 480)]) {
      testWidgets(
        'amount editing keeps the hero and numpad on ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
          await _open(tester, _expense, size: size);
          await openAmount(tester);
          expect(tester.takeException(), isNull);
          final numpad = tester.getRect(find.byType(AppNumpad));
          expect(numpad.left, 0);
          expect(numpad.right, size.width);
          expect(numpad.bottom, lessThanOrEqualTo(size.height));
          final hero = tester.getRect(
            find.byKey(const ValueKey('amount-editor')),
          );
          expect(hero.top, greaterThanOrEqualTo(0));
          expect(hero.bottom, lessThanOrEqualTo(numpad.top));
        },
      );

      testWidgets(
        'fee editing fits ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
          await _open(tester, _transfer, size: size);
          await tester.ensureVisible(_row('row-fee'));
          await tester.pump();
          await tester.tap(_row('row-fee'));
          await tester.pump();
          await tester.pump();
          expect(tester.takeException(), isNull);
          final numpad = tester.getRect(find.byType(AppNumpad));
          expect(numpad.bottom, lessThanOrEqualTo(size.height));
          final fee = tester.getRect(find.byKey(const ValueKey('fee-editor')));
          expect(fee.bottom, lessThanOrEqualTo(numpad.top));
        },
      );
    }

    testWidgets('a 12 digit amount scales down without overflow at 320', (
      tester,
    ) async {
      await _open(
        tester,
        const TransactionModel(
          id: 20,
          transactionDate: '2026-07-01',
          transactionType: 'expense',
          amount: 999999999999,
          categoryId: 1,
          accountId: 2,
        ),
        size: const Size(320, 568),
      );
      expect(tester.takeException(), isNull);
      await openAmount(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('after Done the save button is back on screen at 320x568', (
      tester,
    ) async {
      const size = Size(320, 568);
      await _open(tester, _expense, size: size);
      await openAmount(tester);
      await keys(tester, ['done']);
      final rect = tester.getRect(find.byKey(const ValueKey('dock-save')));
      expect(rect.bottom, lessThanOrEqualTo(size.height));
      expect(rect.top, greaterThanOrEqualTo(0));
    });

    testWidgets(
      'editing the description with the keyboard up keeps Done on screen at 320x568',
      (tester) async {
        const size = Size(320, 568);
        await _open(tester, _transfer, size: size, keyboard: 260);
        await tester.tap(find.byKey(const ValueKey('hero-description')));
        await tester.pump();
        expect(tester.takeException(), isNull);
        final rect = tester.getRect(find.byKey(const ValueKey('dock-done')));
        expect(rect.bottom, lessThanOrEqualTo(size.height - 260));
        expect(rect.top, greaterThanOrEqualTo(0));
      },
    );
  });

  testWidgets('the resting sheet is about 61% of the screen at 390x844', (
    tester,
  ) async {
    await _open(tester, _expense);
    final top = tester.getRect(find.text('Edit entry')).top;
    final save = tester.getRect(find.byKey(const ValueKey('dock-save')));
    final height = 844 - (top - 20);
    expect(height, closeTo(844 * 0.61, 12));
    expect(save.bottom, lessThanOrEqualTo(844));
  });

  testWidgets('kategori arsip tetap tampil, tersimpan, dan tidak ditawarkan', (
    tester,
  ) async {
    const archived = CategoryModel(
      id: 1,
      name: 'Meal',
      color: '#F06464',
      type: 'expense',
      isArchived: true,
    );
    final fake = await _open(
      tester,
      _expense,
      categories: const [archived, _misc],
    );
    expect(_in('row-category', 'Meal'), findsOneWidget);

    await tester.tap(_row('row-category'));
    await tester.pumpAndSettle();
    expect(find.text('Misc'), findsOneWidget);
    // Hanya baris ledger; daftar pilihan tidak memuat kategori arsip.
    expect(find.text('Meal'), findsOneWidget);
    Navigator.of(tester.element(find.text('Misc'))).pop();
    await tester.pumpAndSettle();

    await _save(tester);
    expect(fake.editCall!['categoryId'], 1);
  });
}
