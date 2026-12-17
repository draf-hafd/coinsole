import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:pixelarticons/pixel.dart';

Widget _host(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );

double _labelWidth(WidgetTester tester, String label) =>
    tester.getSize(find.text(label)).width;

void main() {
  _variantTests();
  group('AppButton', () {
    testWidgets('renders the label uppercased', (tester) async {
      await tester.pumpWidget(
        _host(AppButton(label: 'Keep Local', onPressed: () {})),
      );
      expect(find.text('KEEP LOCAL'), findsOneWidget);
    });

    testWidgets('uppercase: false keeps the label as written', (tester) async {
      await tester.pumpWidget(
        _host(
          AppButton(label: 'Save account', uppercase: false, onPressed: () {}),
        ),
      );
      expect(find.text('Save account'), findsOneWidget);
      expect(find.text('SAVE ACCOUNT'), findsNothing);
    });

    testWidgets('a long label scales down instead of overflowing',
        (tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 96,
            child: AppButton(
              label: 'Keep Local',
              isFullWidth: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('KEEP LOCAL'), findsOneWidget);
    });

    testWidgets('two long labels share a row without overflowing',
        (tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 220,
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Keep Local',
                    size: AppButtonSize.sm,
                    isFullWidth: true,
                    onPressed: () {},
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'Restore',
                    size: AppButtonSize.sm,
                    isFullWidth: true,
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('KEEP LOCAL'), findsOneWidget);
      expect(find.text('RESTORE'), findsOneWidget);
    });

    testWidgets('a label that already fits is not scaled down',
        (tester) async {
      await tester.pumpWidget(
        _host(AppButton(label: 'Keep Local', onPressed: () {})),
      );
      final natural = _labelWidth(tester, 'KEEP LOCAL');

      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 400,
            child: AppButton(
              label: 'Keep Local',
              isFullWidth: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(_labelWidth(tester, 'KEEP LOCAL'), natural);
    });

    testWidgets('still fires onPressed and shows a loader when loading',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          AppButton(
            label: 'Restore',
            icon: Pixel.clouddownload,
            onPressed: () => taps++,
          ),
        ),
      );
      await tester.tap(find.text('RESTORE'));
      expect(taps, 1);

      await tester.pumpWidget(
        _host(
          AppButton(
            label: 'Restore',
            icon: Pixel.clouddownload,
            isLoading: true,
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byIcon(Pixel.clouddownload), findsNothing);
    });
  });

  group('AppButton flat variants', () {
    BoxDecoration decorationOf(WidgetTester tester) => tester
        .widget<AnimatedContainer>(find.byType(AnimatedContainer))
        .decoration! as BoxDecoration;

    Color labelColor(WidgetTester tester) =>
        tester.widget<Text>(find.byType(Text)).style!.color!;

    // face, border, label — design.md keputusan 5.
    final table = <AppButtonVariant, (Color, Color, Color)>{
      AppButtonVariant.primary: (
        AppColors.primary,
        AppColors.primary,
        AppColors.textDark,
      ),
      AppButtonVariant.secondary: (
        AppColors.surface,
        AppColors.border,
        AppColors.textPrimary,
      ),
      AppButtonVariant.surface: (
        AppColors.surfaceVariant,
        AppColors.border,
        AppColors.textPrimary,
      ),
      AppButtonVariant.ghost: (
        const Color(0x00000000),
        AppColors.border,
        AppColors.textPrimary,
      ),
      AppButtonVariant.danger: (
        AppColors.dangerBg,
        AppColors.dangerBorder,
        AppColors.expense,
      ),
      AppButtonVariant.expense: (
        AppColors.dangerBg,
        AppColors.expense,
        AppColors.expense,
      ),
      AppButtonVariant.income: (
        AppColors.incomeLow,
        AppColors.income,
        AppColors.textPrimary,
      ),
    };

    for (final e in table.entries) {
      testWidgets('${e.key.name}: warna latar, garis, teks, tanpa BoxShadow',
          (tester) async {
        await tester.pumpWidget(
          _host(AppButton(label: 'Go', variant: e.key, onPressed: () {})),
        );
        final d = decorationOf(tester);
        expect(d.color, e.value.$1);
        expect((d.border! as Border).top.color, e.value.$2);
        expect((d.border! as Border).top.width, 1);
        expect(labelColor(tester), e.value.$3);
        expect(d.boxShadow == null || d.boxShadow!.isEmpty, isTrue);
        expect(d.borderRadius, BorderRadius.circular(2));
      });
    }

    testWidgets('nonaktif memakai surfaceVariant, border, textMuted',
        (tester) async {
      await tester.pumpWidget(
        _host(const AppButton(label: 'Go', onPressed: null)),
      );
      final d = decorationOf(tester);
      expect(d.color, AppColors.surfaceVariant);
      expect((d.border! as Border).top.color, AppColors.border);
      expect(labelColor(tester), AppColors.textMuted);
    });

    testWidgets('ditekan: latar berubah, tidak bergeser, tidak ada bayangan',
        (tester) async {
      await tester.pumpWidget(
        _host(AppButton(label: 'Go', onPressed: () {})),
      );
      final before = tester.getTopLeft(find.byType(AnimatedContainer));
      final idle = decorationOf(tester).color;

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(AnimatedContainer)),
      );
      await tester.pump(const Duration(milliseconds: 200));

      final d = decorationOf(tester);
      expect(d.color, isNot(idle));
      expect(d.boxShadow == null || d.boxShadow!.isEmpty, isTrue);
      expect(tester.getTopLeft(find.byType(AnimatedContainer)), before);
      await gesture.up();
    });

    testWidgets('AppIconButton datar tanpa BoxShadow', (tester) async {
      await tester.pumpWidget(
        _host(AppIconButton(icon: Pixel.clouddownload, onPressed: () {})),
      );
      final d = decorationOf(tester);
      expect(d.boxShadow == null || d.boxShadow!.isEmpty, isTrue);
      expect(d.borderRadius, BorderRadius.circular(2));
      expect(d.color, const Color(0x00000000));
      expect((d.border! as Border).top.color, AppColors.border);
    });
  });
}

void _variantTests() {
  BoxDecoration deco(WidgetTester tester) => tester
      .widget<AnimatedContainer>(find.byType(AnimatedContainer))
      .decoration! as BoxDecoration;

  group('AppButton accent/inset variants', () {
    testWidgets('accent uses surfaceVariant face, gold label and goldBorder',
        (tester) async {
      await tester.pumpWidget(_host(AppButton(
        label: 'Backup Now',
        variant: AppButtonVariant.accent,
        onPressed: () {},
      )));
      final d = deco(tester);
      expect(d.color, AppColors.surfaceVariant);
      expect((d.border! as Border).top.color, AppColors.goldBorder);
      expect(tester.widget<Text>(find.text('BACKUP NOW')).style!.color,
          AppColors.primary);
    });

    testWidgets('inset uses background face, secondary label and border',
        (tester) async {
      await tester.pumpWidget(_host(AppButton(
        label: 'Restore',
        variant: AppButtonVariant.inset,
        onPressed: () {},
      )));
      final d = deco(tester);
      expect(d.color, AppColors.background);
      expect((d.border! as Border).top.color, AppColors.border);
      expect(tester.widget<Text>(find.text('RESTORE')).style!.color,
          AppColors.textSecondary);
    });

    testWidgets('disabled accent stays muted', (tester) async {
      await tester.pumpWidget(_host(const AppButton(
        label: 'Backup Now',
        variant: AppButtonVariant.accent,
        onPressed: null,
      )));
      expect(deco(tester).color, AppColors.surfaceVariant);
      expect(tester.widget<Text>(find.text('BACKUP NOW')).style!.color,
          AppColors.textMuted);
      expect((deco(tester).border! as Border).top.color, AppColors.border);
    });
  });
}
