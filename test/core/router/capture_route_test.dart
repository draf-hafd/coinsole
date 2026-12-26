import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/features/auth/presentation/controllers/auth_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/pin_controller.dart';
import 'package:coinsole/features/auth/presentation/states/auth_state.dart';
import 'package:coinsole/features/transactions/presentation/screens/capture_screen.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/transactions/payment_image_fakes.dart';

class _SignedIn extends AuthController {
  @override
  AuthState build() => const AuthSignedIn(null);
}

class _HasPin extends PinController {
  @override
  bool? build() => true;
}

void main() {
  final date = DateTime(2026, 12, 6);
  final cases = <String, (Object?, DateTime?, bool)>{
    'CaptureArgs': (CaptureArgs(startDate: date, startScan: true), date, true),
    'DateTime': (date, date, false),
    'null': (null, null, false),
  };
  cases.forEach((name, value) {
    final (extra, startDate, startScan) = value;
    testWidgets('/capture menerima $name', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final gallery = FakeGallery();
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          authControllerProvider.overrideWith(_SignedIn.new),
          pinControllerProvider.overrideWith(_HasPin.new),
          ...gallery.overrides(FakeRecognizer()),
        ],
      );
      addTearDown(container.dispose);
      final router = container.read(routerProvider);
      router.go(AppRoutes.capture, extra: extra);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      final screen = tester.widget<CaptureScreen>(find.byType(CaptureScreen));
      expect(
        screen.startDate,
        startDate ?? container.read(rangeFilterProvider).defaultEntryDate,
      );
      expect(screen.startScan, startScan);
      expect(gallery.opened, startScan ? 1 : 0);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  });
}
