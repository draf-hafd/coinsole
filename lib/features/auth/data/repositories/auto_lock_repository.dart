import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/cache/cache_store.dart';

/// Pass-through tipis ke [CacheStore] untuk nama opsi auto-lock.
class AutoLockRepository {
  AutoLockRepository(this._cache);

  final CacheStore _cache;

  static const key = 'auto_lock_option';

  String? read() => _cache.readString(key);

  Future<void> write(String name) => _cache.writeString(key, name);
}

final autoLockRepositoryProvider = Provider<AutoLockRepository>(
  (ref) => AutoLockRepository(ref.watch(cacheStoreProvider)),
);
