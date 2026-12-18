import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/features/auth/application/services/auth_service.dart';
import 'package:coinsole/features/auth/application/services/pin_service.dart';
import 'package:coinsole/features/auth/data/datasources/pin_local_data_source.dart';
import 'package:coinsole/features/auth/data/repositories/pin_repository.dart';
import 'package:coinsole/features/auth/domain/models/auth_user.dart';
import 'package:coinsole/features/auth/domain/models/auto_lock_option.dart';
import 'package:coinsole/features/auth/presentation/controllers/auth_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/auto_lock_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/pin_controller.dart';
import 'package:coinsole/features/auth/presentation/states/auth_state.dart';

class _FakeAuthService implements AuthService {
  @override
  Future<void> initialize() => Future<void>.value();
  @override
  Future<AuthUser?> signIn() async => null;
  @override
  Future<void> signOut() async {}
  @override
  Stream<AuthUser?> get authStateChanges => throw UnimplementedError();
  @override
  Future<AuthUser?> lightweightAuthentication() => throw UnimplementedError();
}

class _FakePinService extends PinService {
  _FakePinService(this._hasPin) : super(PinRepository(PinLocalDataSource()));
  final bool _hasPin;
  @override
  Future<bool> hasPin() async => _hasPin;
}

Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

class _Clock {
  DateTime now = DateTime(2026, 1, 1, 12);
  void advance(Duration d) => now = now.add(d);
}

/// Container dengan PIN [hasPin]; bila ada PIN, sesi dibuka (signed-in).
Future<(ProviderContainer, _Clock)> _make({
  bool hasPin = true,
  bool unlocked = true,
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final clock = _Clock();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        await SharedPreferences.getInstance(),
      ),
      authServiceProvider.overrideWithValue(_FakeAuthService()),
      pinServiceProvider.overrideWithValue(_FakePinService(hasPin)),
      nowProvider.overrideWithValue(() => clock.now),
    ],
  );
  addTearDown(container.dispose);
  container.read(authControllerProvider);
  container.read(pinControllerProvider);
  await _settle();
  if (hasPin && unlocked) {
    container.read(authControllerProvider.notifier).unlock();
  }
  return (container, clock);
}

void main() {
  group('shouldLock', () {
    final t0 = DateTime(2026, 1, 1, 12);
    bool run(AutoLockOption o, DateTime? p, Duration d) =>
        shouldLock(option: o, pausedAt: p, now: t0.add(d));

    test('off tidak pernah mengunci', () {
      expect(run(AutoLockOption.off, t0, const Duration(days: 1)), isFalse);
    });
    test('immediately selalu mengunci', () {
      expect(run(AutoLockOption.immediately, t0, Duration.zero), isTrue);
      expect(run(AutoLockOption.immediately, null, Duration.zero), isTrue);
    });
    test('oneMinute: di bawah, tepat di, dan di atas batas', () {
      const o = AutoLockOption.oneMinute;
      expect(run(o, t0, const Duration(seconds: 59)), isFalse);
      expect(run(o, t0, const Duration(minutes: 1)), isTrue);
      expect(run(o, t0, const Duration(minutes: 2)), isTrue);
    });
    test('fiveMinutes: di bawah, tepat di, dan di atas batas', () {
      const o = AutoLockOption.fiveMinutes;
      expect(run(o, t0, const Duration(minutes: 4, seconds: 59)), isFalse);
      expect(run(o, t0, const Duration(minutes: 5)), isTrue);
      expect(run(o, t0, const Duration(minutes: 6)), isTrue);
    });
    test('pausedAt null tidak mengunci selain immediately', () {
      expect(
        run(AutoLockOption.oneMinute, null, const Duration(hours: 1)),
        isFalse,
      );
      expect(
        run(AutoLockOption.fiveMinutes, null, const Duration(hours: 1)),
        isFalse,
      );
    });
  });

  group('AutoLockOption.fromName', () {
    test('nama dikenal, tak dikenal, dan null', () {
      expect(
        AutoLockOption.fromName('fiveMinutes'),
        AutoLockOption.fiveMinutes,
      );
      expect(AutoLockOption.fromName('bogus'), AutoLockOption.oneMinute);
      expect(AutoLockOption.fromName(null), AutoLockOption.oneMinute);
    });
  });

  group('AutoLockController', () {
    test('nilai awal oneMinute, nilai tak dikenal jatuh ke awal', () async {
      var (c, _) = await _make();
      expect(c.read(autoLockControllerProvider), AutoLockOption.oneMinute);
      (c, _) = await _make(prefs: {'auto_lock_option': 'bogus'});
      expect(c.read(autoLockControllerProvider), AutoLockOption.oneMinute);
    });

    test('select menyimpan dan bertahan setelah dibaca ulang', () async {
      final (c, _) = await _make();
      await c
          .read(autoLockControllerProvider.notifier)
          .select(AutoLockOption.fiveMinutes);
      expect(c.read(autoLockControllerProvider), AutoLockOption.fiveMinutes);
      final prefs = c.read(sharedPreferencesProvider);
      expect(prefs.getString('auto_lock_option'), 'fiveMinutes');
      final (c2, _) = await _make(prefs: {'auto_lock_option': 'fiveMinutes'});
      expect(c2.read(autoLockControllerProvider), AutoLockOption.fiveMinutes);
    });

    test('1 min: 30 detik tidak mengunci, 2 menit mengunci', () async {
      final (c, clock) = await _make();
      final ctrl = c.read(autoLockControllerProvider.notifier);
      ctrl.onPaused();
      clock.advance(const Duration(seconds: 30));
      ctrl.onResumed();
      expect(c.read(authControllerProvider), isA<AuthSignedIn>());
      ctrl.onPaused();
      clock.advance(const Duration(minutes: 2));
      ctrl.onResumed();
      expect(c.read(authControllerProvider), isA<AuthLocked>());
    });

    test('immediately mengunci saat paused', () async {
      final (c, _) = await _make(prefs: {'auto_lock_option': 'immediately'});
      c.read(autoLockControllerProvider.notifier).onPaused();
      expect(c.read(authControllerProvider), isA<AuthLocked>());
    });

    test('off tidak mengunci', () async {
      final (c, clock) = await _make(prefs: {'auto_lock_option': 'off'});
      final ctrl = c.read(autoLockControllerProvider.notifier);
      ctrl.onPaused();
      clock.advance(const Duration(hours: 5));
      ctrl.onResumed();
      expect(c.read(authControllerProvider), isA<AuthSignedIn>());
    });

    test('tanpa PIN tidak mengunci (juga immediately)', () async {
      final (c, clock) = await _make(
        hasPin: false,
        prefs: {'auto_lock_option': 'immediately'},
      );
      final ctrl = c.read(autoLockControllerProvider.notifier);
      ctrl.onPaused();
      clock.advance(const Duration(hours: 1));
      ctrl.onResumed();
      expect(c.read(authControllerProvider), isA<AuthSignedIn>());
    });

    test('sudah terkunci tetap terkunci tanpa error', () async {
      final (c, clock) = await _make(unlocked: false);
      final ctrl = c.read(autoLockControllerProvider.notifier);
      expect(c.read(authControllerProvider), isA<AuthLocked>());
      ctrl.onPaused();
      clock.advance(const Duration(minutes: 10));
      ctrl.onResumed();
      expect(c.read(authControllerProvider), isA<AuthLocked>());
    });

    test(
      'suspendWhile bersarang menahan kunci dan dilepas di finally',
      () async {
        final (c, clock) = await _make(
          prefs: {'auto_lock_option': 'immediately'},
        );
        final ctrl = c.read(autoLockControllerProvider.notifier);
        await ctrl.suspendWhile(() async {
          await ctrl.suspendWhile(() async {
            ctrl.onPaused();
            clock.advance(const Duration(minutes: 10));
            ctrl.onResumed();
          });
          // masih di dalam suspend luar
          ctrl.onPaused();
          ctrl.onResumed();
          expect(c.read(authControllerProvider), isA<AuthSignedIn>());
        });
        // setelah selesai: pause biasa mengunci lagi
        ctrl.onPaused();
        expect(c.read(authControllerProvider), isA<AuthLocked>());
      },
    );

    test('suspendWhile dilepas walau action melempar', () async {
      final (c, _) = await _make(prefs: {'auto_lock_option': 'immediately'});
      final ctrl = c.read(autoLockControllerProvider.notifier);
      await expectLater(
        ctrl.suspendWhile<void>(() async => throw StateError('x')),
        throwsStateError,
      );
      ctrl.onPaused();
      expect(c.read(authControllerProvider), isA<AuthLocked>());
    });

    test('resumed tanpa paused tercatat tidak mengunci', () async {
      final (c, _) = await _make(prefs: {'auto_lock_option': 'immediately'});
      c.read(autoLockControllerProvider.notifier).onResumed();
      expect(c.read(authControllerProvider), isA<AuthSignedIn>());
    });
  });
}
