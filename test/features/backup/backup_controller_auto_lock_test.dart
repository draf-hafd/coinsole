import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/features/auth/application/services/auth_service.dart';
import 'package:coinsole/features/auth/application/services/pin_service.dart';
import 'package:coinsole/features/auth/data/datasources/pin_local_data_source.dart';
import 'package:coinsole/features/auth/data/repositories/pin_repository.dart';
import 'package:coinsole/features/auth/domain/models/auth_user.dart';
import 'package:coinsole/features/auth/presentation/controllers/auth_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/auto_lock_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/pin_controller.dart';
import 'package:coinsole/features/auth/presentation/states/auth_state.dart';
import 'package:coinsole/features/backup/application/services/backup_service.dart';
import 'package:coinsole/features/backup/presentation/controllers/backup_controller.dart';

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
  _FakePinService() : super(PinRepository(PinLocalDataSource()));
  @override
  Future<bool> hasPin() async => true;
}

class _GatedBackupService implements BackupService {
  final gate = Completer<String>();
  @override
  Future<String> connect() => gate.future;
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test(
    'connect() menahan auto-lock Immediately, berlaku lagi sesudahnya',
    () async {
      SharedPreferences.setMockInitialValues({
        'auto_lock_option': 'immediately',
      });
      final backup = _GatedBackupService();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          authServiceProvider.overrideWithValue(_FakeAuthService()),
          pinServiceProvider.overrideWithValue(_FakePinService()),
          backupServiceProvider.overrideWithValue(backup),
        ],
      );
      addTearDown(container.dispose);
      container.read(authControllerProvider);
      container.read(pinControllerProvider);
      await _settle();
      container.read(authControllerProvider.notifier).unlock();
      final lock = container.read(autoLockControllerProvider.notifier);
      final sub = container.listen(backupControllerProvider, (_, _) {});
      addTearDown(sub.close);

      final done = container.read(backupControllerProvider.notifier).connect();
      await _settle();
      lock.onPaused(); // jendela login membuat aplikasi masuk background
      lock.onResumed();
      expect(container.read(authControllerProvider), isA<AuthSignedIn>());

      backup.gate.complete('a@b.c');
      await done;
      lock.onPaused();
      expect(container.read(authControllerProvider), isA<AuthLocked>());
    },
  );
}
