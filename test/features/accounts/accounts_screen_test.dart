import 'package:coinsole/core/widgets/app_command_bar.dart';
import 'package:coinsole/core/widgets/app_fab.dart';
import 'package:coinsole/features/accounts/application/services/account_service.dart';
import 'package:coinsole/features/accounts/domain/models/account_balance.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/accounts/presentation/controllers/account_controller.dart';
import 'package:coinsole/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelarticons/pixel.dart';

class _Controller extends AccountController {
  _Controller(super.ref, this._ref, this.db);

  final Ref _ref;
  final _Db db;

  @override
  Future<bool> hasTransactions(int id) async => db.used.contains(id);

  @override
  Future<AccountRemoval> remove(int id) async {
    db.removed.add(id);
    final used = db.used.contains(id);
    db.accounts = [
      for (final a in db.accounts)
        if (a.id != id)
          a
        else if (used)
          AccountModel(id: a.id, name: a.name, color: a.color, isArchived: true),
    ];
    _ref.invalidate(accountsProvider);
    return used ? AccountRemoval.archived : AccountRemoval.deleted;
  }

  @override
  Future<void> unarchive(int id) async {
    db.restored.add(id);
    db.accounts = [
      for (final a in db.accounts)
        if (a.id == id)
          AccountModel(id: a.id, name: a.name, color: a.color)
        else
          a,
    ];
    _ref.invalidate(accountsProvider);
  }

  @override
  Future<void> move({
    required List<int> ids,
    required int from,
    required int to,
  }) async {
    final next = [...ids];
    next.insert(to, next.removeAt(from));
    db.order = next;
  }
}

class _Db {
  _Db(this.accounts);
  List<AccountModel> accounts;
  final used = <int>{};
  final removed = <int>[];
  final restored = <int>[];
  List<int>? order;
}

AccountModel _a(int id, String name, {bool archived = false}) =>
    AccountModel(id: id, name: name, color: '#FFD65A', isArchived: archived);

Future<void> _pump(
  WidgetTester tester,
  _Db db, {
  bool balancesFail = false,
  List<double> balances = const [],
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        accountsProvider.overrideWith((ref) async => db.accounts),
        accountBalancesProvider.overrideWith((ref) async {
          if (balancesFail) throw Exception('boom');
          return [
            for (var i = 0; i < balances.length; i++)
              AccountBalance(account: db.accounts[i], balance: balances[i]),
          ];
        }),
        accountControllerProvider.overrideWith((ref) => _Controller(ref, ref, db)),
      ],
      child: const MaterialApp(home: AccountsScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('daftar: petunjuk, kartu aktif dengan saldo, kartu arsip, tanpa bar', (
    tester,
  ) async {
    final db = _Db([_a(1, 'BCA'), _a(2, 'Cash'), _a(3, 'OVO', archived: true)]);
    await _pump(tester, db, balances: [8450000, -2000]);

    expect(
      find.text('Drag ≡ to reorder · tap to edit · swipe to archive'),
      findsOneWidget,
    );
    expect(find.text('ACTIVE · 2'), findsOneWidget);
    expect(find.text('BCA'), findsOneWidget);
    expect(find.text('Rp 8.450.000'), findsOneWidget);
    expect(find.text('-Rp 2.000'), findsOneWidget);
    expect(find.byIcon(Pixel.menu), findsNWidgets(2));
    expect(find.text('ARCHIVED · 1'), findsOneWidget);
    expect(find.text('OVO'), findsOneWidget);
    expect(find.text('Archived · has transactions'), findsOneWidget);
    expect(find.text('Restore'), findsOneWidget);
    expect(find.byType(AppFab), findsOneWidget);
    expect(find.byType(AppCommandBar), findsNothing);
  });

  testWidgets('tanpa rekening terarsip kartu ARCHIVED tidak tampil', (
    tester,
  ) async {
    await _pump(tester, _Db([_a(1, 'BCA')]), balances: [1]);
    expect(find.textContaining('ARCHIVED'), findsNothing);
  });

  testWidgets('belum ada rekening aktif menampilkan No accounts yet', (
    tester,
  ) async {
    await _pump(tester, _Db([]));
    expect(find.text('No accounts yet'), findsOneWidget);
    expect(find.byType(AppFab), findsOneWidget);
  });

  testWidgets('saldo gagal dimuat: daftar tetap tampil dengan --', (
    tester,
  ) async {
    await _pump(tester, _Db([_a(1, 'BCA'), _a(2, 'Cash')]), balancesFail: true);
    expect(find.text('BCA'), findsOneWidget);
    expect(find.text('--'), findsNWidgets(2));
  });

  testWidgets('FAB membuka sheet New account', (tester) async {
    await _pump(tester, _Db([_a(1, 'BCA')]), balances: [1]);
    await tester.tap(find.byType(AppFab));
    await tester.pumpAndSettle();
    expect(find.text('New account'), findsOneWidget);
  });

  testWidgets('mengetuk baris membuka sheet Edit account', (tester) async {
    await _pump(tester, _Db([_a(1, 'BCA')]), balances: [1]);
    await tester.tap(find.text('BCA'));
    await tester.pumpAndSettle();
    expect(find.text('Edit account'), findsOneWidget);
  });

  testWidgets('geser rekening bertransaksi: konfirmasi lalu diarsipkan', (
    tester,
  ) async {
    final db = _Db([_a(1, 'BCA'), _a(2, 'Cash')])..used.add(1);
    await _pump(tester, db, balances: [1, 2]);
    await tester.drag(find.text('BCA'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Archive account?'), findsOneWidget);
    await tester.tap(find.text('ARCHIVE'));
    await tester.pumpAndSettle();

    expect(db.removed, [1]);
    expect(find.text('Account archived'), findsOneWidget);
    expect(find.text('ACTIVE · 1'), findsOneWidget);
    expect(find.text('ARCHIVED · 1'), findsOneWidget);
  });

  testWidgets('geser lalu batal: rekening tetap di daftar aktif', (
    tester,
  ) async {
    final db = _Db([_a(1, 'BCA'), _a(2, 'Cash')]);
    await _pump(tester, db, balances: [1, 2]);
    await tester.drag(find.text('Cash'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete account?'), findsOneWidget);
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();

    expect(db.removed, isEmpty);
    expect(find.text('ACTIVE · 2'), findsOneWidget);
    expect(find.text('Cash'), findsOneWidget);
  });

  testWidgets('seret handle menyimpan urutan baru', (tester) async {
    final db = _Db([_a(1, 'BCA'), _a(2, 'Cash')]);
    await _pump(tester, db, balances: [1, 2]);
    final handle = find.byIcon(Pixel.menu).at(1);
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(0, -80));
    await tester.pump();
    await gesture.moveBy(const Offset(0, -20));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(db.order, [2, 1]);
  });

  testWidgets('Restore meminta konfirmasi lalu memulihkan', (tester) async {
    final db = _Db([_a(1, 'BCA'), _a(3, 'OVO', archived: true)]);
    await _pump(tester, db, balances: [1]);
    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();
    expect(find.text('Unarchive account?'), findsOneWidget);
    await tester.tap(find.text('UNARCHIVE'));
    await tester.pumpAndSettle();

    expect(db.restored, [3]);
    expect(find.text('Account restored'), findsOneWidget);
    expect(find.text('ACTIVE · 2'), findsOneWidget);
    expect(find.textContaining('ARCHIVED'), findsNothing);
  });

  testWidgets('Restore dibatalkan: tetap di kartu ARCHIVED', (tester) async {
    final db = _Db([_a(3, 'OVO', archived: true)]);
    await _pump(tester, db);
    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();

    expect(db.restored, isEmpty);
    expect(find.text('ARCHIVED · 1'), findsOneWidget);
  });

  testWidgets('hapus dari sheet Edit: konfirmasi arsip, sheet menutup', (
    tester,
  ) async {
    final db = _Db([_a(1, 'BCA')])..used.add(1);
    await _pump(tester, db, balances: [1]);
    await tester.tap(find.text('BCA'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Pixel.trash));
    await tester.pumpAndSettle();
    expect(find.text('Edit account'), findsNothing);
    expect(find.text('Archive account?'), findsOneWidget);
    await tester.tap(find.text('ARCHIVE'));
    await tester.pumpAndSettle();

    expect(db.removed, [1]);
    expect(find.text('Account archived'), findsOneWidget);
  });
}
