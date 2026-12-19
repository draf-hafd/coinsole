import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/features/transactions/application/services/capture_line_composer.dart';

void main() {
  group('applyToken', () {
    test('plus prefixes marker', () {
      final r = applyToken('gaji 5jt', 8, 8, CaptureToken.plus);
      expect(r.text, '+ gaji 5jt');
      expect(r.cursor, 10);
    });

    test('minus replaces existing marker', () {
      final r = applyToken('+ gaji 5jt', 10, 10, CaptureToken.minus);
      expect(r.text, '- gaji 5jt');
      expect(r.cursor, 10);
    });

    test('plus on empty text', () {
      final r = applyToken('', 0, 0, CaptureToken.plus);
      expect(r.text, '+ ');
      expect(r.cursor, 2);
    });

    test('arrow inserts at cursor with a leading space', () {
      final r = applyToken('bca', 3, 3, CaptureToken.arrow);
      expect(r.text, 'bca >');
      expect(r.cursor, 5);
    });

    test('arrow on empty text has no leading space', () {
      final r = applyToken('', 0, 0, CaptureToken.arrow);
      expect(r.text, '>');
      expect(r.cursor, 1);
    });

    test('adm inserts after a space', () {
      final r = applyToken('100 ', 4, 4, CaptureToken.adm);
      expect(r.text, '100 adm');
      expect(r.cursor, 7);
    });

    test('k and jt attach to the number', () {
      expect(applyToken('18', 2, 2, CaptureToken.thousand).text, '18k');
      final r = applyToken('5', 1, 1, CaptureToken.million);
      expect(r.text, '5jt');
      expect(r.cursor, 3);
    });

    test('inserts in the middle and replaces selection', () {
      final r = applyToken('abcd', 1, 3, CaptureToken.thousand);
      expect(r.text, 'akd');
      expect(r.cursor, 2);
    });
  });

  group('applyPick', () {
    test('inserts at the cursor with tidy spaces', () {
      final r = applyPick('kopi 18k', 8, 8, 'Coffee');
      expect(r.text, 'kopi 18k Coffee');
      expect(r.cursor, 15);
    });

    test('inserts into an empty text without spaces', () {
      final r = applyPick('', 0, 0, 'BCA');
      expect(r.text, 'BCA');
      expect(r.cursor, 3);
    });

    test('inserts between words and adds the missing spaces', () {
      final r = applyPick('kopi 18k', 4, 4, 'gopay');
      expect(r.text, 'kopi gopay 18k');
      expect(r.cursor, 10);
    });

    test('does not double an existing space', () {
      final r = applyPick('kopi  18k', 5, 5, 'gopay');
      expect(r.text, 'kopi gopay 18k');
      final r2 = applyPick('kopi ', 5, 5, 'gopay');
      expect(r2.text, 'kopi gopay');
      expect(r2.cursor, 10);
    });

    test('replaces a selection', () {
      final r = applyPick('kopi xx 18k', 5, 7, 'gopay');
      expect(r.text, 'kopi gopay 18k');
    });

    test('replaces a recognised word in place', () {
      final r = applyPick(
        'kopi 18k gopay',
        14,
        14,
        'BCA',
        replace: (start: 9, end: 14),
      );
      expect(r.text, 'kopi 18k BCA');
      expect(r.cursor, 12);
    });

    test('replacement keeps text around it', () {
      final r = applyPick(
        'kopi gopay 18k',
        0,
        0,
        'Bank Jago',
        replace: (start: 5, end: 10),
      );
      expect(r.text, 'kopi Bank Jago 18k');
      expect(r.cursor, 14);
    });

    test('works at a position after an arrow', () {
      final r = applyPick('bca > 500k', 5, 5, 'Jago');
      expect(r.text, 'bca > Jago 500k');
    });
  });
}
