import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/features/auth/presentation/widgets/pin_prompt.dart';

Widget _host(PinPrompt prompt) => MaterialApp(
  home: Scaffold(body: Center(child: prompt)),
);

Finder _boxes(Color color, double w, double h) => find.byWidgetPredicate(
  (x) => x is Container && x.color == color && _size(x) == Size(w, h),
);

Size? _size(Container c) {
  final k = c.constraints;
  return k == null ? null : Size(k.maxWidth, k.maxHeight);
}

Finder _slotBoxes() => find.byWidgetPredicate(
  (x) => x is Container && x.decoration is BoxDecoration && _size(x) == const Size(48, 54),
);

void main() {
  testWidgets('renders four 48x54 slots', (tester) async {
    await tester.pumpWidget(_host(const PinPrompt(length: 4, filled: 0)));
    expect(_slotBoxes(), findsNWidgets(4));
  });

  testWidgets('0 filled: cursor on the first slot only', (tester) async {
    await tester.pumpWidget(_host(const PinPrompt(length: 4, filled: 0)));
    expect(_boxes(AppColors.textPrimary, 12, 12), findsNothing);
    expect(_boxes(AppColors.primary, 10, 22), findsOneWidget);
    expect(_boxes(AppColors.dotTrack, 12, 2), findsNWidgets(3));
  });

  testWidgets('2 filled: two blocks, cursor, one empty', (tester) async {
    await tester.pumpWidget(_host(const PinPrompt(length: 4, filled: 2)));
    expect(_boxes(AppColors.textPrimary, 12, 12), findsNWidgets(2));
    expect(_boxes(AppColors.primary, 10, 22), findsOneWidget);
    expect(_boxes(AppColors.dotTrack, 12, 2), findsOneWidget);
  });

  testWidgets('4 filled: four blocks and no cursor', (tester) async {
    await tester.pumpWidget(_host(const PinPrompt(length: 4, filled: 4)));
    expect(_boxes(AppColors.textPrimary, 12, 12), findsNWidgets(4));
    expect(_boxes(AppColors.primary, 10, 22), findsNothing);
  });

  testWidgets('error: red tint and border on every slot, no cursor', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const PinPrompt(length: 4, filled: 0, error: true)),
    );
    final decorated = tester
        .widgetList<Container>(find.byType(Container))
        .where((c) => c.decoration is BoxDecoration)
        .map((c) => c.decoration! as BoxDecoration)
        .toList();
    expect(decorated, hasLength(4));
    for (final d in decorated) {
      expect(d.color, AppColors.dangerBg);
      expect((d.border! as Border).top.color, AppColors.dangerBorder);
    }
    expect(_boxes(AppColors.primary, 10, 22), findsNothing);
  });

  testWidgets('screen reader hears the count, never the digits', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(const PinPrompt(length: 4, filled: 2)));
    expect(find.bySemanticsLabel('2 of 4 digits entered'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'\d digits entered')), findsOneWidget);
    handle.dispose();
  });
}
