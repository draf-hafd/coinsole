import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/widgets/app_card.dart';

BoxDecoration _decoration(WidgetTester tester) => tester
    .widget<Container>(
      find.descendant(
        of: find.byType(AppCard),
        matching: find.byType(Container),
      ),
    )
    .decoration! as BoxDecoration;

void main() {
  Future<void> pump(WidgetTester tester, Widget card) => tester.pumpWidget(
        MaterialApp(home: Scaffold(body: card)),
      );

  testWidgets('default card is flat without a border', (tester) async {
    await pump(tester, const AppCard(child: Text('x')));
    final d = _decoration(tester);
    expect(d.border, isNull);
    expect(d.color, AppColors.surface);
    expect(d.borderRadius, BorderRadius.circular(AppSizing.radiusCard));
  });

  testWidgets('bordered: true draws the standard border', (tester) async {
    await pump(tester, const AppCard(bordered: true, child: Text('x')));
    final d = _decoration(tester);
    expect((d.border! as Border).top.color, AppColors.border);
  });
}
