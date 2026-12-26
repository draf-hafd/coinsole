import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/transactions/presentation/screens/capture_screen.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/entry/entry_form_sheet.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/core/utils/today_provider.dart';
import 'package:coinsole/core/widgets/app_command_bar.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/budgets/domain/models/daily_allowance.dart';
import 'package:coinsole/features/budgets/presentation/states/budget_state.dart';
import 'package:coinsole/features/dashboard/domain/models/transaction_summary.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/auth/presentation/controllers/auth_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/pin_controller.dart';
import 'package:coinsole/features/auth/presentation/states/auth_state.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/transaction_form_sheet.dart';

/// Skips the real paginated load (and the database).
class _IdleTransactionsController extends TransactionsController {
  @override
  Future<List<TransactionModel>> build() async => const [];
}

class _SignedInAuth extends AuthController {
  @override
  AuthState build() => const AuthSignedIn(null);
}

class _PinSet extends PinController {
  _PinSet(this._value);
  final bool _value;
  @override
  bool? build() => _value;
}

const _tx = TransactionModel(
  id: 1,
  transactionDate: '2026-10-01',
  transactionType: 'expense',
  amount: 5000,
);

/// A tab screen shaped like the real ones (SafeArea(bottom: false) around a
/// nested Scaffold) that opens the edit sheet from its own context.
Widget _tab(String path) => SafeArea(
  bottom: false,
  child: Scaffold(
    body: Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => TransactionFormSheet.show(context, existing: _tx),
          child: Text('edit $path'),
        ),
      ),
    ),
  ),
);

Object? _captureExtra;

/// Tanggal awal yang dibaca rute capture dari rentang, saat dibangun.
DateTime? _captureRangeDate;

Widget _app({
  required SharedPreferences prefs,
  bool? hasPin,
  DateTime Function()? today,
}) {
  _captureExtra = null;
  _captureRangeDate = null;
  final router = GoRouter(
    initialLocation: AppRoutes.dashboard,
    routes: [
      GoRoute(
        path: AppRoutes.capture,
        builder: (context, state) {
          _captureExtra = state.extra;
          _captureRangeDate ??= ProviderScope.containerOf(
            context,
            listen: false,
          ).read(rangeFilterProvider).defaultEntryDate;
          return const Scaffold(body: Center(child: Text('CAPTURE STUB')));
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          for (final path in [
            AppRoutes.dashboard,
            AppRoutes.transactions,
            AppRoutes.chart,
            AppRoutes.settings,
          ])
            StatefulShellBranch(
              routes: [GoRoute(path: path, builder: (_, _) => _tab(path))],
            ),
        ],
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      if (today != null) todayProvider.overrideWith((ref) => today()),
      salaryPeriodProvider.overrideWith((ref) async => const []),
      if (hasPin != null) ...[
        authControllerProvider.overrideWith(_SignedInAuth.new),
        pinControllerProvider.overrideWith(() => _PinSet(hasPin)),
      ],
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
          transactionCount: 3,
        ),
      ),
      categoriesProvider.overrideWith((ref) async => const <CategoryModel>[]),
      accountsProvider.overrideWith((ref) async => const <AccountModel>[]),
      lastUsedAccountIdProvider.overrideWith((ref, transfer) async => null),
      transactionsControllerProvider.overrideWith(
        _IdleTransactionsController.new,
      ),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

/// iPhone-sized view with a home indicator.
void _phone(WidgetTester tester) {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = const Size(393 * 3, 852 * 3);
  tester.view.padding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
  tester.view.viewPadding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
  addTearDown(tester.view.reset);
}

/// The sheet's block cursor blinks forever, so `pumpAndSettle` can't be used.
Future<void> _settleSheet(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Rect _barRect(WidgetTester tester) =>
    tester.getRect(find.byType(AppCommandBar));

bool _hits(WidgetTester tester, Offset point, Finder target) {
  final result = HitTestResult();
  tester.binding.hitTestInView(result, point, tester.view.viewId);
  final renderObject = tester.renderObject(target);
  return result.path.any((entry) => entry.target == renderObject);
}

Finder get _addButton => find.text('add transaction...');

final _bento = find.byKey(const Key('command-bar-bento'));

void main() {
  testWidgets('Save Changes in a sheet opened from a tab takes its own tap', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(prefs: await _prefs()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('edit ${AppRoutes.dashboard}'));
    await tester.pumpAndSettle();

    final save = tester.getRect(find.text('Save Changes'));
    expect(_hits(tester, save.center, find.text('Save Changes')), isTrue);
    expect(_hits(tester, save.center, find.byType(AppCommandBar)), isFalse);
  });

  testWidgets('a sheet opened from a tab covers the navbar', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(prefs: await _prefs()));
    await tester.pumpAndSettle();
    final bar = _barRect(tester);

    await tester.tap(find.text('edit ${AppRoutes.dashboard}'));
    await tester.pumpAndSettle();

    // Anywhere on the bar — the tabs at its edges included — now lands on the
    // sheet's barrier, not the navbar.
    for (final x in [bar.left + 20, bar.center.dx, bar.right - 20]) {
      expect(
        _hits(tester, Offset(x, bar.center.dy), find.byType(AppCommandBar)),
        isFalse,
        reason: 'x=$x',
      );
    }
  });

  testWidgets('+ opens the capture screen above the shell, once', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(prefs: await _prefs()));
    await tester.pumpAndSettle();
    final addCenter = tester.getCenter(_addButton);

    await tester.tap(_addButton);
    await tester.pumpAndSettle();
    expect(find.text('CAPTURE STUB'), findsOneWidget);
    expect(_addButton, findsNothing);

    await tester.tapAt(addCenter);
    await tester.pumpAndSettle();
    expect(find.text('CAPTURE STUB'), findsOneWidget);

    final now = DateTime.now();
    expect(_captureExtra, DateTime(now.year, now.month, now.day));
  });

  testWidgets('capture opened from History passes no start date', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(prefs: await _prefs()));
    await tester.pumpAndSettle();
    await tester.tap(_bento);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('grid-cell-1')));
    await tester.pumpAndSettle();

    await tester.tap(_addButton);
    await tester.pumpAndSettle();

    expect(find.text('CAPTURE STUB'), findsOneWidget);
    expect(_captureExtra, isNull);
  });

  testWidgets('mode Form: + opens the entry sheet over the active tab', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(prefs: await _prefs({'entry_mode': 'form'})));
    await tester.pumpAndSettle();

    await tester.tap(_addButton);
    await _settleSheet(tester);

    expect(find.byType(EntryFormSheet), findsOneWidget);
    expect(find.text('CAPTURE STUB'), findsNothing);
    final now = DateTime.now();
    expect(
      tester.widget<EntryFormSheet>(find.byType(EntryFormSheet)).initialDate,
      DateTime(now.year, now.month, now.day),
    );
  });

  testWidgets('mode Form from History follows the visible range', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(prefs: await _prefs({'entry_mode': 'form'})));
    await tester.pumpAndSettle();
    await tester.tap(_bento);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('grid-cell-1')));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AppShell)),
    );
    container.read(rangeFilterProvider.notifier).state = RangeFilter(
      unit: RangeUnit.month,
      anchor: DateTime(2024, 3),
    );

    await tester.tap(_addButton);
    await _settleSheet(tester);

    expect(
      tester.widget<EntryFormSheet>(find.byType(EntryFormSheet)).initialDate,
      container.read(rangeFilterProvider).defaultEntryDate,
    );
  });

  group('left open past midnight', () {
    late DateTime clock;
    late ProviderContainer container;
    final next = DateTime(2026, 12, 27);

    Future<void> goTo(WidgetTester tester, int tab) async {
      await tester.tap(_bento);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('grid-cell-$tab')));
      await tester.pumpAndSettle();
    }

    Future<void> openHistory(WidgetTester tester, String mode) async {
      clock = DateTime(2026, 12, 26);
      _phone(tester);
      await tester.pumpWidget(
        _app(
          prefs: await _prefs({'entry_mode': mode}),
          today: () => clock,
        ),
      );
      await tester.pumpAndSettle();
      container = ProviderScope.containerOf(
        tester.element(find.byType(AppShell)),
      );
      await goTo(tester, 1);
      expect(container.read(rangeFilterProvider).anchor, clock);
    }

    testWidgets('mode Terminal: + from History starts on the new day', (
      tester,
    ) async {
      await openHistory(tester, 'terminal');
      clock = next;
      await tester.tap(_addButton);
      await tester.pumpAndSettle();
      expect(_captureExtra, isNull);
      expect(_captureRangeDate, next);
    });

    testWidgets('mode Form: + from History starts on the new day', (
      tester,
    ) async {
      await openHistory(tester, 'form');
      clock = next;
      await tester.tap(_addButton);
      await _settleSheet(tester);
      expect(
        tester.widget<EntryFormSheet>(find.byType(EntryFormSheet)).initialDate,
        next,
      );
    });

    testWidgets('switching tabs moves the range to the new day', (
      tester,
    ) async {
      await openHistory(tester, 'terminal');
      clock = next;
      await goTo(tester, 0);
      expect(
        container.read(rangeFilterProvider),
        RangeFilter(unit: RangeUnit.day, anchor: next),
      );
    });

    testWidgets('a range the user picked stays', (tester) async {
      await openHistory(tester, 'terminal');
      final picked = RangeFilter(
        unit: RangeUnit.day,
        anchor: DateTime(2026, 12, 6),
      );
      container.read(rangeFilterProvider.notifier).state = picked;
      clock = next;
      await goTo(tester, 0);
      await goTo(tester, 1);
      await tester.tap(_addButton);
      await tester.pumpAndSettle();
      expect(container.read(rangeFilterProvider), picked);
      expect(_captureRangeDate, picked.anchor);
    });
  });

  testWidgets('bento opens the grid with live numbers, a cell switches tab', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(prefs: await _prefs()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('command-grid')), findsNothing);

    await tester.tap(_bento);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('command-grid')), findsOneWidget);
    expect(find.text('Rp 100/day'), findsOneWidget);
    expect(find.text('3 entries'), findsOneWidget);
    expect(find.text('50% used'), findsOneWidget);
    // No PIN set in this harness → no Lock app.
    expect(find.text('Lock app (PIN)'), findsNothing);

    await tester.tap(find.byKey(const Key('grid-cell-2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('command-grid')), findsNothing);
    expect(find.text('edit ${AppRoutes.chart}'), findsOneWidget);
  });

  testWidgets('system back closes the grid without leaving the route', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(prefs: await _prefs()));
    await tester.pumpAndSettle();
    await tester.tap(_bento);
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('command-grid')), findsNothing);
    expect(find.text('edit ${AppRoutes.dashboard}'), findsOneWidget);
  });

  testWidgets('a tap outside the grid closes it and is not passed on', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(prefs: await _prefs()));
    await tester.pumpAndSettle();
    await tester.tap(_bento);
    await tester.pumpAndSettle();

    // The button under the scrim; hitting it would open the edit sheet.
    await tester.tapAt(
      tester.getCenter(find.text('edit ${AppRoutes.dashboard}')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('command-grid')), findsNothing);
    expect(find.text('CANCEL'), findsNothing);
  });

  testWidgets('add from an open grid closes it and opens the capture screen', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(prefs: await _prefs()));
    await tester.pumpAndSettle();
    await tester.tap(_bento);
    await tester.pumpAndSettle();

    await tester.tap(_addButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('command-grid')), findsNothing);
    expect(find.text('CAPTURE STUB'), findsOneWidget);
  });

  testWidgets('all four tabs are reachable through the grid cells', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(prefs: await _prefs()));
    await tester.pumpAndSettle();

    for (final entry in {
      1: AppRoutes.transactions,
      2: AppRoutes.chart,
      3: AppRoutes.settings,
      0: AppRoutes.dashboard,
    }.entries) {
      await tester.tap(_bento);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('grid-cell-${entry.key}')));
      await tester.pumpAndSettle();
      expect(find.text('edit ${entry.value}'), findsOneWidget);
      expect(find.byKey(const Key('command-grid')), findsNothing);
    }
  });

  testWidgets('Lock app locks the app and closes the grid', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(prefs: await _prefs(), hasPin: true));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AppShell)),
    );
    expect(container.read(authControllerProvider), isA<AuthSignedIn>());

    await tester.tap(_bento);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lock app (PIN)'));
    await tester.pumpAndSettle();

    expect(container.read(authControllerProvider), isA<AuthLocked>());
    expect(find.byKey(const Key('command-grid')), findsNothing);
  });

  testWidgets('Lock app is not offered without a PIN', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(prefs: await _prefs(), hasPin: false));
    await tester.pumpAndSettle();
    await tester.tap(_bento);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('command-grid')), findsOneWidget);
    expect(find.text('Lock app (PIN)'), findsNothing);
  });

  group('scan dari sheet New entry', () {
    Future<void> openForm(WidgetTester tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(prefs: await _prefs({'entry_mode': 'form'})));
      await tester.pumpAndSettle();
      await tester.tap(_addButton);
      await _settleSheet(tester);
    }

    final scan = find.byKey(const ValueKey('scan-receipt'));

    testWidgets('sheet kosong: menutup lalu membuka new entries dan pemilih', (
      tester,
    ) async {
      await openForm(tester);
      final date = tester
          .widget<EntryFormSheet>(find.byType(EntryFormSheet))
          .initialDate;
      expect(tester.getSize(scan), const Size(44, 44));
      expect(find.bySemanticsLabel('Scan receipt'), findsOneWidget);
      // Tepi area ketuk 44, di luar bingkai 32, tetap menerima sentuhan.
      await tester.tapAt(tester.getRect(scan).topLeft + const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(find.byType(EntryFormSheet), findsNothing);
      expect(find.text('CAPTURE STUB'), findsOneWidget);
      final args = _captureExtra! as CaptureArgs;
      expect((args.startDate, args.startScan), (date, true));
    });

    testWidgets('ada isian: konfirmasi dulu; mode tetap Form', (tester) async {
      await openForm(tester);
      await tester.tap(find.byKey(const ValueKey('numpad-5')));
      await tester.pump();
      await tester.tap(scan);
      await _settleSheet(tester);
      expect(find.text('Close without saving?'), findsOneWidget);
      await tester.tap(find.text('KEEP EDITING'));
      await _settleSheet(tester);
      expect(find.byType(EntryFormSheet), findsOneWidget);
      expect(find.text('CAPTURE STUB'), findsNothing);

      await tester.tap(scan);
      await _settleSheet(tester);
      await tester.tap(find.text('DISCARD'));
      await tester.pumpAndSettle();
      expect(find.text('CAPTURE STUB'), findsOneWidget);
      expect((_captureExtra! as CaptureArgs).startScan, isTrue);

      GoRouter.of(tester.element(find.text('CAPTURE STUB'))).pop();
      await tester.pumpAndSettle();
      await tester.tap(_addButton);
      await _settleSheet(tester);
      expect(find.byType(EntryFormSheet), findsOneWidget);
    });
  });
}
