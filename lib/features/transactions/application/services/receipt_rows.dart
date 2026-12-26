import 'dart:math';

import 'package:coinsole/features/transactions/application/services/receipt_values.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';

/// Satu baris visual: potongan OCR yang sejajar, terurut dari kiri.
class ReceiptRow {
  const ReceiptRow(this.pieces);

  final List<RecognizedLine> pieces;

  String get text => pieces.map((p) => p.text).join(' ');
  double get height => pieces.map((p) => p.height).reduce(max);
}

/// Mengelompokkan potongan menjadi baris visual, terurut dari atas.
/// Toleransinya relatif terhadap tinggi teks agar tidak bergantung resolusi.
List<ReceiptRow> groupRows(List<RecognizedLine> lines) {
  final sorted = [...lines]..sort((a, b) => a.centerY.compareTo(b.centerY));
  final groups = <List<RecognizedLine>>[];
  for (final line in sorted) {
    if (groups.isNotEmpty) {
      final group = groups.last;
      final center =
          group.map((p) => p.centerY).reduce((a, b) => a + b) / group.length;
      final height = group.map((p) => p.height).fold(line.height, max);
      if (line.centerY - center < height / 2) {
        group.add(line);
        continue;
      }
    }
    groups.add([line]);
  }
  return [
    for (final group in groups)
      ReceiptRow(
        _joinRupiah(group..sort((a, b) => a.left.compareTo(b.left))),
      ),
  ];
}

/// `Rp` yang ditulis kecil sering terbaca terpisah dari angkanya.
List<RecognizedLine> _joinRupiah(List<RecognizedLine> pieces) {
  final prefix = RegExp(r'^[-+]?\s*(rp|idr)\.?$', caseSensitive: false);
  final result = <RecognizedLine>[];
  for (final piece in pieces) {
    if (result.isNotEmpty &&
        prefix.hasMatch(result.last.text.trim()) &&
        readAmount(piece.text) != null) {
      final head = result.removeLast();
      result.add(
        RecognizedLine(
          text: '${head.text.trim()}${piece.text.trim()}',
          left: head.left,
          top: min(head.top, piece.top),
          right: piece.right,
          bottom: max(head.bottom, piece.bottom),
        ),
      );
    } else {
      result.add(piece);
    }
  }
  return result;
}
