import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/features/auth/presentation/controllers/auth_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/auto_lock_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/pin_controller.dart';
import 'package:coinsole/features/auth/presentation/states/auth_state.dart';
import 'package:coinsole/main.dart';

class _SignedIn extends AuthController {
  @override
  AuthState build() => const AuthSignedIn(null);
}

class _HasPin extends PinController {
  @override
  bool? build() => true;
}

void main() {
  Future<ProviderContainer> pump(
    WidgetTester tester,
    DateTime Function() now, {
    String option = 'oneMinute',
  }) async {
    SharedPreferences.setMockInitialValues({'auto_lock_option': option});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authControllerProvider.overrideWith(_SignedIn.new),
        pinControllerProvider.overrideWith(_HasPin.new),
        nowProvider.overrideWithValue(now),
        routerProvider.overrideWithValue(
          GoRouter(
            routes: [GoRoute(path: '/', builder: (_, _) => const Scaffold())],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const CoinsoleApp(),
      ),
    );
    await tester.pump();
    return container;
  }

  testWidgets('paused lalu resumed 2 menit kemudian mengunci (1 min)', (
    tester,
  ) async {
    var now = DateTime(2026, 1, 1, 12);
    final c = await pump(tester, () => now);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(const Duration(minutes: 2));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(c.read(authControllerProvider), isA<AuthLocked>());
  });

  testWidgets('kembali 30 detik kemudian tidak mengunci', (tester) async {
    var now = DateTime(2026, 1, 1, 12);
    final c = await pump(tester, () => now);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(const Duration(seconds: 30));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(c.read(authControllerProvider), isA<AuthSignedIn>());
  });

  testWidgets('immediately mengunci saat paused', (tester) async {
    final c = await pump(
      tester,
      () => DateTime(2026, 1, 1),
      option: 'immediately',
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(c.read(authControllerProvider), isA<AuthLocked>());
  });

  testWidgets('inactive tidak memicu kunci', (tester) async {
    final c = await pump(
      tester,
      () => DateTime(2026, 1, 1),
      option: 'immediately',
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(c.read(authControllerProvider), isA<AuthSignedIn>());
  });
}
