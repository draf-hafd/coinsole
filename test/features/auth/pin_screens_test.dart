import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_dither_bar.dart';
import 'package:coinsole/features/auth/presentation/controllers/pin_controller.dart';
import 'package:coinsole/features/auth/presentation/screens/set_pin_screen.dart';
import 'package:coinsole/features/auth/presentation/screens/unlock_pin_screen.dart';
import 'package:coinsole/features/auth/presentation/widgets/pin_prompt.dart';
import 'package:pixelarticons/pixel.dart';

class _FakePinController extends PinController {
  _FakePinController({this.correctPin = '0000'});

  final String correctPin;
  final verified = <String>[];
  final saved = <String>[];

  @override
  bool? build() => true;

  @override
  Future<bool> verifyPin(String pin) async {
    verified.add(pin);
    return pin == correctPin;
  }

  @override
  Future<void> setPin(String pin) async {
    saved.add(pin);
  }
}

Widget _host(Widget screen, PinController controller) => ProviderScope(
  overrides: [pinControllerProvider.overrideWith(() => controller)],
  child: MaterialApp.router(
    routerConfig: GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => screen),
        GoRoute(
          path: AppRoutes.resetPin,
          builder: (context, state) => const Text('reset-pin route'),
        ),
      ],
    ),
  ),
);

Future<void> _enter(WidgetTester tester, String digits) async {
  for (final digit in digits.split('')) {
    await tester.tap(find.text(digit));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

Future<void> _failAttempts(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    await _enter(tester, '1111');
  }
}

final _filledSlot = find.byWidgetPredicate(
  (w) =>
      w is Container &&
      w.color == AppColors.textPrimary &&
      w.constraints?.maxWidth == 12 &&
      w.constraints?.maxHeight == 12,
);
final _forgotPin = find.text('Forgot PIN?');
final _resetPin = find.text('Reset PIN');
final _ditherBar = find.byType(AppDitherBar);

double _barFraction(WidgetTester tester) =>
    tester.widget<AppDitherBar>(_ditherBar).fraction;

void main() {
  group('UnlockPinScreen', () {
    testWidgets('keypad digits are verified in order and unlock on a match', (
      tester,
    ) async {
      final pins = _FakePinController(correctPin: '1290');
      var unlocked = false;
      await tester.pumpWidget(
        _host(UnlockPinScreen(onSuccess: () => unlocked = true), pins),
      );

      await _enter(tester, '1290');

      expect(pins.verified, ['1290']);
      expect(unlocked, isTrue);
    });

    testWidgets('delete removes the last digit before verification', (
      tester,
    ) async {
      final pins = _FakePinController();
      await tester.pumpWidget(_host(const UnlockPinScreen(), pins));

      await _enter(tester, '12');
      await tester.tap(find.byIcon(Pixel.delete));
      await tester.pump();
      await _enter(tester, '345');

      expect(pins.verified, ['1345']);
    });

    testWidgets('each typed digit fills one slot', (tester) async {
      await tester.pumpWidget(
        _host(const UnlockPinScreen(), _FakePinController()),
      );

      await _enter(tester, '12');

      expect(_filledSlot, findsNWidgets(2));
    });

    testWidgets('a wrong PIN reports the attempts left', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const UnlockPinScreen(), _FakePinController()),
      );

      await _failAttempts(tester, 1);

      expect(find.text('Wrong PIN · 5 attempts left'), findsOneWidget);
      expect(_filledSlot, findsNothing);
    });

    testWidgets('the last attempt is announced in singular', (tester) async {
      await tester.pumpWidget(
        _host(const UnlockPinScreen(), _FakePinController()),
      );

      await _failAttempts(tester, 5);

      expect(find.text('Wrong PIN · 1 attempt left'), findsOneWidget);
    });

    testWidgets('six wrong PINs lock the keypad behind a countdown', (
      tester,
    ) async {
      final pins = _FakePinController();
      await tester.pumpWidget(_host(const UnlockPinScreen(), pins));

      await _failAttempts(tester, 6);
      expect(find.text('Too many attempts · Wait 30s'), findsOneWidget);

      await tester.tap(find.text('1'), warnIfMissed: false);
      await tester.pump();
      expect(_filledSlot, findsNothing);

      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Too many attempts · Wait 29s'), findsOneWidget);
    });

    testWidgets('the lock lifts after 30 seconds', (tester) async {
      await tester.pumpWidget(
        _host(const UnlockPinScreen(), _FakePinController()),
      );

      await _failAttempts(tester, 6);
      await tester.pump(const Duration(seconds: 30));

      expect(find.text('Enter 4-digit PIN'), findsOneWidget);
      expect(find.textContaining('Wrong PIN'), findsNothing);
      await _enter(tester, '1');
      expect(_filledSlot, findsOneWidget);
    });

    testWidgets('no help link before the first wrong PIN', (tester) async {
      await tester.pumpWidget(
        _host(const UnlockPinScreen(), _FakePinController()),
      );

      expect(find.text('Enter 4-digit PIN'), findsOneWidget);
      expect(_forgotPin, findsNothing);
      expect(_resetPin, findsNothing);
    });

    testWidgets('Forgot PIN appears after one wrong PIN and opens reset', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const UnlockPinScreen(), _FakePinController()),
      );

      await _failAttempts(tester, 1);
      expect(_forgotPin, findsOneWidget);
      await tester.tap(_forgotPin);
      await tester.pumpAndSettle();

      expect(find.text('reset-pin route'), findsOneWidget);
    });

    testWidgets('Forgot PIN stays after the lockout ends', (tester) async {
      await tester.pumpWidget(
        _host(const UnlockPinScreen(), _FakePinController()),
      );

      await _failAttempts(tester, 6);
      await tester.pump(const Duration(seconds: 30));

      expect(find.text('Enter 4-digit PIN'), findsOneWidget);
      expect(_forgotPin, findsOneWidget);
      expect(_resetPin, findsNothing);
    });

    testWidgets('Reset PIN is offered while locked and opens reset', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const UnlockPinScreen(), _FakePinController()),
      );

      await _failAttempts(tester, 6);
      expect(_resetPin, findsOneWidget);
      expect(_forgotPin, findsNothing);
      await tester.tap(_resetPin);
      await tester.pumpAndSettle();

      expect(find.text('reset-pin route'), findsOneWidget);
    });

    testWidgets('the lockout bar replaces the slots and shrinks each second', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const UnlockPinScreen(), _FakePinController()),
      );
      expect(_ditherBar, findsNothing);

      await _failAttempts(tester, 6);
      expect(find.byType(PinPrompt), findsNothing);
      expect(_barFraction(tester), 1);
      expect(tester.widget<AppDitherBar>(_ditherBar).color, AppColors.expense);

      await tester.pump(const Duration(seconds: 1));
      expect(_barFraction(tester), closeTo(29 / 30, 1e-9));
      await tester.pump(const Duration(seconds: 1));
      expect(_barFraction(tester), closeTo(28 / 30, 1e-9));
    });
  });

  group('SetPinScreen', () {
    testWidgets('the first four digits move on to the confirm step', (
      tester,
    ) async {
      final pins = _FakePinController();
      await tester.pumpWidget(_host(const SetPinScreen(), pins));
      expect(find.text('Create 4-digit PIN'), findsOneWidget);

      await _enter(tester, '1234');

      expect(find.text('Re-enter PIN to confirm'), findsOneWidget);
      expect(pins.saved, isEmpty);
    });

    testWidgets('a mismatched confirmation starts over', (tester) async {
      final pins = _FakePinController();
      await tester.pumpWidget(_host(const SetPinScreen(), pins));

      await _enter(tester, '1234');
      await _enter(tester, '5678');

      expect(find.text("PINs don't match · Start over"), findsOneWidget);
      expect(find.text('Re-enter PIN to confirm'), findsNothing);
      expect(pins.saved, isEmpty);

      await _enter(tester, '1');
      expect(find.text("PINs don't match · Start over"), findsNothing);
      expect(find.text('Create 4-digit PIN'), findsOneWidget);
    });

    testWidgets('a matching confirmation saves the PIN and completes', (
      tester,
    ) async {
      final pins = _FakePinController();
      var completed = false;
      await tester.pumpWidget(
        _host(SetPinScreen(onComplete: () => completed = true), pins),
      );

      await _enter(tester, '1234');
      await _enter(tester, '1234');

      expect(pins.saved, ['1234']);
      expect(completed, isTrue);
    });
  });
}
