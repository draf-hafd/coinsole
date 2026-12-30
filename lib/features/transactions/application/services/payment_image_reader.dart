import 'package:coinsole/features/transactions/application/services/history_reader.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_parser.dart';
import 'package:coinsole/features/transactions/application/services/receipt_rows.dart';
import 'package:coinsole/features/transactions/application/services/receipt_values.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';

RegExp _re(String pattern) => RegExp(pattern, caseSensitive: false);

// Selalu berarti tidak selesai, walau memuat kata berhasil.
final RegExp _cancelled = _re(
  r'\bberhasil\s+dibatalkan\b|\bpembatalan( \w+){0,2}\s+(berhasil|sukses)\b',
);
final RegExp _negatedSuccess = _re(r'\b(tidak|belum|gagal)\s+(berhasil|sukses)\b');
final RegExp _success = _re(r'\b(berhasil|sukses|success|successful)\b');
final RegExp _incomplete = _re(
  r'\b(gagal|dibatalkan|pending|menunggu|diproses|failed|unsuccessful)\b',
);

/// Mengenali jenis gambar lalu membacanya. Urutan: riwayat, status tidak
/// selesai, Alfamart, Jago, app lain, tidak terbaca. Riwayat lebih dulu karena
/// nama di dalamnya bisa memuat kata status.
ImageReadResult readPaymentImage(
  List<RecognizedLine> lines, {
  required DateTime today,
}) {
  final history = readJagoHistory(lines, today: today);
  if (history != null) return history;

  final rows = groupRows(lines);
  final text = rows.map((r) => r.text).join('\n');
  final succeeded = _success.hasMatch(text.replaceAll(_negatedSuccess, ''));
  if (_cancelled.hasMatch(text) ||
      !succeeded &&
          (_incomplete.hasMatch(text) || _negatedSuccess.hasMatch(text))) {
    return const IncompletePayment();
  }
  return _readAlfamart(rows, text, today) ??
      _readJago(rows, today) ??
      (succeeded ? _readOther(rows, text, today) : null) ??
      const UnreadableImage();
}

// --- Alfamart ---

final RegExp _totalItem = _re(r'^total\s*item\b');
final RegExp _afterItems = _re(r'^(qris|tunai|kembalian|ppn)\b');

ReceiptRead? _readAlfamart(
  List<ReceiptRow> rows,
  String text,
  DateTime today,
) {
  if (!text.toLowerCase().contains('alfamart')) return null;
  final totalAt = rows.indexWhere((r) => _totalItem.hasMatch(r.text));
  final end = totalAt >= 0
      ? totalAt
      : rows.indexWhere((r) => _afterItems.hasMatch(r.text));
  final itemRows = end < 0 ? rows : rows.sublist(0, end);
  final items = [for (final r in itemRows) ?_readItem(r)];
  if (items.isEmpty) return null;

  double? total;
  if (totalAt >= 0) {
    final last = rows[totalAt].text.split(' ').last;
    // Tanpa pemisah ribuan, angka terakhir adalah jumlah item, bukan total.
    if (_isPrice(last)) total = readAmount(last);
  }
  final dateRow = rows.where((r) => _re(r'\btgl\b').hasMatch(r.text));
  return ReceiptRead(
    items: items,
    total: total,
    date: dateRow.isEmpty ? null : findDate(dateRow.first.text, today),
  );
}

bool _isPrice(String token) {
  final value = readAmount(token);
  return value != null &&
      (token.contains(RegExp('[.,]')) || (value >= 100 && value < 1000));
}

ImportedItem? _readItem(ReceiptRow row) {
  // Tiap kata beserta nomor potongannya: jumlah yang berdiri sendiri berbeda
  // dari angka yang menjadi bagian nama (`AQUA 600`).
  final tokens = <(String, int)>[
    for (final (i, piece) in row.pieces.indexed)
      for (final word in piece.text.trim().split(RegExp(r'\s+'))) (word, i),
  ];
  if (tokens.length < 3) return null;
  final (totalText, _) = tokens.removeLast();
  final (unitText, unitPiece) = tokens.removeLast();
  bool priced(String t) => _isPrice(t) || readAmount(t) == 0;
  if (!priced(totalText) || !priced(unitText)) return null;
  final amount = readAmount(totalText)!;
  final unit = readAmount(unitText)!;
  if (amount <= 0) return null;

  int? quantity;
  if (tokens.length > 1) {
    final (word, at) = tokens.last;
    final alone = at != tokens[tokens.length - 2].$2;
    final value = RegExp(r'^\d{1,3}$').hasMatch(word) ? int.parse(word) : null;
    if (value != null && value > 0) {
      final matches = value * unit == amount;
      if (alone || (matches && (value > 1 || at == unitPiece))) {
        quantity = value;
        tokens.removeLast();
      }
    } else if (alone && RegExp(r'^[Il|]$').hasMatch(word)) {
      // Angka 1 yang terbaca sebagai huruf; jumlahnya dihitung di bawah.
      tokens.removeLast();
    }
  }
  if (quantity == null && unit > 0 && amount % unit == 0) {
    quantity = amount ~/ unit;
  }

  final name = normalizeLineText(fixZeros(tokens.map((t) => t.$1).join(' ')));
  if (!name.contains(RegExp('[a-z]'))) return null;
  return ImportedItem(
    description: (quantity ?? 1) > 1 ? '$name x$quantity' : name,
    amount: amount,
  );
}

// --- Bank Jago ---

final RegExp _storeCode = _re(r'^[a-z0-9]*\d[a-z0-9]*\s+(mpm|cpm)\s+');

PaymentRead? _readJago(List<ReceiptRow> rows, DateTime today) {
  final dateAt = rows.indexWhere((r) => _re('tanggal transfer').hasMatch(r.text));
  if (dateAt < 0) return null;
  // Yang terakhir: notifikasi di atasnya bisa memuat kalimat yang sama.
  final titleAt = rows
      .sublist(0, dateAt)
      .lastIndexWhere((r) => _re('pembayaran berhasil').hasMatch(r.text));
  final hasAction = rows.any(
    (r) => _re('kirim resi|lihat rincian').hasMatch(r.text),
  );
  if (titleAt < 0 || !hasAction) return null;

  final body = rows.sublist(titleAt + 1, dateAt);
  final amountAt = body.indexWhere((r) => findRupiah(r.text) != null);
  if (amountAt < 0) return null;

  // Inisial merchant berada di kolom kanan, sejajar dengan namanya.
  final names = [
    for (final row in body.take(amountAt))
      if (row.pieces.any((p) => p.left < 0.7))
        ReceiptRow([
          for (final p in row.pieces)
            if (p.left < 0.7) p,
        ]),
  ];
  // Kota ditulis lebih kecil di baris terakhir.
  if (names.length > 1 && names.last.height < names.first.height * 0.88) {
    names.removeLast();
  }
  final merchant = normalizeLineText(
    names.map((r) => r.text).join(' '),
  ).replaceFirst(_storeCode, '');
  return PaymentRead(
    source: SourceApp.jago,
    merchant: merchant.isEmpty ? null : merchant,
    amount: findRupiah(body[amountAt].text)!,
    date: findDate(rows.skip(dateAt).map((r) => r.text).join('\n'), today),
  );
}

// --- App lain ---

final RegExp _notPayment = _re(
  r'\b(saldo|biaya|admin|fee|poin|point|cashback|diskon|potongan)\b',
);
final RegExp _total = _re(r'(?<!sub[\s-]?)\btotal\b');
final RegExp _merchantLabel = _re(
  r'^(?:nama\s+)?(?:penerima|merchant|kepada|tujuan|dibayar ke)\b\s*:?\s*',
);
final RegExp _otherLabel = _re(r'^(id|pan|no|nomor|kode|trans\w*|pembayaran)\b');

PaymentRead? _readOther(List<ReceiptRow> rows, String text, DateTime today) {
  final amount = _paidAmount(rows);
  if (amount == null) return null;
  return PaymentRead(
    source: SourceApp.other,
    merchant: _merchant(rows),
    amount: amount,
    date: findDate(text, today),
  );
}

double? _paidAmount(List<ReceiptRow> rows) {
  double? total;
  final candidates = <(double, double)>[];
  for (final (i, row) in rows.indexed) {
    for (final (j, piece) in row.pieces.indexed) {
      final value = findRupiah(piece.text);
      if (value == null || value <= 0) continue;
      final label = _labelOf(rows, i, j);
      if (_notPayment.hasMatch(label)) continue;
      if (_total.hasMatch(label)) total = value;
      candidates.add((value, piece.height));
    }
  }
  if (total != null || candidates.isEmpty) return total;
  final tallest = candidates.map((c) => c.$2).reduce((a, b) => a > b ? a : b);
  // Tinggi hasil OCR bergoyang; yang hampir sama besar dianggap setara.
  return candidates.firstWhere((c) => c.$2 >= tallest * 0.85).$1;
}

/// Label sebuah nominal: teks di kirinya, atau di atasnya bila nominal itu
/// berdiri sendiri.
String _labelOf(List<ReceiptRow> rows, int rowAt, int pieceAt) {
  final row = rows[rowAt];
  final piece = row.pieces[pieceAt];
  final own = piece.text.split(_re(r'\b(rp|idr)')).first;
  final left = <String>[];
  for (var k = pieceAt - 1; k >= 0; k--) {
    if (findRupiah(row.pieces[k].text) != null) break;
    left.insert(0, row.pieces[k].text);
  }
  final label = [...left, own].join(' ').trim();
  if (label.contains(RegExp('[a-zA-Z]')) || rowAt == 0) return label;
  return _sameColumn(rows[rowAt - 1], piece)?.text ?? '';
}

/// Potongan di [row] yang sekolom dengan [piece].
RecognizedLine? _sameColumn(ReceiptRow row, RecognizedLine piece) {
  for (final p in row.pieces) {
    if (p.left < piece.right && piece.left < p.right) return p;
  }
  return null;
}

String? _merchant(List<ReceiptRow> rows) {
  String? accept(String? raw) {
    final value = normalizeLineText(
      (raw ?? '').replaceFirst(RegExp(r'^[\s:]+'), ''),
    );
    final usable =
        value.contains(RegExp('[a-z]')) &&
        findRupiah(value) == null &&
        !_merchantLabel.hasMatch(value);
    return usable ? value : null;
  }

  for (final (i, row) in rows.indexed) {
    for (final (j, piece) in row.pieces.indexed) {
      final match = _merchantLabel.firstMatch(piece.text.trim());
      if (match == null) continue;
      final rest = piece.text.trim().substring(match.end);
      if (_otherLabel.hasMatch(rest)) continue;
      final beside = j + 1 < row.pieces.length
          ? row.pieces.skip(j + 1).map((p) => p.text).join(' ')
          : null;
      final found =
          accept(rest) ??
          accept(beside) ??
          (i + 1 < rows.length
              ? accept(_sameColumn(rows[i + 1], piece)?.text)
              : null);
      if (found != null) return found;
    }
  }
  return null;
}
