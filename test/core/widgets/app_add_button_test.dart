import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_add_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelarticons/pixel.dart';

Widget _host(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('+ Add memanggil onPressed dan berwarna primary/textDark tinggi 30',
      (tester) async {
    var calls = 0;
    await tester.pumpWidget(_host(AppAddButton(onPressed: () => calls++)));

    expect(find.byIcon(Pixel.plus), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);

    final size = tester.getSize(find.byType(AppAddButton));
    expect(size.height, 30);

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(AppAddButton),
        matching: find.byType(Material),
      ),
    );
    expect(material.color, AppColors.primary);

    final text = tester.widget<Text>(find.text('Add'));
    expect(text.style?.color, AppColors.textDark);

    final icon = tester.widget<Icon>(find.byIcon(Pixel.plus));
    expect(icon.color, AppColors.textDark);

    await tester.tap(find.byType(AppAddButton));
    expect(calls, 1);
  });
}
