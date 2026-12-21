import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_card.dart';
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
  Map<String, Object> prefs0 = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs0);
  final prefs = await SharedPreferences.getInstance();
  final router = GoRouter(
    initialLocation: AppRoutes.settings,
    routes: [
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) => const SettingsScreen(),
      ),
      ...settingsChildRoutes,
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
  testWidgets('hub menampilkan empat kartu dan sublabel', (tester) async {
    await _pump(tester);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('offline'), findsOneWidget);
    expect(find.text('DATA'), findsOneWidget);
    expect(find.text('ENTRY'), findsOneWidget);
    final tops = [
      for (final l in ['DATA', 'ENTRY', 'BACKUP', 'SECURITY'])
        tester.getTopLeft(find.text(l)).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(find.text('BACKUP'), findsOneWidget);
    expect(find.text('SECURITY'), findsOneWidget);
    expect(find.text('Dec 2026 active · 1 total'), findsOneWidget);
    expect(find.text('1 expense · 1 income'), findsOneWidget);
    expect(find.text('1 active · 1 archived'), findsOneWidget);
    expect(find.text('Connect Google Sheets'), findsOneWidget);
    // Hanya baris mode entri; tidak ada tombol tambah periode/kategori/rekening.
    expect(find.textContaining('Add '), findsOneWidget);
    expect(find.text('Add transaction'), findsOneWidget);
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

  testWidgets('Auto-lock bernilai After 1 min emas dengan chevron', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Auto-lock'), findsOneWidget);
    final value = tester.widget<Text>(find.text('After 1 min'));
    expect(value.style?.color, AppColors.primary);
  });

  testWidgets('Auto-lock tersembunyi tanpa PIN', (tester) async {
    await _pump(tester, hasPin: false);
    expect(find.text('Auto-lock'), findsNothing);
  });

  testWidgets('Auto-lock: sheet berisi empat pilihan tanpa tombol utama', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Auto-lock'));
    await tester.pumpAndSettle();
    for (final l in ['Immediately', 'After 1 min', 'After 5 min', 'Off']) {
      expect(find.text(l), findsWidgets);
    }
    expect(find.byKey(const Key('auto-lock-selected')), findsOneWidget);
    expect(find.byType(AppButton), findsNothing);
  });

  testWidgets(
    'Auto-lock: memilih menyimpan, menutup sheet, memperbarui baris',
    (tester) async {
      final c = await _pump(tester);
      await tester.tap(find.text('Auto-lock'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('After 5 min'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('auto-lock-selected')), findsNothing);
      expect(find.text('After 5 min'), findsOneWidget);
      expect(find.text('After 1 min'), findsNothing);
      expect(
        c.read(sharedPreferencesProvider).getString('auto_lock_option'),
        'fiveMinutes',
      );
    },
  );

  testWidgets('Auto-lock: pilihan berlaku ditandai', (tester) async {
    await _pump(tester, prefs0: {'auto_lock_option': 'off'});
    await tester.tap(find.text('Auto-lock'));
    await tester.pumpAndSettle();
    final dot = tester.getCenter(find.byKey(const Key('auto-lock-selected')));
    final off = tester.getCenter(find.text('Off').last);
    expect((dot.dy - off.dy).abs(), lessThan(2));
  });

  testWidgets(
    'Entry: memilih Form menyimpan, menutup sheet, memperbarui baris',
    (tester) async {
      final c = await _pump(tester);
      expect(find.text('Add transaction'), findsOneWidget);
      expect(find.text('Terminal'), findsOneWidget);

      await tester.tap(find.text('Add transaction'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('entry-mode-selected')), findsOneWidget);
      expect(find.byType(AppButton), findsNothing);

      await tester.tap(find.text('Form'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('entry-mode-selected')), findsNothing);
      expect(find.text('Form'), findsOneWidget);
      expect(find.text('Terminal'), findsNothing);
      expect(c.read(sharedPreferencesProvider).getString('entry_mode'), 'form');
    },
  );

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

  testWidgets('kartu DATA dan SECURITY tanpa border, pemisah inset', (
    tester,
  ) async {
    await _pump(tester);
    final cards = tester.widgetList<AppCard>(find.byType(AppCard)).toList();
    // DATA, ENTRY, BACKUP, SECURITY
    expect(cards.where((c) => c.bordered), isEmpty);
    final dividers = find.byKey(const Key('settings-row-divider'));
    expect(dividers, findsNWidgets(4)); // 2 di DATA, 2 di SECURITY, 0 di ENTRY
    for (final d in tester.widgetList<Divider>(dividers)) {
      expect(d.indent, greaterThan(0));
      expect(d.endIndent, greaterThan(0));
    }
    expect(
      tester.widget<Divider>(dividers.first).color,
      AppColors.surfaceVariant,
    );
  });

  testWidgets('warna ikon dan judul baris Security', (tester) async {
    await _pump(tester);
    Color? iconOf(String title) {
      final row = find
          .ancestor(of: find.text(title), matching: find.byType(Row))
          .first;
      return tester
          .widget<Icon>(
            find.descendant(of: row, matching: find.byType(Icon)).first,
          )
          .color;
    }

    expect(iconOf('Lock App'), AppColors.primary);
    expect(iconOf('Reset PIN'), AppColors.expense);
    expect(
      tester.widget<Text>(find.text('Reset PIN')).style!.color,
      AppColors.expense,
    );
    expect(
      tester.widget<Text>(find.text('Lock App')).style!.color,
      AppColors.textPrimary,
    );
    expect(iconOf('Salary Periods'), AppColors.textSecondary);
  });
}
