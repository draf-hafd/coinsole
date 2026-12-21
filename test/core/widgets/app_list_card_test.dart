import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_list_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets(
      '3 baris punya tepat 2 pemisah inset 16/16 surfaceVariant dan tidak ada pemisah setelah baris terakhir',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const AppListCard(
          children: [
            Text('Row 1'),
            Text('Row 2'),
            Text('Row 3'),
          ],
        ),
      ),
    );

    final dividers = tester.widgetList<Divider>(find.byType(Divider)).toList();
    expect(dividers.length, 2);
    for (final d in dividers) {
      expect(d.indent, 16);
      expect(d.endIndent, 16);
      expect(d.color, AppColors.surfaceVariant);
      expect(d.thickness, 1);
    }

    final col = tester.widget<Column>(
      find.descendant(
        of: find.byType(AppListCard),
        matching: find.byType(Column),
      ),
    );
    expect(col.children.length, 5);
    expect(col.children.last, isA<Text>());
  });

  testWidgets('default tanpa borderColor tidak menggambar border',
      (tester) async {
    await tester.pumpWidget(
      _host(const AppListCard(children: [Text('Row 1')])),
    );

    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(AppListCard),
        matching: find.byType(Container),
      ),
    );
    final deco = container.decoration! as BoxDecoration;
    expect(deco.border, isNull);
  });

  testWidgets('borderColor menghasilkan border 1px warna tersebut',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const AppListCard(
          borderColor: AppColors.goldBorder,
          children: [Text('Active')],
        ),
      ),
    );

    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(AppListCard),
        matching: find.byType(Container),
      ),
    );
    final deco = container.decoration! as BoxDecoration;
    final border = deco.border! as Border;
    expect(border.top.color, AppColors.goldBorder);
    expect(border.top.width, 1);
  });
}
