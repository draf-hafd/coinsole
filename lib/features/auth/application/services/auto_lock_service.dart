import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/features/auth/data/repositories/auto_lock_repository.dart';
import 'package:coinsole/features/auth/domain/models/auto_lock_option.dart';

/// Membaca/menulis pilihan auto-lock; nilai tak dikenal jatuh ke `oneMinute`.
class AutoLockService {
  AutoLockService(this._repo);

  final AutoLockRepository _repo;

  AutoLockOption read() => AutoLockOption.fromName(_repo.read());

  Future<void> write(AutoLockOption option) => _repo.write(option.name);
}

final autoLockServiceProvider = Provider<AutoLockService>(
  (ref) => AutoLockService(ref.watch(autoLockRepositoryProvider)),
);
