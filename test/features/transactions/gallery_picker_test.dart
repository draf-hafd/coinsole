import 'dart:io';

import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/features/transactions/data/datasources/gallery_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

class _FakePlatform extends ImagePickerPlatform {
  List<String> paths = const [];
  MultiImagePickerOptions? options;
  PlatformException? error;
  void Function()? onPick;

  @override
  Future<List<XFile>> getMultiImageWithOptions({
    MultiImagePickerOptions options = const MultiImagePickerOptions(),
  }) async {
    this.options = options;
    onPick?.call();
    if (error != null) throw error!;
    return [for (final path in paths) XFile(path)];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  late Directory gallery;
  late _FakePlatform platform;
  late GalleryPicker picker;

  setUp(() {
    final root = Directory.systemTemp.createTempSync('gallery_picker_test');
    temp = Directory('${root.path}/cache')..createSync();
    gallery = Directory('${root.path}/gallery')..createSync();
    addTearDown(() => root.deleteSync(recursive: true));
    picker = GalleryPicker(
      tempDirs: () async => [Directory('${root.path}/none'), temp],
    );
    platform = _FakePlatform();
    final original = ImagePickerPlatform.instance;
    ImagePickerPlatform.instance = platform;
    addTearDown(() => ImagePickerPlatform.instance = original);
  });

  File create(Directory dir, String name) =>
      File('${dir.path}/$name')..createSync(recursive: true);

  test('meminta paling banyak sepuluh gambar tanpa metadata lengkap', () async {
    platform.paths = ['${temp.path}/a.jpg'];
    expect(await picker.pick(), platform.paths);
    expect(platform.options!.limit, 10);
    expect(platform.options!.imageOptions.requestFullMetadata, isFalse);
  });

  test('kelebihan gambar dipotong dan salinannya dihapus', () async {
    final files = [for (var i = 0; i < 12; i++) create(temp, '$i.jpg')];
    platform.paths = [for (final f in files) f.path];
    expect(await picker.pick(), platform.paths.take(10));
    expect([for (final f in files) f.existsSync()], [
      for (var i = 0; i < 12; i++) i < 10,
    ]);
  });

  test('dibatalkan menghasilkan daftar kosong', () async {
    expect(await picker.pick(), isEmpty);
  });

  test('Android memakai Photo Picker; galat platform menjadi Failure', () async {
    final android = ImagePickerAndroid();
    ImagePickerPlatform.instance = android;
    await expectLater(picker.pick(), throwsA(isA<Failure>()));
    expect(android.useAndroidPhotoPicker, isTrue);
  });

  group('sebagian gambar gagal dibuka', () {
    const oldId = '26c4dbf3-b4f2-40d7-be86-41a269e15e14';
    const newId = 'd125112a-21a8-48da-9e32-304cdaa94da6';

    Future<void> expectFailure(String code, String message) async {
      platform.error = PlatformException(code: code);
      await expectLater(
        picker.pick(),
        throwsA(isA<Failure>().having((f) => f.message, 'message', message)),
      );
    }

    test('hanya folder UUID yang baru muncul yang dihapus', () async {
      final kept = [
        create(temp, '$oldId/lama.jpg'),
        create(temp, 'image_cache/a.bin'),
        create(temp, 'berkas.txt'),
        create(gallery, 'asli.jpg'),
      ];
      platform.onPick = () {
        create(temp, '$newId/baru.jpg');
        kept
          ..add(create(temp, 'folder_baru/b.bin'))
          ..add(create(temp, 'baru.tmp'))
          ..add(create(temp, '$newId-bukan/c.jpg'))
          // Berkas, bukan folder, walau namanya berpola UUID.
          ..add(create(temp, oldId.replaceFirst('2', '3')));
      };
      await expectFailure(
        'missing_valid_image_uri',
        "Couldn't load one of the images",
      );
      expect(Directory('${temp.path}/$newId').existsSync(), isFalse);
      for (final file in kept) {
        expect(file.existsSync(), isTrue, reason: file.path);
      }
    });

    test('pesan mengikuti kode galat', () async {
      for (final code in ['no_valid_image_uri', 'invalid_image']) {
        await expectFailure(code, "Couldn't load one of the images");
      }
      await expectFailure('already_active', "Couldn't open the gallery");
    });

    test('iOS: hanya berkas image_picker_ yang baru muncul', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      const id = '6B2F1D6E-1C0A-4B7E-9A53-0C9B8E0D7A11-812-0000003F';
      final kept = [create(temp, 'image_picker_lama.jpg')];
      late File copy;
      platform.onPick = () {
        copy = create(temp, 'image_picker_$id.jpg');
        kept
          ..add(create(temp, '$newId/x.jpg'))
          ..add(create(temp, 'image_picker_folder/y.jpg'))
          ..add(create(temp, 'lain/image_picker_z.jpg'))
          ..add(create(temp, 'lain.jpg'));
      };
      await expectFailure('invalid_image', "Couldn't load one of the images");
      expect(copy.existsSync(), isFalse);
      for (final file in kept) {
        expect(file.existsSync(), isTrue, reason: file.path);
      }
    });
  });

  test('discard menghapus folder UUID yang menjadi kosong saja', () async {
    const a = '26c4dbf3-b4f2-40d7-be86-41a269e15e14';
    const b = 'd125112a-21a8-48da-9e32-304cdaa94da6';
    final alone = create(temp, '$a/shot.jpg');
    final shared = create(temp, '$b/shot.jpg');
    final other = create(temp, '$b/lain.txt');
    final plain = create(temp, 'biasa/shot.jpg');
    for (final file in [alone, shared, plain]) {
      await picker.discard(file.path);
      expect(file.existsSync(), isFalse);
    }
    expect(alone.parent.existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
    expect(plain.parent.existsSync(), isTrue);
  });

  test('discard hanya menghapus salinan di folder sementara', () async {
    final copy = create(temp, 'uuid/shot.jpg');
    final original = create(gallery, 'shot.jpg');
    await picker.discard(copy.path);
    await picker.discard(original.path);
    await picker.discard('${temp.path}/../gallery/shot.jpg');
    await picker.discard('${temp.path}/hilang.jpg');
    expect(copy.existsSync(), isFalse);
    expect(original.existsSync(), isTrue);
  });
}
