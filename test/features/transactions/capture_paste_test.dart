import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/features/transactions/application/services/capture_hint.dart';
import 'package:coinsole/features/transactions/application/services/capture_paste.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';

ResolvedLine resolved(ParsedLine parsed, {LineIssue? issue}) => ResolvedLine(
  index: 0,
  parsed: parsed,
  date: DateTime(2026, 12, 11),
  issue: issue,
);

void main() {
  group('splitPaste', () {
    test('three lines into an empty line', () {
      final r = splitPaste(
        '',
        'kopi 18k gopay\n+ gaji 5jt bca\nbca > jago 500k',
        '',
      );
      expect(r.lines, ['kopi 18k gopay', '+ gaji 5jt bca', 'bca > jago 500k']);
      expect(r.focusLine, 2);
      expect(r.cursor, 'bca > jago 500k'.length);
    });

    test('date lines stay as lines', () {
      final r = splitPaste(
        '',
        '11/06\nkopi 18k gopay\n12/06\nramen 67k dana',
        '',
      );
      expect(r.lines, ['11/06', 'kopi 18k gopay', '12/06', 'ramen 67k dana']);
    });

    test('blank lines are dropped', () {
      final r = splitPaste('', 'a 1k\n\n\nb 2k', '');
      expect(r.lines, ['a 1k', 'b 2k']);
    });

    test('paste in the middle joins before and after', () {
      final r = splitPaste('kopi ', '18k\nramen 67k', 'gopay');
      expect(r.lines, ['kopi 18k', 'ramen 67k gopay']);
      expect(r.cursor, 'ramen 67k'.length);
    });

    test('single line is inserted at the cursor', () {
      final r = splitPaste('kopi ', '18k', ' gopay');
      expect(r.lines, ['kopi 18k gopay']);
      expect(r.cursor, 8);
    });

    test('windows and mac separators match unix', () {
      final unix = splitPaste('', 'a\nb\nc', '').lines;
      expect(splitPaste('', 'a\r\nb\r\nc', '').lines, unix);
      expect(splitPaste('', 'a\rb\rc', '').lines, unix);
    });

    test('tabs become spaces', () {
      expect(splitPaste('', 'kopi\t18k\nx', '').lines.first, 'kopi 18k');
    });

    test('only blank lines keeps the surrounding text', () {
      final r = splitPaste('ab', '\n\n', 'cd');
      expect(r.lines, ['abcd']);
      expect(r.cursor, 2);
    });

    test('a trailing newline yields a single line', () {
      final r = splitPaste('', 'kopi 18k\n', '');
      expect(r.lines, ['kopi 18k']);
    });

    test('capped at 300 lines', () {
      final r = splitPaste('', List.generate(350, (i) => 'x$i').join('\n'), '');
      expect(r.lines, hasLength(300));
      expect(r.truncated, isTrue);
      expect(splitPaste('', 'a\nb', '').truncated, isFalse);
    });
  });

  group('captureHintFor', () {
    test('account only', () {
      final line = resolved(
        const TransferLine(fromAccountId: 1),
        issue: LineIssue.noPrice,
      );
      expect(captureHintFor(line, 'bca'), captureHintTransfer);
    });

    test('transfer with arrow or amount has no transfer hint', () {
      final line = resolved(
        const TransferLine(fromAccountId: 1),
        issue: LineIssue.needDestination,
      );
      expect(captureHintFor(line, 'bca >'), isNull);
      final withAmount = resolved(
        const TransferLine(fromAccountId: 1, amount: 5000),
        issue: LineIssue.needDestination,
      );
      expect(captureHintFor(withAmount, 'bca 5k'), isNull);
    });

    test('needs category', () {
      final line = resolved(
        const EntryLine(
          isIncome: false,
          description: 'nasi uduk',
          amount: 25000,
          accountId: 4,
        ),
        issue: LineIssue.needCategory,
      );
      expect(captureHintFor(line, 'nasi uduk 25k cash'), captureHintCategory);
    });

    test('needs account', () {
      final line = resolved(
        const EntryLine(isIncome: false, description: 'kopi', amount: 18000),
        issue: LineIssue.needAccount,
      );
      expect(captureHintFor(line, 'kopi 18k'), captureHintAccount);
    });

    test('ready, blank, date and unresolved have none', () {
      expect(
        captureHintFor(
          resolved(
            const EntryLine(isIncome: false, description: 'a', amount: 1),
          ),
          'a 1',
        ),
        isNull,
      );
      expect(captureHintFor(resolved(const BlankLine()), ''), isNull);
      expect(
        captureHintFor(
          resolved(DateLine(date: DateTime(2026, 6, 11))),
          '11/06',
        ),
        isNull,
      );
      expect(captureHintFor(null, 'x'), isNull);
    });
  });
}
