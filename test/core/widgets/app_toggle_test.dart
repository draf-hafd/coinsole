import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('menyentuh toggle mati memanggil callback dengan true',
      (tester) async {
    final calls = <bool>[];
    await tester.pumpWidget(
      _host(AppToggle(value: false, onChanged: calls.add)),
    );
    await tester.tap(find.byType(AppToggle));
    expect(calls, [true]);
  });

  testWidgets('menyentuh toggle nyala memanggil callback dengan false',
      (tester) async {
    final calls = <bool>[];
    await tester.pumpWidget(
      _host(AppToggle(value: true, onChanged: calls.add)),
    );
    await tester.tap(find.byType(AppToggle));
    expect(calls, [false]);
  });

  testWidgets('tanpa callback: sentuhan diabaikan dan keadaan tetap',
      (tester) async {
    await tester.pumpWidget(
      _host(const AppToggle(value: false, onChanged: null)),
    );
    await tester.tap(find.byType(AppToggle));
    await tester.pump();
    expect(tester.widget<AppToggle>(find.byType(AppToggle)).value, isFalse);
  });

  testWidgets('keadaan nyala/mati tergambar (garis emas vs border)',
      (tester) async {
    Color borderColor() {
      final box = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(AppToggle),
          matching: find.byType(AnimatedContainer),
        ),
      );
      return ((box.decoration! as BoxDecoration).border! as Border).top.color;
    }

    await tester.pumpWidget(_host(AppToggle(value: true, onChanged: (_) {})));
    expect(borderColor(), AppColors.primary);
    await tester.pumpWidget(_host(AppToggle(value: false, onChanged: (_) {})));
    await tester.pump(const Duration(milliseconds: 200));
    expect(borderColor(), AppColors.border);
  });

  testWidgets('semantik: terbaca sebagai kontrol yang menyala',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(AppToggle(value: true, onChanged: (_) {})));
    expect(
      tester.getSemantics(find.byType(AppToggle)),
      matchesSemantics(
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('area sentuh minimal 44x44', (tester) async {
    await tester.pumpWidget(_host(AppToggle(value: false, onChanged: (_) {})));
    final size = tester.getSize(find.byType(AppToggle));
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
  });
}
