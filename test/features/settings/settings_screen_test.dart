import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/auth/presentation/controllers/auth_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/pin_controller.dart';
import 'package:coinsole/features/auth/presentation/states/auth_state.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/presentation/screens/categories_screen.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignedIn extends AuthController {
  @override
  AuthState build() => const AuthSignedIn(null);
}

class _Pin extends PinController {
  _Pin(this.value);
  final bool value;
  int clears = 0;

  @override
  bool? build() => value;

  @override
  Future<void> clearPin() async {
    clears++;
    state = false;
  }
}

late _Pin _pin;

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  bool hasPin = true,
  bool categoriesFail = false,
  bool accountsFail = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final router = GoRouter(
    initialLocation: AppRoutes.settings,
    routes: [
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) => const SettingsScreen(),
        routes: settingsChildRoutes,
      ),
    ],
  );
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      authControllerProvider.overrideWith(_SignedIn.new),
      pinControllerProvider.overrideWith(() => _pin = _Pin(hasPin)),
      todayProvider.overrideWithValue(DateTime(2026, 12, 17)),
      salaryPeriodProvider.overrideWith(
        (ref) async => const [
          SalaryPeriodModel(
            id: 1,
            name: 'Dec 2026',
            startDate: '2026-12-01',
            endDate: '2026-12-31',
          ),
        ],
      ),
      categoriesProvider.overrideWith((ref) async {
        if (categoriesFail) throw Exception('boom');
        return const [
          CategoryModel(id: 1, name: 'Food', type: 'expense'),
          CategoryModel(id: 2, name: 'Pay', type: 'income'),
        ];
      }),
      accountsProvider.overrideWith((ref) async {
        if (accountsFail) throw Exception('boom');
        return const [
          AccountModel(id: 1, name: 'Cash', color: '#FFD65A'),
          AccountModel(id: 2, name: 'Old', isArchived: true),
        ];
      }),
    ],
  );
  addTearDown(container.dispose);
  tester.view.physicalSize = const Size(393 * 3, 852 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('hub menampilkan tiga kartu dan sublabel', (tester) async {
    await _pump(tester);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('offline'), findsOneWidget);
    expect(find.text('DATA'), findsOneWidget);
    expect(find.text('BACKUP'), findsOneWidget);
    expect(find.text('SECURITY'), findsOneWidget);
    expect(find.text('Dec 2026 active · 1 total'), findsOneWidget);
    expect(find.text('1 expense · 1 income'), findsOneWidget);
    expect(find.text('1 active · 1 archived'), findsOneWidget);
    expect(find.text('Connect Google Sheets'), findsOneWidget);
    expect(find.textContaining('Add '), findsNothing);
    expect(find.textContaining('ADD '), findsNothing);
  });

  testWidgets('ketuk baris membuka sub-view', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();
    expect(find.byType(CategoriesScreen), findsOneWidget);
  });

  testWidgets('ketuk baris Accounts membuka layar Accounts', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Accounts'));
    await tester.pumpAndSettle();
    expect(find.byType(AccountsScreen), findsOneWidget);
  });

  testWidgets('satu sumber gagal tidak merusak yang lain', (tester) async {
    await _pump(tester, categoriesFail: true);
    expect(find.text('--'), findsOneWidget);
    expect(find.text('Dec 2026 active · 1 total'), findsOneWidget);
    expect(find.text('1 active · 1 archived'), findsOneWidget);
  });

  testWidgets('Lock App mengunci aplikasi', (tester) async {
    final c = await _pump(tester);
    await tester.tap(find.text('Lock App'));
    await tester.pump();
    expect(c.read(authControllerProvider), isA<AuthLocked>());
  });

  testWidgets('Lock App tersembunyi tanpa PIN', (tester) async {
    await _pump(tester, hasPin: false);
    expect(find.text('Lock App'), findsNothing);
    expect(find.text('Reset PIN'), findsOneWidget);
  });

  testWidgets('Auto-lock redup, bernilai Off, dan tidak bereaksi', (
    tester,
  ) async {
    final c = await _pump(tester);
    expect(find.text('Auto-lock'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
    await tester.tap(find.text('Auto-lock'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
    expect(c.read(authControllerProvider), isA<AuthSignedIn>());
  });

  testWidgets('batal pada konfirmasi Reset PIN tidak memanggil clearPin', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Reset PIN'));
    await tester.pumpAndSettle();
    expect(find.text('Reset PIN?'), findsOneWidget);
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();
    expect(_pin.clears, 0);
  });
}
