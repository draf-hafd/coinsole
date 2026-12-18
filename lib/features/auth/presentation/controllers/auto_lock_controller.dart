import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/features/auth/application/services/auto_lock_service.dart';
import 'package:coinsole/features/auth/domain/models/auto_lock_option.dart';
import 'package:coinsole/features/auth/presentation/controllers/auth_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/pin_controller.dart';

/// Jam dinding; ditimpa di test.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final autoLockControllerProvider =
    NotifierProvider<AutoLockController, AutoLockOption>(
      AutoLockController.new,
    );

/// Pilihan auto-lock + penguncian saat `paused`/`resumed`. Waktu pause hanya
/// di memori. Mengunci hanya bila PIN ada (`pinControllerProvider == true`);
/// `AuthController.lock()` sendiri mengabaikan keadaan selain signed-in.
class AutoLockController extends Notifier<AutoLockOption> {
  DateTime? _pausedAt;
  int _suspended = 0;

  @override
  AutoLockOption build() => ref.read(autoLockServiceProvider).read();

  Future<void> select(AutoLockOption option) async {
    state = option;
    await ref.read(autoLockServiceProvider).write(option);
  }

  void onPaused() {
    if (_suspended > 0) return;
    if (state == AutoLockOption.immediately) {
      _lock();
      return;
    }
    _pausedAt = ref.read(nowProvider)();
  }

  void onResumed() {
    final pausedAt = _pausedAt;
    _pausedAt = null;
    if (_suspended > 0 || pausedAt == null) return;
    if (shouldLock(
      option: state,
      pausedAt: pausedAt,
      now: ref.read(nowProvider)(),
    )) {
      _lock();
    }
  }

  /// Menahan auto-lock selama [action] (mis. login Google). Penghitung, jadi
  /// bertumpuk aman; dilepas di `finally`.
  Future<T> suspendWhile<T>(Future<T> Function() action) async {
    _suspended++;
    try {
      return await action();
    } finally {
      _suspended--;
    }
  }

  void _lock() {
    if (ref.read(pinControllerProvider) != true) return;
    ref.read(authControllerProvider.notifier).lock();
  }
}
