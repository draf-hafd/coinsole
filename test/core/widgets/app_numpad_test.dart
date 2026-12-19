import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/utils/amount_editing_controller.dart';
import 'package:coinsole/core/widgets/app_numpad.dart';

Future<AmountEditingController> _pump(
  WidgetTester tester, {
  double amount = 0,
  int maxDigits = 12,
  VoidCallback? onDone,
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final controller = AmountEditingController(
    amount: amount,
    maxDigits: maxDigits,
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: AppNumpad(controller: controller, onDone: onDone ?? () {}),
        ),
      ),
    ),
  );
  return controller;
}

Future<void> _press(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey('numpad-$key')));
  await tester.pump();
}

void main() {
  testWidgets('typing digits builds the amount as-is', (tester) async {
    final c = await _pump(tester);
    await _press(tester, '7');
    await _press(tester, '5');
    expect(c.amount, 75);
    expect(c.text, '75');
  });

  testWidgets('000 appends three zeros', (tester) async {
    final c = await _pump(tester, amount: 75);
    await _press(tester, '000');
    expect(c.amount, 75000);
    expect(c.text, '75.000');
  });

  testWidgets('00 appends two digits', (tester) async {
    final c = await _pump(tester, amount: 5);
    await _press(tester, '00');
    expect(c.amount, 500);
  });

  testWidgets('k multiplies by a thousand', (tester) async {
    final c = await _pump(tester, amount: 75);
    await _press(tester, 'k');
    expect(c.amount, 75000);
  });

  testWidgets('jt multiplies by a million', (tester) async {
    final c = await _pump(tester, amount: 5);
    await _press(tester, 'jt');
    expect(c.amount, 5000000);
    expect(c.text, '5.000.000');
  });

  testWidgets('k, jt and 000 do nothing on an empty amount', (tester) async {
    final c = await _pump(tester);
    await _press(tester, 'k');
    await _press(tester, 'jt');
    await _press(tester, '000');
    expect(c.amount, 0);
    expect(c.text, '0');
  });

  testWidgets('a leading zero is not kept', (tester) async {
    final c = await _pump(tester);
    await _press(tester, '0');
    await _press(tester, '7');
    expect(c.amount, 7);
    expect(c.text, '7');
  });

  testWidgets('backspace drops one digit and empties at the end', (
    tester,
  ) async {
    final c = await _pump(tester, amount: 75000);
    await _press(tester, 'backspace');
    expect(c.amount, 7500);
    expect(c.text, '7.500');
    for (var i = 0; i < 4; i++) {
      await _press(tester, 'backspace');
    }
    expect(c.text, isEmpty);
    await _press(tester, 'backspace');
    expect(c.text, isEmpty);
  });

  testWidgets('the digit limit holds for digits, 000, k and jt', (
    tester,
  ) async {
    final c = await _pump(tester, amount: 123456, maxDigits: 6);
    await _press(tester, '7');
    await _press(tester, '00');
    await _press(tester, '000');
    await _press(tester, 'k');
    await _press(tester, 'jt');
    expect(c.amount, 123456);
  });

  testWidgets('Done fires the callback', (tester) async {
    var done = 0;
    await _pump(tester, onDone: () => done++);
    await _press(tester, 'done');
    expect(done, 1);
  });

  testWidgets('every key is at least 44 tall and labelled', (tester) async {
    await _pump(tester);
    for (final key in [
      '000',
      'k',
      'jt',
      'done',
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      '00',
      '0',
      'backspace',
    ]) {
      final finder = find.byKey(ValueKey('numpad-$key'));
      expect(finder, findsOneWidget, reason: key);
      expect(
        tester.getSize(finder).height,
        greaterThanOrEqualTo(44),
        reason: key,
      );
    }
    final semantics = tester.getSemantics(
      find.byKey(const ValueKey('numpad-7')),
    );
    expect(semantics.label, '7');
    expect(
      tester.getSemantics(find.byKey(const ValueKey('numpad-backspace'))).label,
      'Backspace',
    );
  });

  for (final size in const [Size(390, 844), Size(320, 568)]) {
    testWidgets('fits ${size.width.toInt()} wide without overflow', (
      tester,
    ) async {
      await _pump(tester, size: size);
      expect(tester.takeException(), isNull);
      final rect = tester.getRect(find.byType(AppNumpad));
      expect(rect.width, size.width);
      expect(rect.height, lessThan(size.height * 0.55));
      for (final key in ['000', 'k', 'jt', 'done', '1', '00', 'backspace']) {
        final r = tester.getRect(find.byKey(ValueKey('numpad-$key')));
        expect(r.left, greaterThanOrEqualTo(0), reason: key);
        expect(r.right, lessThanOrEqualTo(size.width), reason: key);
        expect(r.width, greaterThanOrEqualTo(44), reason: key);
      }
    });
  }

  group('replaceOnFirstDigit', () {
    Future<AmountEditingController> pumpReplace(WidgetTester tester) async {
      final c = AmountEditingController(amount: 67000);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: AppNumpad(
                controller: c,
                onDone: () {},
                replaceOnFirstDigit: true,
              ),
            ),
          ),
        ),
      );
      return c;
    }

    testWidgets('the first digit replaces, later digits append', (
      tester,
    ) async {
      final c = await pumpReplace(tester);
      await _press(tester, '7');
      await _press(tester, '5');
      await _press(tester, '000');
      expect(c.amount, 75000);
    });

    testWidgets('a utility acts on the current value first', (tester) async {
      final c = await pumpReplace(tester);
      await _press(tester, '000');
      expect(c.amount, 67000000);
    });

    testWidgets('k acts on the current value first', (tester) async {
      final c = await pumpReplace(tester);
      await _press(tester, 'k');
      expect(c.amount, 67000000);
    });

    testWidgets('00 as the first key replaces with zero', (tester) async {
      final c = await pumpReplace(tester);
      await _press(tester, '00');
      expect(c.amount, 0);
      await _press(tester, '9');
      expect(c.amount, 9);
    });

    testWidgets('backspace edits the value and ends replacing', (tester) async {
      final c = await pumpReplace(tester);
      await _press(tester, 'backspace');
      await _press(tester, '5');
      expect(c.amount, 67005);
    });
  });

  testWidgets('utility keys are fixed width on the left, Done on the right', (
    tester,
  ) async {
    await _pump(tester);
    final k0 = tester.getRect(find.byKey(const ValueKey('numpad-000')));
    final k1 = tester.getRect(find.byKey(const ValueKey('numpad-k')));
    final k2 = tester.getRect(find.byKey(const ValueKey('numpad-jt')));
    final done = tester.getRect(find.byKey(const ValueKey('numpad-done')));
    expect(k0.width, 45);
    expect(k1.width, 45);
    expect(k2.width, 45);
    expect(k0.left, 8);
    expect(k1.left - k0.right, 6);
    expect(done.width, 66);
    expect(done.right, 382);
    expect(done.left - k2.right, greaterThan(100));
    expect(tester.getSize(find.byKey(const ValueKey('numpad-7'))).height, 46);
  });
}
