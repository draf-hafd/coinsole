import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const fonts = [
    'IBMPlexMono-Regular.ttf',
    'IBMPlexMono-Medium.ttf',
    'IBMPlexMono-SemiBold.ttf',
    'IBMPlexMono-Bold.ttf',
  ];

  test('keempat berkas font dan lisensi OFL ada', () {
    for (final f in fonts) {
      final file = File('assets/fonts/$f');
      expect(file.existsSync(), isTrue, reason: f);
      expect(file.lengthSync(), greaterThan(10000), reason: f);
    }
    final license = File('assets/fonts/OFL.txt');
    expect(license.existsSync(), isTrue);
    expect(license.readAsStringSync(), contains('SIL Open Font License'));
  });

  test('pubspec mendeklarasikan keluarga IBMPlexMono dengan bobot 400-700', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('family: IBMPlexMono'));
    for (final f in fonts) {
      expect(pubspec, contains('assets/fonts/$f'));
    }
    for (final w in ['400', '500', '600', '700']) {
      expect(pubspec, contains('weight: $w'));
    }
  });

  test('google_fonts tidak lagi menjadi dependensi', () {
    expect(File('pubspec.yaml').readAsStringSync(),
        isNot(contains('google_fonts')));
    expect(File('pubspec.lock').readAsStringSync(),
        isNot(contains('google_fonts')));
  });
}
