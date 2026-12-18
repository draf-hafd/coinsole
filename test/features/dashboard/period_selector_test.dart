import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/features/dashboard/presentation/screens/widgets/period_selector.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:pixelarticons/pixelarticons.dart';

const _period = SalaryPeriodModel(
  id: 1,
  name: 'December 2026',
  startDate: '2026-11-25',
  endDate: '2026-12-24',
);

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  PeriodSelection selection = const SpecificPeriod(_period),
}) async {
  tester.view.physicalSize = const Size(390, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      salaryPeriodProvider.overrideWith((ref) async => [_period]),
    ],
  );
  addTearDown(container.dispose);
  container.read(selectedPeriodProvider.notifier).state = selection;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        home: Scaffold(body: Align(child: PeriodSelector())),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Color? _colorOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

void main() {
  testWidgets('shows the gold name above the muted range, right aligned', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('25 Nov - 24 Dec'), findsOneWidget);
    expect(_colorOf(tester, 'December 2026'), AppColors.primary);
    expect(_colorOf(tester, '25 Nov - 24 Dec'), AppColors.textMuted);
    expect(
      tester.getTopLeft(find.text('December 2026')).dy,
      lessThan(tester.getTopLeft(find.text('25 Nov - 24 Dec')).dy),
    );
    expect(
      tester.getTopRight(find.text('December 2026')).dx,
      closeTo(tester.getTopRight(find.text('25 Nov - 24 Dec')).dx, 1),
    );
    expect(tester.widget<Text>(find.text('December 2026')).style?.fontSize, 12);
    expect(
      tester.widget<Text>(find.text('25 Nov - 24 Dec')).style?.fontSize,
      10,
    );
  });

  testWidgets('has no PERIOD label, box or border', (tester) async {
    await _pump(tester);

    expect(find.text('PERIOD'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(PeriodSelector),
        matching: find.byType(DecoratedBox),
      ),
      findsNothing,
    );
  });

  testWidgets('All Periods shows no date range', (tester) async {
    await _pump(tester, selection: const AllPeriods());

    expect(find.text('All Periods'), findsOneWidget);
    expect(find.textContaining(' - '), findsNothing);
  });

  testWidgets('tap target is at least 44 points tall', (tester) async {
    await _pump(tester);

    expect(
      tester.getSize(find.byType(PeriodSelector)).height,
      greaterThanOrEqualTo(44),
    );
  });

  testWidgets('opens the picker sheet and flips the chevron while open', (
    tester,
  ) async {
    await _pump(tester);
    double turns() =>
        tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns;
    expect(turns(), 0);
    expect(find.byIcon(Pixel.chevrondown), findsOneWidget);

    await tester.tap(find.byType(PeriodSelector));
    await tester.pumpAndSettle();

    expect(find.text('SELECT PERIOD'), findsOneWidget);
    expect(find.text('Current Period'), findsOneWidget);
    expect(turns(), 0.5);

    await tester.tap(find.text('All Periods').last);
    await tester.pumpAndSettle();

    expect(find.text('SELECT PERIOD'), findsNothing);
    expect(turns(), 0);
  });
}
