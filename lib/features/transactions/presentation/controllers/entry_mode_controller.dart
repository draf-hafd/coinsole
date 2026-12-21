import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/features/transactions/application/services/entry_mode_service.dart';
import 'package:coinsole/features/transactions/domain/models/entry_mode.dart';

final entryModeProvider = NotifierProvider<EntryModeController, EntryMode>(
  EntryModeController.new,
);

class EntryModeController extends Notifier<EntryMode> {
  @override
  EntryMode build() => ref.read(entryModeServiceProvider).read();

  Future<void> select(EntryMode mode) async {
    state = mode;
    await ref.read(entryModeServiceProvider).write(mode);
  }
}
