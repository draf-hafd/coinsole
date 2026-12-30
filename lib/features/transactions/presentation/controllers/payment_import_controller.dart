import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/auth/presentation/controllers/auto_lock_controller.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/transactions/application/services/history_matcher.dart';
import 'package:coinsole/features/transactions/application/services/payment_image_service.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:coinsole/features/transactions/presentation/states/payment_import_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Alur scan: [pick] → [read] → pilihan di sheet → [compose] → [finish].
/// Pemilik salinan sementara: dihapus oleh [cancel], apa pun jalan keluarnya.
class PaymentImportController extends AutoDisposeNotifier<PaymentImportState> {
  late PaymentImageService _service;
  List<String> _picked = const [];

  /// Berubah saat scan baru dimulai atau dibatalkan, sehingga pembacaan lama
  /// berhenti.
  int _run = 0;

  /// Penanda scan yang sedang berjalan, untuk [finish].
  int get scanId => _run;

  @override
  PaymentImportState build() {
    _service = ref.read(paymentImageServiceProvider);
    ref.onDispose(cancel);
    return PaymentImportState(today: _today);
  }

  DateTime get _today {
    final now = ref.read(nowProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  /// `false` bila pemilihan dibatalkan. Auto-lock ditahan selama pemilih
  /// gambar terbuka karena aplikasi masuk background.
  Future<bool> pick() async {
    cancel();
    final run = _run;
    final paths = await ref
        .read(autoLockControllerProvider.notifier)
        .suspendWhile(_service.pick);
    if (run != _run) {
      await _discard(paths);
      return false;
    }
    if (paths.isEmpty) return false;
    _picked = paths;
    state = PaymentImportState(today: _today, total: paths.length);
    return true;
  }

  Future<void> read(ResolvedSession session) async {
    final run = _run;
    final paths = _picked;
    final results = <ImageReadResult>[];
    for (final (i, path) in paths.indexed) {
      if (run != _run) return;
      state = state.copyWith(current: i + 1);
      results.add(await _service.read(path, today: state.today));
    }
    if (run != _run) return;
    final recorded = await _service.recordedAmounts(
      results,
      session: session,
      today: state.today,
    );
    if (run != _run) return;
    final recordedCounts = await _service.recordedCounts(
      results,
      session: session,
    );
    if (run != _run) return;
    final accounts = await ref.read(activeAccountsProvider.future);
    if (run != _run) return;
    state = state.copyWith(
      recorded: recorded,
      recordedCounts: recordedCounts,
      images: [
        for (final (i, result) in results.indexed)
          ImportImage(
            id: i,
            path: paths[i],
            result: result,
            accountId: defaultAccountId(result, accounts),
            choices: [
              if (result is HistoryRead)
                for (final row in result.rows)
                  HistoryChoice(
                    kind: defaultKind(row, canTransfer: accounts.length > 1),
                  ),
            ],
          ),
      ],
    );
  }

  /// Rekening lawan yang menjadi sama dengan rekening gambar dikosongkan.
  void setAccount(int id, int accountId) => _update(
    id,
    (i) => i.copyWith(
      accountId: accountId,
      choices: [
        for (final c in i.choices)
          c.otherAccountId == accountId
              ? c.copyWith(otherAccountId: () => null)
              : c,
      ],
    ),
  );

  void setSelected(int id, int row, bool value) =>
      _updateRow(id, row, (c) => c.copyWith(selected: value));

  void setAllSelected(int id, bool value) => _update(
    id,
    (i) => i.copyWith(
      choices: [for (final c in i.choices) c.copyWith(selected: value)],
    ),
  );

  void setKind(int id, int row, ImportKind kind) =>
      _updateRow(id, row, (c) => c.copyWith(kind: kind));

  void setOtherAccount(int id, int row, int accountId) =>
      _updateRow(id, row, (c) => c.copyWith(otherAccountId: () => accountId));

  void _updateRow(
    int id,
    int row,
    HistoryChoice Function(HistoryChoice) change,
  ) => _update(
    id,
    (i) => i.copyWith(
      choices: [
        for (final (at, c) in i.choices.indexed) at == row ? change(c) : c,
      ],
    ),
  );

  void setTotalOnly(int id, bool value) =>
      _update(id, (i) => i.copyWith(totalOnly: value));

  void remove(int id) => state = state.copyWith(
    images: [
      for (final i in state.images ?? const <ImportImage>[])
        if (i.id != id) i,
    ],
  );

  void _update(int id, ImportImage Function(ImportImage) change) =>
      state = state.copyWith(
        images: [
          for (final i in state.images ?? const <ImportImage>[])
            i.id == id ? change(i) : i,
        ],
      );

  /// Hasil yang diterima sebagai baris siap masuk ke `new entries`.
  Future<List<ImportLine>> compose() async {
    final current = state;
    final history = current.history;
    return _service.compose(
      [
        for (final image in current.images ?? const <ImportImage>[]) ...[
          for (final entry in image.entries)
            ImportEntry(
              date: image.result.date ?? current.today,
              description: entry.description,
              amount: entry.amount,
              accountId: image.accountId,
            ),
          // Riwayat tersusun terbaru dulu.
          for (final item in (history[image.id] ?? const []).reversed)
            if (item.selected)
              ImportEntry(
                date: item.row.date,
                description: item.row.description,
                amount: item.row.amount,
                accountId: item.accountId,
                kind: item.kind,
                flow: item.row.isIncoming
                    ? HistoryFlow.incoming
                    : HistoryFlow.outgoing,
                otherAccountId: item.otherAccountId,
              ),
        ],
      ],
      accounts: await ref.read(activeAccountsProvider.future),
      categories: await ref.read(activeCategoriesProvider.future),
    );
  }

  /// Dipanggil saat sheet hasil sudah hilang dari layar. Tidak berpengaruh
  /// bila scan lain sudah dimulai selama sheet itu menutup.
  void finish(int scanId) {
    if (scanId == _run) cancel();
  }

  /// Menghentikan pembacaan yang masih berjalan dan menghapus semua salinan.
  void cancel() {
    _run++;
    final paths = _picked;
    _picked = const [];
    _discard(paths);
  }

  Future<void> _discard(Iterable<String> paths) async {
    for (final path in paths) {
      await _service.discard(path);
    }
  }
}

final paymentImportControllerProvider =
    NotifierProvider.autoDispose<PaymentImportController, PaymentImportState>(
      PaymentImportController.new,
    );
