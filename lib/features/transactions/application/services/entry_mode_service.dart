import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/features/transactions/data/repositories/entry_mode_repository.dart';
import 'package:coinsole/features/transactions/domain/models/entry_mode.dart';

/// Membaca/menulis mode entri.
class EntryModeService {
  EntryModeService(this._repo);

  final EntryModeRepository _repo;

  EntryMode read() => EntryMode.fromName(_repo.read());

  Future<void> write(EntryMode mode) => _repo.write(mode.name);
}

final entryModeServiceProvider = Provider<EntryModeService>(
  (ref) => EntryModeService(ref.watch(entryModeRepositoryProvider)),
);
