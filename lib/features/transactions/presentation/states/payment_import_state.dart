import 'package:coinsole/features/transactions/application/services/history_matcher.dart';
import 'package:coinsole/features/transactions/application/services/payment_image_service.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';

/// Pilihan pengguna untuk satu baris riwayat. [selected] null = mengikuti
/// centang awal, yang bisa berubah saat gambar lain dikeluarkan.
class HistoryChoice {
  const HistoryChoice({
    required this.kind,
    this.kindSet = false,
    this.otherAccountId,
    this.selected,
  });

  final ImportKind kind;

  /// Jenisnya dipilih pengguna, bukan jenis awal.
  final bool kindSet;
  final int? otherAccountId;
  final bool? selected;

  HistoryChoice copyWith({
    ImportKind? kind,
    int? Function()? otherAccountId,
    bool? selected,
  }) => HistoryChoice(
    kind: kind ?? this.kind,
    kindSet: kindSet || kind != null,
    otherAccountId: otherAccountId == null
        ? this.otherAccountId
        : otherAccountId(),
    selected: selected ?? this.selected,
  );
}

/// Satu baris riwayat siap tampil: hasil baca, pilihan pengguna, dan tandanya.
class HistoryItem {
  const HistoryItem({
    required this.row,
    required this.choice,
    required this.accountId,
    this.mark,
  });

  final HistoryRow row;
  final HistoryChoice choice;

  /// Rekening gambarnya.
  final int? accountId;
  final HistoryMark? mark;

  ImportKind get kind => choice.kind;
  int? get otherAccountId => choice.otherAccountId;

  bool get selected =>
      choice.selected ?? (mark == null && row.flow != HistoryFlow.unknown);

  /// Nominalnya tanpa tanda dan belum diputuskan pengguna.
  bool get isUndecided =>
      row.flow == HistoryFlow.unknown && !selected && !choice.kindSet;

  /// Transfer yang belum punya kedua rekening.
  bool get needsAccount =>
      kind == ImportKind.transfer &&
      (accountId == null || otherAccountId == null);
}

/// Satu gambar di sheet hasil scan beserta pilihan pengguna.
class ImportImage {
  const ImportImage({
    required this.id,
    required this.path,
    required this.result,
    this.accountId,
    this.totalOnly = false,
    this.choices = const [],
  });

  final int id;

  /// Salinan sementara; ada selama sheet hasil terbuka.
  final String path;
  final ImageReadResult result;
  final int? accountId;
  final bool totalOnly;

  /// Pilihan per baris riwayat; kosong untuk gambar lain.
  final List<HistoryChoice> choices;

  List<ImportedItem> get entries => result.entries(totalOnly: totalOnly);

  ImportImage copyWith({
    int? accountId,
    bool? totalOnly,
    List<HistoryChoice>? choices,
  }) => ImportImage(
    id: id,
    path: path,
    result: result,
    accountId: accountId ?? this.accountId,
    totalOnly: totalOnly ?? this.totalOnly,
    choices: choices ?? this.choices,
  );
}

class PaymentImportState {
  const PaymentImportState({
    required this.today,
    this.total = 0,
    this.current = 0,
    this.images,
    this.recorded = const {},
    this.recordedCounts = const {},
  });

  final DateTime today;

  /// Jumlah gambar yang dipilih dan nomor gambar yang sedang dibaca.
  final int total;
  final int current;

  /// Null selama gambar masih dibaca.
  final List<ImportImage>? images;

  /// Nominal per tanggal yang sudah tercatat, untuk penanda dobel.
  final Map<String, Set<double>> recorded;

  /// Hitungan transaksi tercatat, untuk penanda per baris riwayat.
  final Map<RecordedKey, int> recordedCounts;

  /// Baris riwayat per ID gambar.
  Map<int, List<HistoryItem>> get history {
    final list = images ?? const <ImportImage>[];
    final marks = markHistoryRows(
      [for (final image in list) image.result],
      recorded: recordedCounts,
      today: today,
    );
    return {
      for (final (i, image) in list.indexed)
        if (image.result case HistoryRead(:final rows))
          image.id: [
            for (final (at, row) in rows.indexed)
              HistoryItem(
                row: row,
                choice: image.choices[at],
                accountId: image.accountId,
                mark: marks[i][at],
              ),
          ],
    };
  }

  Iterable<HistoryItem> get _selected =>
      history.values.expand((items) => items).where((i) => i.selected);

  int get lineCount => (images ?? const []).fold(
    _selected.length,
    (sum, i) => sum + i.entries.length,
  );

  /// Transfer tanpa asal atau tujuan tidak dapat ditulis menjadi baris.
  bool get canAdd => lineCount > 0 && !_selected.any((i) => i.needsAccount);

  /// ID gambar yang mungkin sudah tercatat atau kembar dengan gambar lain.
  Set<int> get duplicateIds {
    final list = images ?? const <ImportImage>[];
    return {
      for (final i in findDuplicates(
        [for (final image in list) image.result],
        recorded: recorded,
        today: today,
      ))
        list[i].id,
    };
  }

  PaymentImportState copyWith({
    int? current,
    List<ImportImage>? images,
    Map<String, Set<double>>? recorded,
    Map<RecordedKey, int>? recordedCounts,
  }) => PaymentImportState(
    today: today,
    total: total,
    current: current ?? this.current,
    images: images ?? this.images,
    recorded: recorded ?? this.recorded,
    recordedCounts: recordedCounts ?? this.recordedCounts,
  );
}
