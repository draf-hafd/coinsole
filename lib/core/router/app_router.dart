import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:coinsole/core/router/bento_stats.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/utils/today_provider.dart';
import 'package:coinsole/core/widgets/app_command_bar.dart';
import 'package:coinsole/features/budgets/domain/models/daily_allowance.dart';
import 'package:coinsole/features/budgets/presentation/states/budget_state.dart';
import 'package:coinsole/features/dashboard/domain/models/transaction_summary.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/accounts/presentation/screens/account_detail_screen.dart';
import 'package:coinsole/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:coinsole/features/categories/presentation/screens/categories_screen.dart';
import 'package:coinsole/features/salary_period/presentation/screens/salary_periods_screen.dart';
import 'package:coinsole/features/chart/presentation/screens/chart_screen.dart';
import 'package:coinsole/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:coinsole/features/settings/presentation/screens/settings_screen.dart';
import 'package:coinsole/features/transactions/presentation/screens/transaction_screen.dart';
import 'package:coinsole/features/transactions/presentation/screens/capture_screen.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';
import 'package:coinsole/features/transactions/domain/models/entry_mode.dart';
import 'package:coinsole/features/transactions/presentation/controllers/entry_mode_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/entry/entry_form_sheet.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/controllers/pin_controller.dart';
import '../../features/auth/presentation/screens/forgot_pin_screen.dart';
import '../../features/auth/presentation/screens/set_pin_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/unlock_pin_screen.dart';
import '../../features/auth/presentation/states/auth_state.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const setPin = '/set-pin';
  static const unlock = '/unlock';
  static const resetPin = '/reset-pin';
  static const String dashboard = '/';
  static const String transactions = '/transactions';
  static const String capture = '/capture';
  static const String chart = '/chart';
  static const String settings = '/settings';
  static const String salaryPeriods = '/settings/salary-periods';
  static const String categories = '/settings/categories';
  static const String accounts = '/settings/accounts';
  static const String accountDetail = '/accounts/:id';
  static String accountDetailPath(int id) => '/accounts/$id';
}

const _tabPaths = [
  AppRoutes.dashboard,
  AppRoutes.transactions,
  AppRoutes.chart,
  AppRoutes.settings,
];

/// Default date for a transaction started from the navbar's + button. On the
/// Transactions tab the form keeps following the visible range (null); every
/// other tab defaults to today, so a range parked on an old month there
/// doesn't leak into Home, Chart or Settings.
DateTime? addTransactionInitialDate({
  required String currentPath,
  required DateTime now,
}) => currentPath == AppRoutes.transactions
    ? null
    : DateTime(now.year, now.month, now.day);

/// Sub-view Settings; rute tingkat atas di luar shell sehingga bar perintah
/// tidak tampil. Dibuka dari hub lewat `push`, jadi tombol kembali menutup
/// layar dan mengembalikan ke hub.
final List<RouteBase> settingsChildRoutes = [
  GoRoute(
    path: AppRoutes.salaryPeriods,
    builder: (context, state) => const SalaryPeriodsScreen(),
  ),
  GoRoute(
    path: AppRoutes.categories,
    builder: (context, state) => const CategoriesScreen(),
  ),
  GoRoute(
    path: AppRoutes.accounts,
    builder: (context, state) => const AccountsScreen(),
  ),
];

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: _AuthRefreshNotifier(ref),
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final location = state.matchedLocation;

      if (auth is AuthUnknown) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      if (auth is AuthLocked) {
        final allowed =
            location == AppRoutes.unlock || location == AppRoutes.resetPin;
        return allowed ? null : AppRoutes.unlock;
      }

      final hasPin = ref.read(pinControllerProvider);
      if (hasPin == false) {
        return location == AppRoutes.setPin ? null : AppRoutes.setPin;
      }

      if (location == AppRoutes.splash ||
          location == AppRoutes.setPin ||
          location == AppRoutes.unlock ||
          location == AppRoutes.resetPin) {
        return AppRoutes.dashboard;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.setPin,
        name: 'setPin',

        builder: (context, state) => const SetPinScreen(),
      ),
      GoRoute(
        path: AppRoutes.unlock,
        name: 'unlock',

        builder: (context, state) => UnlockPinScreen(
          onSuccess: () => ref.read(authControllerProvider.notifier).unlock(),
        ),
      ),
      GoRoute(
        path: AppRoutes.resetPin,
        name: 'resetPin',

        builder: (context, state) => ForgotPinScreen(
          onSuccess: () => ref.read(authControllerProvider.notifier).unlock(),
        ),
      ),
      GoRoute(
        path: AppRoutes.accountDetail,
        builder: (context, state) => AccountDetailScreen(
          accountId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.capture,
        builder: (context, state) {
          final args = CaptureArgs.from(state.extra);
          return CaptureScreen(
            startDate:
                args.startDate ??
                ref.read(rangeFilterProvider).defaultEntryDate,
            startScan: args.startScan,
          );
        },
      ),
      ...settingsChildRoutes,
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) {
          return AppShell(shell: shell);
        },

        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.transactions,
                builder: (context, state) => const TransactionScreen(),
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.chart,
                builder: (context, state) => const ChartScreen(),
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],

    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text('Page not found: ${state.uri}'))),
  );
});

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen(authControllerProvider, (_, _) => notifyListeners());

    ref.listen(pinControllerProvider, (_, _) => notifyListeners());
  }
}

/// Memetakan data provider ke ringkasan sel grid perintah. `--` bila data
/// belum ada (null, loading, error). `showLock` hanya true bila PIN sudah diatur.
({BentoStats stats, bool showLock}) buildBentoStats({
  required AsyncValue<DailyAllowance> allowance,
  required AsyncValue<TransactionSummary> summary,
  required bool? hasPin,
}) {
  final a = allowance.valueOrNull;
  final perDay = a == null || a.hasNoMoney ? null : a.perDay;
  final used = a?.usedPercent;
  final count = summary.valueOrNull?.transactionCount;
  return (
    stats: BentoStats(
      home: perDay == null ? '--' : '${CurrencyFormatter.compact(perDay)}/day',
      history: count == null ? '--' : '$count entries',
      chart: used == null ? '--' : '${(used * 100).round()}% used',
      settings: 'accounts · pin',
    ),
    showLock: hasPin == true,
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _open = false;

  void _setOpen(bool value) {
    if (_open != value) setState(() => _open = value);
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    return PopScope(
      canPop: !_open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setOpen(false);
      },
      child: Scaffold(
        body: Stack(
          children: [
            SafeArea(bottom: false, child: shell),
            if (_open) ...[
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _setOpen(false),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Consumer(
                  builder: (context, ref, _) {
                    final data = _watchStats(ref);
                    return AppCommandGrid(
                      stats: data.stats,
                      currentIndex: shell.currentIndex,
                      onSelect: (index) => _onSelect(ref, index),
                      onLock: data.showLock ? () => _onLock(ref) : null,
                    );
                  },
                ),
              ),
            ],
          ],
        ),
        bottomNavigationBar: Consumer(
          builder: (_, ref, _) => AppCommandBar(
            currentIndex: shell.currentIndex,
            isOpen: _open,
            onToggle: () => _setOpen(!_open),
            onAdd: () => _onAdd(context, ref),
          ),
        ),
      ),
    );
  }

  ({BentoStats stats, bool showLock}) _watchStats(WidgetRef ref) =>
      buildBentoStats(
        allowance: ref.watch(dailyAllowanceProvider),
        summary: ref.watch(dashboardSummaryProvider),
        hasPin: ref.watch(pinControllerProvider),
      );

  void _onSelect(WidgetRef ref, int index) {
    ref.invalidate(todayProvider);
    final shell = widget.shell;
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
    _setOpen(false);
  }

  void _onLock(WidgetRef ref) {
    _setOpen(false);
    ref.read(authControllerProvider.notifier).lock();
  }

  void _onAdd(BuildContext context, WidgetRef ref) {
    _setOpen(false);
    // Aplikasi bisa terus terbuka melewati tengah malam; rentang History harus
    // sudah pindah hari sebelum tanggal awalnya dibaca.
    final date = addTransactionInitialDate(
      currentPath: _tabPaths[widget.shell.currentIndex],
      now: ref.refresh(todayProvider),
    );
    switch (ref.read(entryModeProvider)) {
      case EntryMode.terminal:
        context.push(AppRoutes.capture, extra: date);
      case EntryMode.form:
        EntryFormSheet.show(
          context,
          initialDate: date ?? ref.read(rangeFilterProvider).defaultEntryDate,
        );
    }
  }
}
