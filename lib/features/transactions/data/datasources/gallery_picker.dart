import 'dart:io';

import 'package:coinsole/core/error/failure.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Memilih gambar dari galeri. Pemilih menyalin gambar ke folder sementara
/// aplikasi; salinan itu dibuang lewat [discard].
class GalleryPicker {
  GalleryPicker({Future<List<Directory>> Function()? tempDirs})
    : _tempDirs = tempDirs ?? _appTempDirs;

  final Future<List<Directory>> Function() _tempDirs;

  static const maxImages = 10;

  /// Kode galat paket saat sebuah gambar tidak dapat dibuka (terhapus atau foto
  /// cloud yang gagal diambil); seluruh pilihan ikut batal.
  static const _unreadableCodes = {
    'missing_valid_image_uri', // Android, beberapa gambar
    'no_valid_image_uri', // Android, satu gambar
    'invalid_image', // iOS
  };

  /// Di Android tiap salinan berada di folder bernama UUID sendiri.
  static final _uuid = RegExp(
    r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  /// Kosong bila dibatalkan.
  Future<List<String>> pick() async {
    final platform = ImagePickerPlatform.instance;
    // Photo Picker tidak memerlukan izin galeri.
    if (platform is ImagePickerAndroid) platform.useAndroidPhotoPicker = true;
    final before = await _copies();
    final List<XFile> files;
    try {
      files = await ImagePicker().pickMultiImage(
        limit: maxImages,
        requestFullMetadata: false,
      );
    } on PlatformException catch (e) {
      // Paket tidak memberi tahu path yang sudah terlanjur disalin.
      final isAndroid = defaultTargetPlatform == TargetPlatform.android;
      for (final path in (await _copies()).difference(before)) {
        await _delete(
          isAndroid ? Directory(path) : File(path),
          recursive: isAndroid,
        );
      }
      throw Failure(
        message: _unreadableCodes.contains(e.code)
            ? "Couldn't load one of the images"
            : "Couldn't open the gallery",
      );
    }
    // `limit` tidak selalu dipatuhi di Android lama.
    final paths = [for (final f in files) f.path];
    for (final extra in paths.skip(maxImages)) {
      await discard(extra);
    }
    return paths.take(maxImages).toList();
  }

  /// Salinan milik paket yang ada saat ini, menurut pola platformnya: folder
  /// UUID di Android, berkas `image_picker_*` langsung di `tmp` di iOS.
  Future<Set<String>> _copies() async {
    final isCopy = switch (defaultTargetPlatform) {
      TargetPlatform.android =>
        (FileSystemEntity e) =>
            e is Directory && _uuid.hasMatch(p.basename(e.path)),
      TargetPlatform.iOS =>
        (FileSystemEntity e) =>
            e is File && p.basename(e.path).startsWith('image_picker_'),
      _ => (FileSystemEntity e) => false,
    };
    final found = <String>{};
    for (final dir in await _tempDirs()) {
      try {
        await for (final entry in dir.list(followLinks: false)) {
          if (isCopy(entry)) found.add(entry.path);
        }
      } on FileSystemException catch (_) {
        // Folder sementara tidak ada atau tidak terbaca.
      }
    }
    return found;
  }

  Future<void> _delete(FileSystemEntity entity, {bool recursive = false}) async {
    try {
      await entity.delete(recursive: recursive);
    } on FileSystemException catch (_) {
      // Sudah tidak ada, atau foldernya masih berisi berkas lain.
    }
  }

  /// Menghapus salinan [path] beserta folder UUID-nya yang menjadi kosong,
  /// hanya bila berada di folder sementara aplikasi.
  Future<void> discard(String path) async {
    try {
      final file = await File(path).resolveSymbolicLinks();
      for (final dir in await _tempDirs()) {
        if (!dir.existsSync()) continue;
        final root = await dir.resolveSymbolicLinks();
        if (!p.isWithin(root, file)) continue;
        await _delete(File(file));
        final parent = p.dirname(file);
        if (p.isWithin(root, parent) && _uuid.hasMatch(p.basename(parent))) {
          await _delete(Directory(parent));
        }
        return;
      }
    } on FileSystemException catch (_) {
      // Sudah tidak ada; folder sementara juga dibersihkan oleh sistem.
    }
  }

  // Di iOS salinan berada di `tmp`, sedangkan path_provider menunjuk `Caches`.
  static Future<List<Directory>> _appTempDirs() async => [
    await getTemporaryDirectory(),
    Directory.systemTemp,
  ];
}

final galleryPickerProvider = Provider<GalleryPicker>((ref) => GalleryPicker());
