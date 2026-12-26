import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/features/transactions/data/datasources/text_recognizer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('coinsole/text_recognition');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void mock(Future<Object?>? Function(MethodCall call) handler) {
    messenger.setMockMethodCallHandler(channel, handler);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  test('potongan teks beserta posisinya diteruskan apa adanya', () async {
    final calls = <MethodCall>[];
    mock((call) async {
      calls.add(call);
      return [
        {
          'text': 'Total Item',
          'left': 0.08,
          'top': 0.44,
          'right': 0.2,
          'bottom': 0.46,
        },
        {'text': '21,700', 'left': 0.85, 'top': 0, 'right': 1, 'bottom': 0.46},
      ];
    });

    final lines = await TextRecognizer().recognize('/tmp/a.jpg');

    expect(calls.single.method, 'recognize');
    expect(calls.single.arguments, '/tmp/a.jpg');
    expect(lines, hasLength(2));
    expect(lines.first.text, 'Total Item');
    expect(lines.first.left, 0.08);
    expect(lines.first.top, 0.44);
    expect(lines.first.right, 0.2);
    expect(lines.first.bottom, 0.46);
    // Angka bulat dari sisi native tidak boleh menggagalkan pembacaan.
    expect(lines.last.top, 0.0);
    expect(lines.last.right, 1.0);
  });

  test('gambar tanpa teks menghasilkan daftar kosong', () async {
    mock((_) async => <Object?>[]);
    expect(await TextRecognizer().recognize('/tmp/a.jpg'), isEmpty);
  });

  test('galat native menjadi Failure', () async {
    mock((_) async => throw PlatformException(code: 'unreadable'));
    await expectLater(
      TextRecognizer().recognize('/tmp/a.jpg'),
      throwsA(isA<Failure>()),
    );
  });

  test('kanal yang tidak terdaftar menjadi Failure', () async {
    await expectLater(
      TextRecognizer().recognize('/tmp/a.jpg'),
      throwsA(isA<Failure>()),
    );
  });
}
