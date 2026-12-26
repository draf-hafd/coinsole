import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// OCR di perangkat: ML Kit di Android, Apple Vision di iOS.
class TextRecognizer {
  static const _channel = MethodChannel('coinsole/text_recognition');

  Future<List<RecognizedLine>> recognize(String path) async {
    try {
      final rows = await _channel.invokeListMethod<Map<Object?, Object?>>(
        'recognize',
        path,
      );
      return [for (final row in rows ?? const []) _toLine(row)];
    } on PlatformException catch (_) {
      throw const Failure(message: "Couldn't read this image");
    } on MissingPluginException catch (_) {
      throw const Failure(message: "Couldn't read this image");
    }
  }

  RecognizedLine _toLine(Map<Object?, Object?> row) => RecognizedLine(
    text: row['text']! as String,
    left: (row['left']! as num).toDouble(),
    top: (row['top']! as num).toDouble(),
    right: (row['right']! as num).toDouble(),
    bottom: (row['bottom']! as num).toDouble(),
  );
}

final textRecognizerProvider = Provider<TextRecognizer>(
  (ref) => TextRecognizer(),
);
