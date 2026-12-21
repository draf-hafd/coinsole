import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/features/transactions/domain/models/entry_mode.dart';
import 'package:coinsole/features/transactions/presentation/controllers/entry_mode_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('nilai awal Terminal', () async {
    final c = await _container();
    expect(c.read(entryModeProvider), EntryMode.terminal);
  });

  test('nilai tak dikenal jatuh ke Terminal', () async {
    final c = await _container({'entry_mode': 'voice'});
    expect(c.read(entryModeProvider), EntryMode.terminal);
  });

  test('pilihan tersimpan dan terbaca lagi', () async {
    final c = await _container();
    await c.read(entryModeProvider.notifier).select(EntryMode.form);
    expect(c.read(entryModeProvider), EntryMode.form);
    expect(c.read(sharedPreferencesProvider).getString('entry_mode'), 'form');

    final again = await _container({'entry_mode': 'form'});
    expect(again.read(entryModeProvider), EntryMode.form);
  });
}
