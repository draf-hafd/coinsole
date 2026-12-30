import 'dart:async';

import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/features/transactions/data/datasources/gallery_picker.dart';
import 'package:coinsole/features/transactions/data/datasources/text_recognizer.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'payment_image_fixtures.dart';

/// Galeri palsu: [next] adalah nama fixture yang "dipilih".
class FakeGallery extends GalleryPicker {
  List<String> next = const [];
  final discarded = <String>[];
  int opened = 0;
  Completer<void>? gate;
  Failure? failure;

  @override
  Future<List<String>> pick() async {
    opened++;
    await gate?.future;
    if (failure != null) throw failure!;
    return next;
  }

  @override
  Future<void> discard(String path) async => discarded.add(path);

  List<Override> overrides(TextRecognizer recognizer) => [
    galleryPickerProvider.overrideWithValue(this),
    textRecognizerProvider.overrideWithValue(recognizer),
  ];
}

/// `photo` tanpa teks dan `broken` gagal; selain itu nama fixture atau [extra].
class FakeRecognizer extends TextRecognizer {
  final extra = <String, List<RecognizedLine>>{};
  final read = <String>[];
  Completer<void>? gate;

  @override
  Future<List<RecognizedLine>> recognize(String path) async {
    read.add(path);
    await gate?.future;
    if (path == 'broken') throw const Failure(message: 'x');
    if (path == 'photo') return const [];
    return extra[path] ?? loadOcrFixture(path);
  }
}
