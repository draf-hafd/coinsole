import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:pixelarticons/pixel.dart';

Widget _host({bool? enableDrag, bool docked = false, Widget? trailing}) => MaterialApp(
  home: Scaffold(
    body: Builder(
      builder: (context) => TextButton(
        onPressed: () {
          Widget sheet(BuildContext _) =>
              AppBottomSheetFrame(
                title: 'SHEET',
                docked: docked,
                trailing: trailing,
                child: const Text('body'),
              );
          if (enableDrag == null) {
            showAppBottomSheet<void>(context: context, builder: sheet);
          } else {
            showAppBottomSheet<void>(
              context: context,
              enableDrag: enableDrag,
              builder: sheet,
            );
          }
        },
        child: const Text('open'),
      ),
    ),
  ),
);

ModalBottomSheetRoute<void> _route(WidgetTester tester) =>
    ModalRoute.of(tester.element(find.text('body')))!
        as ModalBottomSheetRoute<void>;

void main() {
  testWidgets('a sheet takes 420ms to open', (tester) async {
    await tester.pumpWidget(_host());
    await tester.tap(find.text('open'));
    await tester.pump();
    final route = _route(tester);

    await tester.pump(const Duration(milliseconds: 400));
    expect(route.animation!.status, AnimationStatus.forward);
    await tester.pump(const Duration(milliseconds: 30));
    expect(route.animation!.status, AnimationStatus.completed);
  });

  testWidgets('a sheet takes 280ms to close', (tester) async {
    await tester.pumpWidget(_host());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    Navigator.of(tester.element(find.text('body'))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    expect(find.text('body'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 30));
    await tester.pump();
    expect(find.text('body'), findsNothing);
  });

  Future<void> dragHeaderDown(WidgetTester tester) async {
    await tester.drag(find.text('SHEET'), const Offset(0, 600));
    await tester.pumpAndSettle();
  }

  testWidgets('a sheet can be dragged down to close by default', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await dragHeaderDown(tester);

    expect(find.text('body'), findsNothing);
  });

  testWidgets('a sheet can opt out of dragging', (tester) async {
    await tester.pumpWidget(_host(enableDrag: false));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await dragHeaderDown(tester);

    expect(find.text('body'), findsOneWidget);
  });

  testWidgets('a sheet decelerates in and accelerates out', (tester) async {
    await tester.pumpWidget(_host());
    await tester.tap(find.text('open'));
    await tester.pump();

    final style = _route(tester).sheetAnimationStyle!;
    expect(style.curve, Easing.emphasizedDecelerate);
    expect(style.reverseCurve, const FlippedCurve(Easing.emphasizedAccelerate));
  });

  testWidgets('the sheet surface keeps its border over the scrim',
      (tester) async {
    await tester.pumpWidget(_host());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final card = tester.widget<AppCard>(
      find.ancestor(of: find.text('body'), matching: find.byType(AppCard)).first,
    );
    expect(card.bordered, isTrue);
  });

  group('docked', () {
    Future<void> open(
      WidgetTester tester, {
      Widget? trailing,
    }) async {
      await tester.pumpWidget(_host(docked: true, trailing: trailing));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('selebar layar, menempel di dasar, tanpa AppCard', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await open(tester);
      final screen = tester.getRect(find.byType(MaterialApp));
      final sheet = tester.getRect(
        find.ancestor(
          of: find.text('body'),
          matching: find.byType(Container),
        ).first,
      );
      expect(sheet.left, screen.left);
      expect(sheet.right, screen.right);
      expect(sheet.bottom, screen.bottom);
      expect(find.byType(AppCard), findsNothing);
    });

    testWidgets('[x] menutup tanpa menyimpan', (tester) async {
      await open(tester);
      await tester.tap(find.byIcon(Pixel.close));
      await tester.pumpAndSettle();
      expect(find.text('body'), findsNothing);
    });

    testWidgets('trailing tampil bila diberikan, kosong bila tidak', (
      tester,
    ) async {
      await open(tester);
      expect(find.byIcon(Pixel.trash), findsNothing);
      await tester.tap(find.byIcon(Pixel.close));
      await tester.pumpAndSettle();

      var deletes = 0;
      await open(
        tester,
        trailing: AppSheetDeleteAction(onPressed: () => deletes++),
      );
      await tester.tap(find.byIcon(Pixel.trash));
      expect(deletes, 1);
    });
  });

  testWidgets('sheet non-docked tetap kartu melayang', (tester) async {
    await tester.pumpWidget(_host());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(AppCard), findsOneWidget);
    expect(find.byIcon(Pixel.trash), findsNothing);
  });
}
