import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_theme.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(body: Center(child: child)),
    ),
  );

  const box = SizedBox(width: 44, height: 44, child: Text('x'));

  double opacity(WidgetTester tester) => tester
      .renderObject<RenderAnimatedOpacity>(
        find.descendant(
          of: find.byType(AppPressable),
          matching: find.byType(FadeTransition),
        ),
      )
      .opacity
      .value;

  testWidgets('dims while held and comes back once released', (tester) async {
    await pump(tester, AppPressable(onTap: () {}, child: box));
    expect(opacity(tester), 1);

    final gesture = await tester.startGesture(tester.getCenter(find.text('x')));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(seconds: 1));
    expect(opacity(tester), 0.6);

    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(opacity(tester), inExclusiveRange(0.6, 1));
    await tester.pump(const Duration(milliseconds: 60));
    expect(opacity(tester), 1);
  });

  testWidgets('a quick tap stays dimmed for at least 80 ms', (tester) async {
    var taps = 0;
    await pump(tester, AppPressable(onTap: () => taps++, child: box));

    await tester.tap(find.text('x'));
    expect(taps, 1);
    await tester.pump();
    expect(opacity(tester), 0.6);
    await tester.pump(const Duration(milliseconds: 79));
    expect(opacity(tester), 0.6);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(AppPressable.release);
    expect(opacity(tester), 1);
  });

  testWidgets('dragging away restores it without a tap', (tester) async {
    var taps = 0;
    await pump(tester, AppPressable(onTap: () => taps++, child: box));

    final gesture = await tester.startGesture(tester.getCenter(find.text('x')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(opacity(tester), 0.6);
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(opacity(tester), 1);
    expect(taps, 0);
  });

  testWidgets('does not react without onTap', (tester) async {
    await pump(tester, const AppPressable(onTap: null, child: box));

    final gesture = await tester.startGesture(tester.getCenter(find.text('x')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(opacity(tester), 1);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a tap that disables it leaves nothing dimmed', (tester) async {
    var enabled = true;
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => AppPressable(
          onTap: enabled ? () => setState(() => enabled = false) : null,
          child: box,
        ),
      ),
    );

    await tester.tap(find.text('x'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(enabled, isFalse);
    expect(opacity(tester), 1);
  });

  testWidgets('a tap that removes it leaves no timer behind', (tester) async {
    var shown = true;
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => shown
            ? AppPressable(
                onTap: () => setState(() => shown = false),
                child: box,
              )
            : const SizedBox(),
      ),
    );

    await tester.tap(find.text('x'));
    await tester.pump();
    expect(find.byType(AppPressable), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pressing an inner one leaves the outer one alone', (
    tester,
  ) async {
    await pump(
      tester,
      AppPressable(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: AppPressable(key: const Key('in'), onTap: () {}, child: box),
        ),
      ),
    );

    final gesture = await tester.startGesture(tester.getCenter(find.text('x')));
    await tester.pump(const Duration(milliseconds: 200));
    double of(Finder f) => tester.widget<AnimatedOpacity>(f).opacity;
    expect(of(find.byType(AnimatedOpacity).first), 1);
    expect(of(find.byType(AnimatedOpacity).last), 0.6);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('keeps the size, tap action and label of an InkWell', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, InkWell(onTap: () {}, child: box));
    final size = tester.getSize(find.byType(InkWell));
    final before = tester.getSemantics(find.text('x')).getSemanticsData();

    await pump(tester, AppPressable(onTap: () {}, child: box));
    final after = tester.getSemantics(find.text('x')).getSemanticsData();
    expect(tester.getSize(find.byType(AppPressable)), size);
    expect(after.label, before.label);
    expect(after.actions, before.actions);
    expect(after.flagsCollection, before.flagsCollection);
    handle.dispose();
  });

  group('theme', () {
    /// Warna sorotan dan percikan yang benar-benar dilukis saat ditahan.
    Future<void> expectNoInk(WidgetTester tester, Finder target) async {
      final gesture = await tester.startGesture(tester.getCenter(target));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 300));
      final ink = Material.of(tester.element(target)) as RenderObject;
      final features = (ink as dynamic).debugInkFeatures as List<InkFeature>?;
      for (final feature in features ?? const <InkFeature>[]) {
        if (feature is InkHighlight) {
          expect(feature.color.a, 0, reason: '$feature');
        } else {
          expect(feature, isNot(isA<InkSplash>()));
          expect(feature, isNot(isA<InkRipple>()));
          expect(feature, isNot(isA<InkSparkle>()));
        }
      }
      await gesture.cancel();
      await tester.pumpAndSettle();
    }

    testWidgets('pressing paints no ink', (tester) async {
      await pump(
        tester,
        Column(
          children: [
            AppPressable(onTap: () {}, child: const Text('row')),
            TextButton(onPressed: () {}, child: const Text('text')),
            IconButton(onPressed: () {}, icon: const Text('icon')),
          ],
        ),
      );
      for (final text in ['row', 'text', 'icon']) {
        await expectNoInk(tester, find.text(text));
      }
    });

    testWidgets('text and icon buttons dim, other states are unchanged', (
      tester,
    ) async {
      Color? textColor(String text) =>
          DefaultTextStyle.of(tester.element(find.text(text))).style.color;
      Color? iconColor(IconData icon) =>
          IconTheme.of(tester.element(find.byIcon(icon))).color;

      Future<List<Color?>> colors(ThemeData theme) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Column(
                children: [
                  TextButton(onPressed: () {}, child: const Text('on')),
                  const TextButton(onPressed: null, child: Text('off')),
                  for (final (icon, onPressed) in [
                    (Icons.add, () {}),
                    (Icons.remove, null),
                  ])
                    IconButton(
                      style: AppTheme.pressStyle(AppColors.textSecondary),
                      onPressed: onPressed,
                      icon: Icon(icon),
                    ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return [
          textColor('on'),
          textColor('off'),
          iconColor(Icons.add),
          iconColor(Icons.remove),
        ];
      }

      final plain = await colors(
        AppTheme.dark.copyWith(
          textButtonTheme: const TextButtonThemeData(),
          iconButtonTheme: const IconButtonThemeData(),
        ),
      );
      final rest = await colors(AppTheme.dark);
      expect(rest, plain);

      for (final (finder, read) in [
        (find.text('on'), () => textColor('on')),
        (find.byIcon(Icons.add), () => iconColor(Icons.add)),
      ]) {
        final before = read()!;
        final gesture = await tester.startGesture(tester.getCenter(finder));
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pump(const Duration(milliseconds: 300));
        expect(read(), before.withValues(alpha: 0.6));
        await gesture.cancel();
        await tester.pumpAndSettle();
        expect(read(), before);
      }
    });

    testWidgets('the calendar paints no ink either', (tester) async {
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showDatePicker(
              context: context,
              initialDate: DateTime(2026, 12, 10),
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      for (final text in ['10', '17', 'OK', 'December 2026']) {
        await expectNoInk(tester, find.text(text));
      }
      await tester.tap(find.text('December 2026'));
      await tester.pumpAndSettle();
      await expectNoInk(tester, find.text('2027'));
    });
  });

  test('InkWell is only used inside AppPressable', () {
    final offenders = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            !file.path.endsWith('core/widgets/app_pressable.dart') &&
            RegExp(
              r'\b(InkWell|InkResponse)\(',
            ).hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(offenders, isEmpty);
  });
}
