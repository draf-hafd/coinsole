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

class UnreadableImage extends ImageReadResult {
  const UnreadableImage();
}

/// Pembayaran gagal, dibatalkan, tertunda, atau masih diproses.
class IncompletePayment extends ImageReadResult {
  const IncompletePayment();
}

/// Satu pengeluaran yang diterima pengguna, sebelum menjadi teks baris.
class ImportEntry {
  const ImportEntry({
    required this.date,
    required this.description,
    required this.amount,
    this.accountId,
  });

  final DateTime date;
  final String description;
  final double amount;
  final int? accountId;
}

/// Baris siap masuk ke `new entries`.
class ImportLine {
  const ImportLine({required this.date, required this.text});

  final DateTime date;
  final String text;
}
