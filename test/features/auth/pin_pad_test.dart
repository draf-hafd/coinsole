import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/features/auth/presentation/widgets/pin_pad.dart';
import 'package:pixelarticons/pixel.dart';

Widget _host({
  required ValueChanged<String> onDigit,
  required VoidCallback onBackspace,
  bool enabled = true,
}) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: PinPad(onDigit: onDigit, onBackspace: onBackspace, enabled: enabled),
    ),
  ),
);

void main() {
  testWidgets('digits call onDigit', (tester) async {
    final digits = <String>[];
    await tester.pumpWidget(_host(onDigit: digits.add, onBackspace: () {}));
    for (final d in ['1', '5', '0']) {
      await tester.tap(find.text(d));
    }
    expect(digits, ['1', '5', '0']);
  });

  testWidgets('delete calls onBackspace and is a neutral Pixel.delete', (
    tester,
  ) async {
    var deletes = 0;
    await tester.pumpWidget(_host(onDigit: (_) {}, onBackspace: () => deletes++));
    final icon = tester.widget<Icon>(find.byIcon(Pixel.delete));
    expect(icon.color, isNot(const Color(0xFFF06464)));
    await tester.tap(find.byIcon(Pixel.delete));
    expect(deletes, 1);
    expect(find.text('DEL'), findsNothing);
  });

  testWidgets('disabled pad calls nothing', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      _host(onDigit: (_) => calls++, onBackspace: () => calls++, enabled: false),
    );
    await tester.tap(find.text('7'));
    await tester.tap(find.byIcon(Pixel.delete));
    expect(calls, 0);
  });

  testWidgets('every key is at least 44x44 (height 58) and bottom-left is empty', (
    tester,
  ) async {
    await tester.pumpWidget(_host(onDigit: (_) {}, onBackspace: () {}));
    for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0']) {
      final size = tester.getSize(
        find.ancestor(of: find.text(d), matching: find.byType(Container)).first,
      );
      expect(size.width, greaterThanOrEqualTo(44), reason: d);
      expect(size.height, 58, reason: d);
    }
    final del = tester.getSize(
      find.ancestor(of: find.byIcon(Pixel.delete), matching: find.byType(Container)).first,
    );
    expect(del.width, greaterThanOrEqualTo(44));
    expect(del.height, greaterThanOrEqualTo(44));
    // 11 keys: 9 digits + 0 + delete; bottom-left cell holds none.
    expect(find.byType(GestureDetector), findsNWidgets(11));
    final zero = tester.getTopLeft(find.text('0')).dx;
    final one = tester.getTopLeft(find.text('1')).dx;
    expect(zero, greaterThan(one));
  });

  testWidgets('delete is announced as "Delete"', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(onDigit: (_) {}, onBackspace: () {}));
    expect(find.bySemanticsLabel('Delete'), findsOneWidget);
    expect(find.bySemanticsLabel('5'), findsOneWidget);
    handle.dispose();
  });
}
