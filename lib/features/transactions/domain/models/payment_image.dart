/// Satu potongan teks hasil OCR. Posisi dinormalkan 0..1 dari kiri atas gambar.
class RecognizedLine {
  const RecognizedLine({
    required this.text,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;

  double get height => bottom - top;
  double get centerY => (top + bottom) / 2;

  @override
  String toString() => 'RecognizedLine($text)';
}

enum SourceApp { jago, alfamart, other }

/// Satu item struk; keterangan sudah berhuruf kecil dan memuat `xN` bila perlu.
class ImportedItem {
  const ImportedItem({required this.description, required this.amount});

  final String description;
  final double amount;
}

/// Hasil membaca satu gambar.
sealed class ImageReadResult {
  const ImageReadResult();

  DateTime? get date => null;

  /// Pengeluaran yang dihasilkan gambar ini.
  List<ImportedItem> entries({bool totalOnly = false}) => const [];

  /// Nominal yang dibandingkan saat mencari kemungkinan dobel.
  Set<double> get amounts => {for (final e in entries()) e.amount};
}

/// Status pembayaran berhasil: satu pengeluaran.
class PaymentRead extends ImageReadResult {
  const PaymentRead({
    required this.source,
    required this.amount,
    this.merchant,
    this.date,
  });

  final SourceApp source;
  final double amount;
  final String? merchant;
  @override
  final DateTime? date;

  @override
  List<ImportedItem> entries({bool totalOnly = false}) => [
    ImportedItem(description: merchant ?? '', amount: amount),
  ];
}

/// Struk Alfamart: satu pengeluaran per item.
class ReceiptRead extends ImageReadResult {
  const ReceiptRead({required this.items, this.total, this.date});

  final List<ImportedItem> items;
  final double? total;
  @override
  final DateTime? date;

  double get itemsTotal => items.fold(0, (sum, i) => sum + i.amount);

  @override
  List<ImportedItem> entries({bool totalOnly = false}) =>
      totalOnly && total != null
      ? [ImportedItem(description: 'alfamart', amount: total!)]
      : items;

  @override
  Set<double> get amounts => {...super.amounts, ?total};
}

/// Arah uang menurut tanda di depan nominal; [unknown] bila tanpa tanda.
enum HistoryFlow { outgoing, incoming, unknown }

/// Satu transaksi di layar riwayat; keterangannya sudah berhuruf kecil.
class HistoryRow {
  const HistoryRow({
    required this.description,
    required this.amount,
    required this.date,
    required this.flow,
    this.label = '',
  });

  final String description;
  final double amount;
  final DateTime date;
  final HistoryFlow flow;

  /// Jenis menurut aplikasi bank, misalnya `Belanja` atau `Top up`.
  final String label;

  /// Tanpa tanda, hanya label `Pemasukan` yang dianggap uang masuk.
  bool get isIncoming =>
      flow == HistoryFlow.incoming ||
      flow == HistoryFlow.unknown && label.trim().toLowerCase() == 'pemasukan';
}

/// Layar riwayat Bank Jago, terbaru dulu. [entries] kosong karena barisnya
/// dipilih satu per satu, dengan tanggal dan jenis masing-masing.
class HistoryRead extends ImageReadResult {
  const HistoryRead({required this.rows, this.hasCutRows = false});

  final List<HistoryRow> rows;

  /// Ada transaksi yang keterangan, nominal, atau tanggalnya tidak terlihat.
  final bool hasCutRows;
}

class UnreadableImage extends ImageReadResult {
  const UnreadableImage();
}

/// Pembayaran gagal, dibatalkan, tertunda, atau masih diproses.
class IncompletePayment extends ImageReadResult {
  const IncompletePayment();
}

/// Jenis yang dicatat; terpisah dari [HistoryFlow] karena dapat diganti.
enum ImportKind { expense, income, transfer }

/// Satu hasil yang diterima pengguna, sebelum menjadi teks baris.
class ImportEntry {
  const ImportEntry({
    required this.date,
    required this.description,
    required this.amount,
    this.accountId,
    this.kind = ImportKind.expense,
    this.flow = HistoryFlow.outgoing,
    this.otherAccountId,
  });

  final DateTime date;
  final String description;
  final double amount;
  final int? accountId;
  final ImportKind kind;

  /// Arah transfer terhadap [accountId]; selain `incoming` berarti keluar.
  final HistoryFlow flow;

  /// Rekening lawan; hanya untuk transfer.
  final int? otherAccountId;
}

/// Baris siap masuk ke `new entries`.
class ImportLine {
  const ImportLine({required this.date, required this.text});

  final DateTime date;
  final String text;
}
