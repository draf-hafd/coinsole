import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/widgets/app_numpad.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/entry/entry_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTransactions extends TransactionsController {
  bool ok = true;
  final creates = <Map<String, Object?>>[];
  final transfers = <Map<String, Object?>>[];

  @override
  Future<List<TransactionModel>> build() async => const [];

  bool _finish() {
    if (!ok) {
      state = AsyncError<List<TransactionModel>>(
        const Failure(message: 'Save exploded'),
        StackTrace.empty,
      ).copyWithPrevious(state);
    }
    return ok;
  }

  @override
  Future<bool> create({
    required String transactionDate,
    required String transactionType,
    required double amount,
    int? categoryId,
    String? description,
    int? accountId,
  }) async {
    creates.add({
      'date': transactionDate,
      'type': transactionType,
      'amount': amount,
      'categoryId': categoryId,
      'description': description,
      'accountId': accountId,
    });
    return _finish();
  }

  @override
  Future<bool> createTransfer({
    required String transactionDate,
    required double amount,
    required int? fromAccountId,
    required int? toAccountId,
    double fee = 0,
    String? description,
  }) async {
    transfers.add({
      'date': transactionDate,
      'amount': amount,
      'from': fromAccountId,
      'to': toAccountId,
      'fee': fee,
      'description': description,
    });
    return _finish();
  }
}

const _bca = AccountModel(id: 1, name: 'BCA', color: '#4A90D9');
const _jago = AccountModel(id: 2, name: 'Jago', color: '#2EA043');
const _old = AccountModel(id: 3, name: 'Old', isArchived: true);

const _categories = [
  CategoryModel(id: 1, name: 'Coffee', color: '#F06464', type: 'expense'),
  CategoryModel(id: 2, name: 'Salary', color: '#2EA043', type: 'income'),
  CategoryModel(id: 3, name: 'Misc', color: '#000000', type: 'both'),
  CategoryModel(id: 4, name: 'Admin Fee', type: 'expense'),
  CategoryModel(id: 5, name: 'Gone', type: 'expense', isArchived: true),
];

Future<_FakeTransactions> _open(
  WidgetTester tester, {
  List<AccountModel> accounts = const [_bca, _jago, _old],
  List<CategoryModel> categories = _categories,
  int? lastUsed = 2,
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final fake = _FakeTransactions();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        categoriesProvider.overrideWith((ref) async => categories),
        accountsProvider.overrideWith((ref) async => accounts),
        lastUsedAccountIdProvider.overrideWith(
          (ref, transfer) async => lastUsed,
        ),
        transactionsControllerProvider.overrideWith(() => fake),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => EntryFormSheet.show(
                  context,
                  initialDate: DateTime(2026, 12, 6),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await _settle(tester);
  return fake;
}

/// Kursor blok berkedip terus, jadi `pumpAndSettle` tidak pernah selesai.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

Future<void> _type(WidgetTester tester, List<String> keys) async {
  for (final k in keys) {
    await tester.tap(find.byKey(ValueKey('numpad-$k')));
    await tester.pump();
  }
}

Future<void> _done(WidgetTester tester) =>
    _tap(tester, find.byKey(const ValueKey('numpad-done')));

Finder _chip(String group, int id) => find.byKey(ValueKey('$group-chip-$id'));

bool _selected(WidgetTester tester, String group, int id) => tester
    .widget<Semantics>(
      find
          .descendant(of: _chip(group, id), matching: find.byType(Semantics))
          .first,
    )
    .properties
    .selected!;

final _save = find.byKey(const ValueKey('dock-save'));
final _saveMore = find.byKey(const ValueKey('dock-save-more'));

Future<void> _pressClose(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await _settle(tester);
}

Future<void> _fillExpense(WidgetTester tester) async {
  await _type(tester, ['1', '8', '000']);
  await _done(tester);
  await _tap(tester, _chip('category', 1));
}

void main() {
  group('isi sheet', () {
    testWidgets('dibuka: Expense, nol, numpad terbuka, tanggal awal', (
      tester,
    ) async {
      await _open(tester);
      expect(find.text('New entry'), findsOneWidget);
      expect(find.text('− Rp 0'), findsOneWidget);
      expect(find.byType(AppNumpad), findsOneWidget);
      expect(find.text('6 Dec 2026'), findsOneWidget);
      expect(_save, findsNothing);
      for (final t in ['Expense', 'Income', 'Transfer']) {
        expect(find.text(t), findsOneWidget);
      }
    });

    testWidgets('Done menutup numpad dan menampilkan dua tombol', (
      tester,
    ) async {
      await _open(tester);
      await _done(tester);
      expect(find.byType(AppNumpad), findsNothing);
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Save & add more'), findsOneWidget);
    });

    testWidgets('chip: rekening aktif, terakhir dipakai terpilih', (
      tester,
    ) async {
      await _open(tester);
      expect(_chip('account', 1), findsOneWidget);
      expect(_chip('account', 3), findsNothing);
      expect(_selected(tester, 'account', 2), isTrue);
      expect(_selected(tester, 'account', 1), isFalse);
    });

    testWidgets('chip kategori sesuai jenis, tanpa arsip dan Admin Fee', (
      tester,
    ) async {
      await _open(tester);
      expect(_chip('category', 1), findsOneWidget);
      expect(_chip('category', 3), findsOneWidget);
      for (final id in [2, 4, 5]) {
        expect(_chip('category', id), findsNothing);
      }
      expect(_selected(tester, 'category', 1), isFalse);
    });

    testWidgets('ganti jenis mengosongkan kategori', (tester) async {
      await _open(tester);
      await _tap(tester, _chip('category', 3));
      expect(_selected(tester, 'category', 3), isTrue);
      await _tap(tester, find.text('Income'));
      expect(_selected(tester, 'category', 3), isFalse);
      expect(_chip('category', 2), findsOneWidget);
      expect(_chip('category', 1), findsNothing);
      expect(find.text('+ Rp 0'), findsOneWidget);
    });

    testWidgets(
      'tanpa rekening aktif bagian rekening hilang, tetap tersimpan',
      (tester) async {
        final fake = await _open(
          tester,
          accounts: const [_old],
          lastUsed: null,
        );
        expect(find.text('ACCOUNT'), findsNothing);
        await _fillExpense(tester);
        await _tap(tester, _save);
        expect(fake.creates.single['accountId'], isNull);
      },
    );
  });

  group('transfer', () {
    testWidgets('tersembunyi bila rekening aktif kurang dari dua', (
      tester,
    ) async {
      await _open(tester, accounts: const [_jago, _old]);
      expect(find.text('Transfer'), findsNothing);
    });

    testWidgets('From, To tanpa rekening From, biaya admin tersimpan', (
      tester,
    ) async {
      final fake = await _open(tester, lastUsed: 1);
      await _tap(tester, find.text('Transfer'));
      expect(find.text('FROM'), findsOneWidget);
      expect(find.text('TO'), findsOneWidget);
      expect(find.text('CATEGORY'), findsNothing);
      expect(_chip('from', 1), findsOneWidget);
      expect(_chip('to', 1), findsNothing);
      await _type(tester, ['5', '00', '000']);
      await _tap(tester, _chip('to', 2));
      await _tap(tester, find.byKey(const ValueKey('row-fee')));
      await _type(tester, ['2', '00']);
      await _type(tester, ['5']);
      await _done(tester);
      await _tap(tester, _save);
      expect(fake.transfers.single, {
        'date': '2026-12-06',
        'amount': 500000.0,
        'from': 1,
        'to': 2,
        'fee': 2005.0,
        'description': null,
      });
    });

    testWidgets('memilih From yang sama dengan To mengosongkan To', (
      tester,
    ) async {
      await _open(tester, lastUsed: 1);
      await _tap(tester, find.text('Transfer'));
      await _tap(tester, _chip('to', 2));
      await _tap(tester, _chip('from', 2));
      expect(_chip('to', 2), findsNothing);
      expect(_selected(tester, 'to', 1), isFalse);
    });
  });

  group('validasi dan Save', () {
    testWidgets('nominal nol ditolak', (tester) async {
      final fake = await _open(tester);
      await _done(tester);
      await _tap(tester, _save);
      expect(find.text('Enter a valid amount'), findsOneWidget);
      expect(fake.creates, isEmpty);
    });

    testWidgets('kategori kosong ditolak dengan pesan di sheet', (
      tester,
    ) async {
      final fake = await _open(tester);
      await _type(tester, ['5']);
      await _done(tester);
      await _tap(tester, _save);
      expect(find.text('Please select a category first'), findsOneWidget);
      expect(find.byType(EntryFormSheet), findsOneWidget);
      expect(fake.creates, isEmpty);
      await _tap(tester, _chip('category', 1));
      expect(find.text('Please select a category first'), findsNothing);
    });

    testWidgets('rekening kosong ditolak bila ada rekening aktif', (
      tester,
    ) async {
      final fake = await _open(tester, lastUsed: null);
      await _fillExpense(tester);
      await _tap(tester, _save);
      expect(find.text('Please select an account first'), findsOneWidget);
      expect(fake.creates, isEmpty);
    });

    testWidgets('transfer tanpa To ditolak', (tester) async {
      final fake = await _open(tester);
      await _tap(tester, find.text('Transfer'));
      await _type(tester, ['5']);
      await _done(tester);
      await _tap(tester, _save);
      expect(find.text('Please select both accounts first'), findsOneWidget);
      expect(fake.transfers, isEmpty);
    });

    testWidgets('Save menyimpan, menutup, dan menampilkan snackbar', (
      tester,
    ) async {
      final fake = await _open(tester);
      await _fillExpense(tester);
      await _tap(tester, _save);
      expect(fake.creates.single, {
        'date': '2026-12-06',
        'type': 'expense',
        'amount': 18000.0,
        'categoryId': 1,
        'description': null,
        'accountId': 2,
      });
      expect(find.byType(EntryFormSheet), findsNothing);
      expect(find.text('Transaction saved'), findsOneWidget);
    });

    testWidgets('gagal simpan: pesan di sheet, isian tetap', (tester) async {
      final fake = await _open(tester);
      fake.ok = false;
      await _fillExpense(tester);
      await _tap(tester, _save);
      expect(find.text('Save exploded'), findsOneWidget);
      expect(find.text('− Rp 18.000'), findsOneWidget);
      expect(_selected(tester, 'category', 1), isTrue);
    });
  });

  group('Save & add more', () {
    testWidgets('dua entri beruntun, rekening/jenis/tanggal tetap', (
      tester,
    ) async {
      final fake = await _open(tester);
      await _tap(tester, _chip('account', 1));
      await _fillExpense(tester);
      await _tap(tester, _saveMore);
      expect(find.text('1 saved'), findsOneWidget);
      expect(find.byType(AppNumpad), findsOneWidget);
      expect(find.text('− Rp 0'), findsOneWidget);
      expect(_selected(tester, 'category', 1), isFalse);
      expect(_selected(tester, 'account', 1), isTrue);
      expect(find.text('6 Dec 2026'), findsOneWidget);

      await _type(tester, ['7']);
      await _done(tester);
      await _tap(tester, _chip('category', 3));
      await _tap(tester, _saveMore);
      expect(find.text('2 saved'), findsOneWidget);
      expect(fake.creates.map((c) => c['amount']), [18000.0, 7.0]);
      expect(fake.creates.map((c) => c['accountId']), [1, 1]);
    });

    testWidgets('gagal: hitungan tidak naik, isian tetap', (tester) async {
      final fake = await _open(tester);
      fake.ok = false;
      await _fillExpense(tester);
      await _tap(tester, _saveMore);
      expect(find.textContaining('saved'), findsNothing);
      expect(find.text('− Rp 18.000'), findsOneWidget);
    });
  });

  group('menutup sheet', () {
    testWidgets('sheet kosong langsung menutup', (tester) async {
      await _open(tester);
      await _pressClose(tester);
      expect(find.byType(EntryFormSheet), findsNothing);
    });

    testWidgets('dengan nominal meminta konfirmasi; batal mempertahankan', (
      tester,
    ) async {
      await _open(tester);
      await _type(tester, ['5']);
      await tester.tap(find.byKey(const ValueKey('sheet-close')));
      await _settle(tester);
      expect(find.text('Close without saving?'), findsOneWidget);
      await _tap(tester, find.text('KEEP EDITING'));
      expect(find.text('− Rp 5'), findsOneWidget);

      await _pressClose(tester);
      await _tap(tester, find.text('DISCARD'));
      expect(find.byType(EntryFormSheet), findsNothing);
    });

    testWidgets('keterangan atau kategori juga dihitung isian', (tester) async {
      await _open(tester);
      await _tap(tester, _chip('category', 1));
      await _pressClose(tester);
      expect(find.text('Close without saving?'), findsOneWidget);
    });

    testWidgets('biaya admin terisi juga meminta konfirmasi', (tester) async {
      await _open(tester);
      await _tap(tester, find.text('Transfer'));
      await _tap(tester, find.byKey(const ValueKey('row-fee')));
      await _type(tester, ['5']);
      await _pressClose(tester);
      expect(find.text('Close without saving?'), findsOneWidget);
    });

    testWidgets('To saja tidak meminta konfirmasi', (tester) async {
      await _open(tester);
      await _tap(tester, find.text('Transfer'));
      await _tap(tester, _chip('to', 1));
      await _pressClose(tester);
      expect(find.byType(EntryFormSheet), findsNothing);
    });

    testWidgets('setelah Save & add more menutup tanpa konfirmasi', (
      tester,
    ) async {
      await _open(tester);
      await _fillExpense(tester);
      await _tap(tester, _saveMore);
      await _pressClose(tester);
      expect(find.byType(EntryFormSheet), findsNothing);
    });

    testWidgets('tidak tertutup karena digeser ke bawah', (tester) async {
      await _open(tester);
      await tester.drag(find.text('New entry'), const Offset(0, 700));
      await _settle(tester);
      expect(find.byType(EntryFormSheet), findsOneWidget);
    });
  });

  testWidgets('getar ringan sekali per ketukan', (tester) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    Future<void> buzzes(String what, Finder target) async {
      haptics.clear();
      await _tap(tester, target);
      expect(haptics, ['HapticFeedbackType.lightImpact'], reason: what);
    }

    await _open(tester, lastUsed: 1);
    for (final k in ['1', '00', '000', 'k', 'jt', 'backspace', 'done']) {
      await buzzes('numpad $k', find.byKey(ValueKey('numpad-$k')));
    }
    await buzzes('jenis', find.text('Income'));
    await buzzes('jenis yang sama', find.text('Income'));
    await buzzes('rekening', _chip('account', 2));
    await buzzes('kategori', _chip('category', 2));
    await buzzes('tanggal', find.byKey(const ValueKey('row-date')));
    await _tap(tester, find.text('Cancel'));
    await buzzes('jenis Transfer', find.text('Transfer'));
    await buzzes('From', _chip('from', 1));
    await buzzes('To', _chip('to', 2));
    await buzzes('Save & add more', _saveMore);
    await _done(tester);
    await _tap(tester, find.text('Expense'));
    await _tap(tester, find.byKey(const ValueKey('hero-amount')));
    await _type(tester, ['5']);
    await _done(tester);
    await _tap(tester, _chip('category', 1));
    await buzzes('Save', _save);
  });

  testWidgets('lebar 320 tanpa overflow', (tester) async {
    await _open(tester, size: const Size(320, 568), lastUsed: 1);
    expect(tester.takeException(), isNull);
    await _type(tester, ['9', '9', '9', 'jt']);
    await _done(tester);
    await _tap(tester, _save);
    expect(tester.takeException(), isNull);
    await _tap(tester, find.text('Transfer'));
    await _tap(tester, find.byKey(const ValueKey('row-fee')));
    expect(tester.takeException(), isNull);
  });
}
