import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/features/auth/presentation/controllers/pin_controller.dart';
import 'package:coinsole/features/auth/presentation/screens/forgot_pin_screen.dart';

class _FakePinController extends PinController {
  _FakePinController({this.fail = false});

  final bool fail;
  int resets = 0;

  @override
  bool? build() => true;

  @override
  Future<void> resetForgottenPin() async {
    resets++;
    if (fail) throw Exception('boom');
  }
}

Widget _host(_FakePinController pins, {VoidCallback? onSuccess}) =>
    ProviderScope(
      overrides: [pinControllerProvider.overrideWith(() => pins)],
      child: MaterialApp.router(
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
