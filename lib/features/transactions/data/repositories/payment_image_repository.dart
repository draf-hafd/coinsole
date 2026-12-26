import 'package:coinsole/features/transactions/data/datasources/gallery_picker.dart';
import 'package:coinsole/features/transactions/data/datasources/text_recognizer.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PaymentImageRepository {
  PaymentImageRepository(this._recognizer, this._gallery);

  final TextRecognizer _recognizer;
  final GalleryPicker _gallery;

  Future<List<String>> pick() => _gallery.pick();

  Future<List<RecognizedLine>> recognize(String path) =>
      _recognizer.recognize(path);

  Future<void> discard(String path) => _gallery.discard(path);
}

final paymentImageRepositoryProvider = Provider<PaymentImageRepository>(
  (ref) => PaymentImageRepository(
    ref.watch(textRecognizerProvider),
    ref.watch(galleryPickerProvider),
  ),
);
