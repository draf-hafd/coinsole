import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';

/// Transaksi yang sudah tercatat dan jumlahnya; `type` = jenis transaksi.
typedef RecordedKey = ({String date, String type, double amount});

/// Alasan sebuah baris riwayat tidak tercentang sejak awal.
enum HistoryMark {
  recorded('Already recorded'),
  otherImage('In another image');

  const HistoryMark(this.label);

  final String label;
}

final RegExp _topUp = RegExp(r'^top ?up$', caseSensitive: false);

/// Jenis awal sebuah baris. `Top up` keluar menjadi transfer bila ada rekening
/// lain yang bisa menjadi tujuannya.
ImportKind defaultKind(HistoryRow row, {required bool canTransfer}) {
  if (row.isIncoming) return ImportKind.income;
  final topUp =
      row.flow == HistoryFlow.outgoing && _topUp.hasMatch(row.label.trim());
  return topUp && canTransfer ? ImportKind.transfer : ImportKind.expense;
}

/// Tanda tiap baris riwayat, per gambar; gambar lain mendapat daftar kosong.
///
/// Semuanya memakai hitungan: satu transaksi tercatat, atau satu kemunculan di
/// gambar lain, menandai paling banyak satu baris. Dengan begitu dua pembelian
/// yang sama pada satu hari tetap terbaca dua.
List<List<HistoryMark?>> markHistoryRows(
  List<ImageReadResult> results, {
  required Map<RecordedKey, int> recorded,
  required DateTime today,
}) {
  final marks = [
    for (final r in results)
      List<HistoryMark?>.filled(r is HistoryRead ? r.rows.length : 0, null),
  ];
  final all = [
    for (final (image, r) in results.indexed)
      if (r is HistoryRead)
        for (final (at, row) in r.rows.indexed) (image: image, at: at, row: row),
  ];
  Iterable<({int image, int at, HistoryRow row})> open() =>
      all.where((e) => marks[e.image][e.at] == null);

  // Baris yang sama di gambar sebelumnya. Yang terbanyak di satu gambar, bukan
  // jumlah semuanya, karena gambar ketiga bisa menimpa dua gambar sekaligus.
  final seen = <Object, int>{};
  for (final (image, r) in results.indexed) {
    if (r is! HistoryRead) continue;
    final here = <Object, int>{};
    for (final (at, row) in r.rows.indexed) {
      final key = (row.date, row.amount, row.flow, row.description);
      final nth = here.update(key, (n) => n + 1, ifAbsent: () => 1);
      if (nth <= (seen[key] ?? 0)) marks[image][at] = HistoryMark.otherImage;
    }
    here.forEach((key, n) {
      if (n > (seen[key] ?? 0)) seen[key] = n;
    });
  }

  // Bukti pembayaran yang sama: barisnya yang ditandai, bukan buktinya.
  for (final payment in results.whereType<PaymentRead>()) {
    final match = open()
        .where(
          (e) =>
              !e.row.isIncoming &&
              e.row.amount == payment.amount &&
              e.row.date == (payment.date ?? today),
        )
        .firstOrNull;
    if (match != null) {
      marks[match.image][match.at] = HistoryMark.otherImage;
    }
  }

  // Yang bertanda lebih dulu; baris tanpa tanda memakai sisanya.
  final left = {...recorded};
  void match(HistoryFlow flow, List<String> types) {
    for (final e in open().where((e) => e.row.flow == flow).toList()) {
      for (final type in types) {
        final key = (
          date: formatLineDate(e.row.date),
          type: type,
          amount: e.row.amount,
        );
        final count = left[key] ?? 0;
        if (count == 0) continue;
        left[key] = count - 1;
        marks[e.image][e.at] = HistoryMark.recorded;
        break;
      }
    }
  }

  match(HistoryFlow.outgoing, const ['expense', 'transfer']);
  match(HistoryFlow.incoming, const ['income', 'transfer']);
  match(HistoryFlow.unknown, const ['income', 'expense', 'transfer']);
  return marks;
}
