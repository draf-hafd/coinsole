import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/features/accounts/domain/models/account_balance.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/accounts/presentation/screens/widgets/accounts_card.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

AccountBalance _b(
  int id,
  String name,
  double balance, {
  bool archived = false,
}) => AccountBalance(
  account: AccountModel(id: id, name: name, isArchived: archived),
  balance: balance,
);

Future<void> _pump(
  WidgetTester tester,
  List<AccountBalance> items, {
  bool hidden = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        accountBalancesProvider.overrideWith((ref) async => items),
        balanceHiddenProvider.overrideWith((ref) => hidden),
      ],
      child: const MaterialApp(home: Scaffold(body: AccountsCard())),
    ),
  );
  await tester.pump();
}

Future<void> _pumpCollapsible(
  WidgetTester tester, {
  bool hidden = false,
  List<AccountBalance>? accounts,
}) async {
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        accountBalancesProvider.overrideWith(
          (ref) async =>
              accounts ??
              [
                _b(1, 'BCA', 92500),
                _b(2, 'Dana', 31000),
                _b(3, 'Old', 5000, archived: true),
              ],
        ),
        balanceHiddenProvider.overrideWith((ref) => hidden),
      ],
      child: MaterialApp.router(
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const Scaffold(
                body: SingleChildScrollView(
                  child: AccountsCard(collapsible: true),
                ),
              ),
            ),
            GoRoute(
              path: '/accounts/:id',
              builder: (_, st) =>
                  Scaffold(body: Text('detail ${st.pathParameters['id']}')),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('lists active accounts with a total', (tester) async {
    await _pump(tester, [
      _b(1, 'BCA', 92500),
      _b(2, 'Dana', 31000),
      _b(3, 'Old', 5000, archived: true),
    ]);
    expect(find.text('BCA'), findsOneWidget);
    expect(find.text('Dana'), findsOneWidget);
    expect(find.text('Old'), findsNothing);
    expect(find.text('Rp 92.500'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Rp 123.500'), findsOneWidget);
  });

  testWidgets('a negative balance shows a minus sign', (tester) async {
    await _pump(tester, [_b(1, 'Cash', -2000)]);
    expect(find.text('-Rp 2.000'), findsNWidgets(2));
  });

  testWidgets('hidden balances are masked', (tester) async {
    await _pump(tester, [_b(1, 'Cash', -2000)], hidden: true);
    expect(find.text('Rp ******'), findsNWidgets(2));
    expect(find.textContaining('2.000'), findsNothing);
  });

  testWidgets('no accounts offers to add one', (tester) async {
    await _pump(tester, [_b(3, 'Old', 0, archived: true)]);
    expect(find.text('No accounts yet'), findsOneWidget);
    expect(find.text('ADD ACCOUNT'), findsOneWidget);
  });

  group('collapsible', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    testWidgets('starts as one row with the total and the account count', (
      tester,
    ) async {
      await _pumpCollapsible(tester);

      expect(find.text('Accounts · 2'), findsOneWidget);
      expect(find.text('Rp 123.500'), findsOneWidget);
      expect(find.text('BCA'), findsNothing);
      expect(find.text('Dana'), findsNothing);
      expect(find.text('bca'), findsOneWidget);
      expect(find.text('dana'), findsOneWidget);
      expect(find.text('old'), findsNothing);
    });

    testWidgets('collapsed shows one chip per active account, in order, '
        'at height 18 with a tinted background', (tester) async {
      await _pumpCollapsible(
        tester,
        accounts: [
          _b(1, 'BCA', 1),
          _b(2, 'Bank Jago', 2),
          _b(3, 'GoPay', 3),
          _b(4, 'DANA', 4),
          _b(5, 'Cash', 5),
          _b(6, 'Old', 6, archived: true),
        ],
      );
      final names = ['bca', 'bank jago', 'gopay', 'dana', 'cash'];
      var last = const Offset(-1, -1);
      for (final n in names) {
        final f = find.text(n);
        expect(f, findsOneWidget);
        final o = tester.getTopLeft(f);
        // Urutan baca: baris lebih bawah, atau baris sama dan lebih kanan.
        expect(o.dy > last.dy || (o.dy == last.dy && o.dx > last.dx), isTrue);
        last = o;
      }
      final chip = find
          .ancestor(of: find.text('bca'), matching: find.byType(Container))
          .first;
      expect(tester.getSize(chip).height, 18);
      expect(find.text('Accounts · 5'), findsOneWidget);
    });

    Finder chipOf(String name) => find
        .ancestor(of: find.text(name), matching: find.byType(Container))
        .first;

    final five = [
      _b(1, 'BCA', 1),
      _b(2, 'Bank Jago', 2),
      _b(3, 'GoPay', 3),
      _b(4, 'DANA', 4),
      _b(5, 'Cash', 5),
    ];

    testWidgets('chip width hugs its text plus padding', (tester) async {
      await _pumpCollapsible(tester, accounts: five);
      final card = tester.getSize(find.byType(AppCard)).width;
      for (final n in ['bca', 'bank jago', 'gopay', 'dana', 'cash']) {
        final chip = tester.getSize(chipOf(n)).width;
        final text = tester.getSize(find.text(n)).width;
        expect(chip, lessThan(card - 32), reason: n);
        expect(chip, closeTo(text + 12, 0.5), reason: n);
      }
    });

    testWidgets('title row: total sits at the right edge', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpCollapsible(tester, accounts: five);
      final card = tester.getRect(find.byType(AppCard));
      expect(tester.getTopLeft(find.text('Accounts · 5')).dx, card.left + 16);
      final chevron = tester.getRect(find.byType(AnimatedRotation));
      expect(chevron.right, closeTo(card.right - 16, 0.5));
    });

    testWidgets('chips are left aligned with the title at 390', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpCollapsible(tester, accounts: five);
      final title = tester.getTopLeft(find.text('Accounts · 5')).dx;
      expect(tester.getTopLeft(chipOf('bca')).dx, closeTo(title, 0.5));
      final last = tester.getRect(chipOf('cash'));
      expect(last.right, lessThan(390 - 16));
    });

    testWidgets('wrapped row starts at the same x at 320', (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpCollapsible(
        tester,
        accounts: [
          _b(1, 'Bank Central Asia', 1),
          _b(2, 'Bank Jago Syariah', 2),
          _b(3, 'GoPay', 3),
        ],
      );
      final first = tester.getTopLeft(chipOf('bank central asia'));
      final second = tester.getTopLeft(chipOf('bank jago syariah'));
      expect(second.dy, greaterThan(first.dy));
      final title = tester.getTopLeft(find.text('Accounts · 3')).dx;
      expect(first.dx, closeTo(title, 0.5));
      expect(second.dx, closeTo(title, 0.5));
    });

    testWidgets('five chips share one row at 390 points', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpCollapsible(tester, accounts: five);
      final ys = {
        for (final n in ['bca', 'bank jago', 'gopay', 'dana', 'cash'])
          tester.getTopLeft(chipOf(n)).dy,
      };
      expect(ys, hasLength(1));
    });

    testWidgets('chips that do not fit at 320 wrap to the next row', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpCollapsible(
        tester,
        accounts: [
          _b(1, 'Bank Central Asia', 1),
          _b(2, 'Bank Jago Syariah', 2),
          _b(3, 'GoPay', 3),
        ],
      );
      final first = tester.getTopLeft(chipOf('bank central asia')).dy;
      final second = tester.getTopLeft(chipOf('bank jago syariah')).dy;
      expect(second, greaterThan(first));
      expect(tester.takeException(), isNull);
    });

    testWidgets('open state shows rows and hides chips; row opens detail', (
      tester,
    ) async {
      await _pumpCollapsible(tester);
      await tester.tap(find.text('Accounts · 2'));
      await tester.pumpAndSettle();
      expect(find.text('bca'), findsNothing);
      expect(find.text('BCA'), findsOneWidget);
      expect(find.text('Rp 92.500'), findsOneWidget);
      await tester.tap(find.text('BCA'));
      await tester.pumpAndSettle();
      expect(find.text('detail 1'), findsOneWidget);
    });

    testWidgets('narrow 320 wide screen wraps chips without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpCollapsible(
        tester,
        accounts: [
          _b(1, 'Bank Central Asia Utama Sekali', 1),
          _b(2, 'Bank Jago', 2),
          _b(3, 'GoPay', 3),
          _b(4, 'DANA', 4),
          _b(5, 'Cash', 5),
        ],
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Accounts · 5'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping the row opens and closes the list', (tester) async {
      await _pumpCollapsible(tester);

      await tester.tap(find.text('Accounts · 2'));
      await tester.pump();
      expect(find.text('BCA'), findsOneWidget);
      expect(find.text('Dana'), findsOneWidget);
      expect(find.text('Old'), findsNothing);
      expect(find.text('Rp 123.500'), findsOneWidget);

      await tester.tap(find.text('Accounts · 2'));
      await tester.pumpAndSettle();
      expect(find.text('BCA'), findsNothing);
    });

    testWidgets('the list folds open and closed', (tester) async {
      await _pumpCollapsible(tester);
      final card = find.byType(AppCard);
      double height() => tester.getSize(card).height;
      double turns() =>
          tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns;
      Future<void> halfway() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
      }

      final closed = height();
      expect(turns(), 0);

      await tester.tap(find.text('Accounts · 2'));
      await halfway();
      final opening = height();
      expect(turns(), 0.5);
      await tester.pumpAndSettle();
      final open = height();
      expect(opening, inExclusiveRange(closed, open));

      await tester.tap(find.text('Accounts · 2'));
      await halfway();
      expect(find.text('BCA'), findsOneWidget);
      expect(height(), inExclusiveRange(closed, open));

      await tester.pumpAndSettle();
      expect(find.text('BCA'), findsNothing);
      expect(height(), closed);
    });

    testWidgets('remembers whether the list was left open', (tester) async {
      await _pumpCollapsible(tester);
      await tester.tap(find.text('Accounts · 2'));
      await tester.pump();

      await _pumpCollapsible(tester);
      expect(find.text('BCA'), findsOneWidget);

      await tester.tap(find.text('Accounts · 2'));
      await tester.pumpAndSettle();
      await _pumpCollapsible(tester);
      expect(find.text('BCA'), findsNothing);
    });

    testWidgets('the total is masked when balances are hidden', (tester) async {
      await _pumpCollapsible(tester, hidden: true);

      expect(find.text('Rp ******'), findsOneWidget);
      expect(find.textContaining('123.500'), findsNothing);
    });
  });
}
