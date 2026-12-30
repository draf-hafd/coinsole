import 'dart:convert';
import 'dart:io';

import 'package:coinsole/features/transactions/domain/models/payment_image.dart';

/// Keluaran OCR asli: `<jago|alfamart>_<android|ios>`.
List<RecognizedLine> loadOcrFixture(String name) {
  final file = File('test/fixtures/payment_images/$name.json');
  return [
    for (final row in jsonDecode(file.readAsStringSync()) as List)
      RecognizedLine(
        text: row['text'] as String,
        left: (row['left'] as num).toDouble(),
        top: (row['top'] as num).toDouble(),
        right: (row['right'] as num).toDouble(),
        bottom: (row['bottom'] as num).toDouble(),
      ),
  ];
}

/// Potongan buatan untuk skenario yang tidak punya contoh gambar.
RecognizedLine piece(
  String text,
  double left,
  double top, {
  double height = 0.01,
  double? right,
}) => RecognizedLine(
  text: text,
  left: left,
  top: top,
  right: right ?? left + text.length * 0.012,
  bottom: top + height,
);
