import 'package:coinsole/features/transactions/application/services/line_entry_parser.dart';
import 'package:coinsole/features/transactions/application/services/receipt_rows.dart';
import 'package:coinsole/features/transactions/application/services/receipt_values.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';

/// Kolom avatar di kiri; ML Kit kadang membaca inisial dan ikon lencananya
/// sebagai huruf, sejajar dengan nama atau tanggal.
const double _avatarEdge = 0.14;

/// Nominal rata kanan.
const double _amountEdge = 0.85;

final RegExp _title = RegExp(r'\baktivitas\b', caseSensitive: false);
final RegExp _amount = RegExp(
  r'^\s*([-−–+])?\s*(?:rp|idr)\.?\s*\d[\do.,]*$',
  caseSensitive: false,
);
final RegExp _label = RegExp(
  r'^(belanja|uang keluar|uang masuk|top ?up|pemasukan)$',
  caseSensitive: false,
);

/// Layar riwayat Bank Jago, atau null bila bukan. Tiap transaksi berpegang
/// pada nominalnya: keterangan sebaris di kirinya, tanggal dan label jenis di
/// baris tepat di bawahnya. Yang tidak lengkap dilewati, tidak pernah diisi
/// dari baris tetangga.
HistoryRead? readJagoHistory(
  List<RecognizedLine> lines, {
  required DateTime today,
}) {
  final rows = groupRows([
    for (final l in lines)
      if (l.left >= _avatarEdge) l,
  ]);
  final found = <(HistoryRow, double)>[];
  final dated = <int>{};
  var cut = false;
  for (final (i, row) in rows.indexed) {
    final amount = _amountOf(row);
    if (amount == null) continue;
    final description = normalizeLineText(
      row.pieces.take(amount.nameEnd).map((p) => p.text).join(' '),
    );
    final below = i + 1 < rows.length ? rows[i + 1] : null;
    final dateAt = below == null ? -1 : _dateAt(below, today);
    if (dateAt >= 0) dated.add(i + 1);
    if (dateAt < 0 || !description.contains(RegExp('[a-z]'))) {
      cut = true;
      continue;
    }
    found.add((
      HistoryRow(
        description: description,
        amount: amount.value,
        date: findDate(below!.pieces[dateAt].text, today)!,
        flow: amount.flow,
        label: below.pieces.skip(dateAt + 1).map((p) => p.text).join(' '),
      ),
      row.pieces.first.centerY,
    ));
  }

  // Judulnya juga dipakai app lain, jadi label khas Jago tetap wajib ada.
  final known = [
    for (final (row, y) in found)
      if (_label.hasMatch(row.label.trim())) y,
  ];
  final title = lines.where((l) => _title.hasMatch(l.text)).firstOrNull;
  final isHistory = title != null
      ? known.any((y) => y > title.centerY)
      : known.length >= 2;
  if (!isHistory) return null;

  // Tanggal tanpa nominal di atasnya: transaksinya terpotong di tepi atas.
  final orphan = rows.indexed.any(
    (r) => !dated.contains(r.$1) && _dateAt(r.$2, today) >= 0,
  );
  return HistoryRead(
    rows: [for (final (row, _) in found) row],
    hasCutRows: cut || orphan,
  );
}

/// Nominal di tepi kanan [row], tandanya, dan jumlah potongan di kirinya yang
/// menjadi keterangan.
({double value, HistoryFlow flow, int nameEnd})? _amountOf(ReceiptRow row) {
  final last = row.pieces.last;
  final match = _amount.firstMatch(last.text);
  final value = match == null ? null : findRupiah(last.text);
  if (value == null || value <= 0 || last.right <= _amountEdge) return null;
  var nameEnd = row.pieces.length - 1;
  var sign = match!.group(1);
  // Tanda yang terbaca sebagai potongan tersendiri tepat di kiri nominal.
  if (sign == null && nameEnd > 0) {
    final before = row.pieces[nameEnd - 1].text.trim();
    if (RegExp(r'^[-−–+]$').hasMatch(before)) {
      sign = before;
      nameEnd--;
    }
  }
  return (
    value: value,
    flow: switch (sign) {
      null => HistoryFlow.unknown,
      '+' => HistoryFlow.incoming,
      _ => HistoryFlow.outgoing,
    },
    nameEnd: nameEnd,
  );
}

/// Potongan tanggal di kolom kiri, atau -1.
int _dateAt(ReceiptRow row, DateTime today) => row.pieces.indexWhere(
  (p) => p.left < 0.5 && findDate(p.text, today) != null,
);
