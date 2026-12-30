import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:coinsole/core/theme/app_theme.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/features/auth/presentation/controllers/pin_controller.dart';
import 'package:coinsole/features/auth/presentation/screens/forgot_pin_screen.dart';
import 'package:pixelarticons/pixel.dart';

class _FakePinController extends PinController {
  _FakePinController({this.fail = false, this.gate});

  final bool fail;
  final Completer<void>? gate;
  int resets = 0;

  @override
  bool? build() => true;

  @override
  Future<void> resetForgottenPin() async {
    resets++;
    await gate?.future;
    if (fail) throw Exception('boom');
  }
}

Widget _host(
  _FakePinController pins, {
  VoidCallback? onSuccess,
  ThemeData? theme,
}) =>
    ProviderScope(
      key: UniqueKey(),
      overrides: [pinControllerProvider.overrideWith(() => pins)],
      child: MaterialApp.router(
        theme: theme,
        routerConfig: GoRouter(
          initialLocation: '/home',
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => Scaffold(
                body: TextButton(
                  onPressed: () => context.push('/reset'),
                  child: const Text('open'),
                ),
              ),
            ),
            GoRoute(
              path: '/reset',
              builder: (context, state) => ForgotPinScreen(onSuccess: onSuccess),
            ),
          ],
        ),
      ),
    );

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

AppButton _button(WidgetTester tester, String label) => tester.widget<AppButton>(
  find.widgetWithText(AppButton, label.toUpperCase()),
);

void main() {
  testWidgets('the back arrow dims without a highlight, other states keep '
      'their colour', (tester) async {
    final arrow = find.byIcon(Pixel.arrowleft);
    Color color() => IconTheme.of(tester.element(arrow)).color!;

    Future<(Color, Color)> restAndDisabled(
      ThemeData theme, {
      Future<void> Function()? whileResting,
    }) async {
      final gate = Completer<void>();
      await tester.pumpWidget(
        _host(_FakePinController(gate: gate), theme: theme),
      );
      await _open(tester);
      final rest = color();
      await whileResting?.call();
      await tester.enterText(find.byType(TextField), 'DELETE');
      await tester.pump();
      await tester.ensureVisible(find.text('ERASE & RESET PIN'));
      await tester.tap(find.text('ERASE & RESET PIN'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        tester
            .widget<IconButton>(
              find.ancestor(of: arrow, matching: find.byType(IconButton)),
            )
            .onPressed,
        isNull,
      );
      final disabled = color();
      gate.complete();
      return (rest, disabled);
    }

    final plain = await restAndDisabled(
      AppTheme.dark.copyWith(iconButtonTheme: const IconButtonThemeData()),
    );
    final themed = await restAndDisabled(
      AppTheme.dark,
      whileResting: () async {
        final rest = color();
        final gesture = await tester.startGesture(tester.getCenter(arrow));
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pump(const Duration(milliseconds: 300));
        expect(color(), rest.withValues(alpha: 0.6));
        final ink = Material.of(tester.element(arrow)) as dynamic;
        for (final feature
            in (ink.debugInkFeatures as List<InkFeature>?) ??
                const <InkFeature>[]) {
          if (feature is InkHighlight) expect(feature.color.a, 0);
        }
        await gesture.cancel();
        await tester.pumpAndSettle();
      },
    );
    expect(themed, plain);
  });

  testWidgets('shows the warning layout with three erased points', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_FakePinController()));
    await _open(tester);

    expect(find.text('Erase data & reset PIN?'), findsOneWidget);
    expect(find.text('Permanent action · Cannot be undone'), findsOneWidget);
    expect(find.text('WHAT WILL BE ERASED'), findsOneWidget);
    expect(find.textContaining('transactions'), findsOneWidget);
    expect(find.textContaining('PIN, so'), findsOneWidget);
    expect(find.textContaining('Google Sheets'), findsOneWidget);
    expect(find.text('CANCEL · KEEP MY DATA'), findsOneWidget);
  });

  testWidgets('erase stays disabled until DELETE is typed exactly', (
    tester,
  ) async {
    final pins = _FakePinController();
    await tester.pumpWidget(_host(pins));
    await _open(tester);

    expect(_button(tester, 'Erase & Reset PIN').onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'delete');
    await tester.pump();
    expect(_button(tester, 'Erase & Reset PIN').onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'DELET');
    await tester.pump();
    expect(_button(tester, 'Erase & Reset PIN').onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    expect(_button(tester, 'Erase & Reset PIN').onPressed, isNotNull);
    expect(pins.resets, 0);
  });

  testWidgets('erase runs resetForgottenPin and calls onSuccess', (
    tester,
  ) async {
    final pins = _FakePinController();
    var done = false;
    await tester.pumpWidget(_host(pins, onSuccess: () => done = true));
    await _open(tester);

    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    await tester.tap(find.text('ERASE & RESET PIN'));
    await tester.pumpAndSettle();

    expect(pins.resets, 1);
    expect(done, isTrue);
  });

  testWidgets('cancel goes back without resetting', (tester) async {
    final pins = _FakePinController();
    await tester.pumpWidget(_host(pins));
    await _open(tester);

    await tester.tap(find.text('CANCEL · KEEP MY DATA'));
    await tester.pumpAndSettle();

    expect(pins.resets, 0);
    expect(find.text('open'), findsOneWidget);
    expect(find.text('Erase data & reset PIN?'), findsNothing);
  });

  testWidgets('a failed reset shows an error and allows retry', (tester) async {
    final pins = _FakePinController(fail: true);
    await tester.pumpWidget(_host(pins));
    await _open(tester);

    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    await tester.tap(find.text('ERASE & RESET PIN'));
    await tester.pumpAndSettle();

    expect(
      find.text("Couldn't erase your data. Please try again."),
      findsOneWidget,
    );
    expect(_button(tester, 'Erase & Reset PIN').onPressed, isNotNull);
  });
}
