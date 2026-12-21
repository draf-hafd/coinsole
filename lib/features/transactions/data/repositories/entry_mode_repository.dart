import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/cache/cache_store.dart';

/// Pass-through tipis ke [CacheStore] untuk nama mode entri.
class EntryModeRepository {
  EntryModeRepository(this._cache);

  final CacheStore _cache;

  static const key = 'entry_mode';

  String? read() => _cache.readString(key);

  Future<void> write(String name) => _cache.writeString(key, name);
}

final entryModeRepositoryProvider = Provider<EntryModeRepository>(
  (ref) => EntryModeRepository(ref.watch(cacheStoreProvider)),
);
