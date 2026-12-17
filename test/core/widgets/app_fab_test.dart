import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_fab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelarticons/pixel.dart';

Widget _host(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('berukuran 48x48 dengan warna emas, border goldDeep, ikon gelap', (
    tester,
  ) async {
    await tester.pumpWidget(_host(AppFab(onPressed: () {})));

    expect(tester.getSize(find.byType(AppFab)), const Size(48, 48));
    final material = tester.widget<Material>(
      find.descendant(of: find.byType(AppFab), matching: find.byType(Material)),
    );
    expect(material.color, AppColors.primary);
    final shape = material.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(4));
    expect(shape.side.color, AppColors.goldDeep);
    final icon = tester.widget<Icon>(find.byIcon(Pixel.plus));
    expect(icon.size, 20);
    expect(icon.color, AppColors.textDark);
  });

  testWidgets('menekan memanggil onPressed satu kali', (tester) async {
    var calls = 0;
    await tester.pumpWidget(_host(AppFab(onPressed: () => calls++)));
    await tester.tap(find.byType(AppFab));
    expect(calls, 1);
  });

  testWidgets('terbaca sebagai tombol "Add"', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(AppFab(onPressed: () {})));
    expect(
      tester.getSemantics(find.byType(AppFab)),
      matchesSemantics(
        label: 'Add',
        isButton: true,
        hasTapAction: true,
        hasEnabledState: false,
      ),
    );
    handle.dispose();
  });
}
