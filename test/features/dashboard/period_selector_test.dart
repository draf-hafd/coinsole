import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_theme.dart';
import 'package:coinsole/core/utils/today_provider.dart';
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
  salaryAmount: 12500000,
);

const _oct = SalaryPeriodModel(
  id: 2,
  name: 'October 2026',
  startDate: '2026-09-25',
  endDate: '2026-10-24',
  salaryAmount: 12000000,
);

const _y25 = SalaryPeriodModel(
  id: 3,
  name: 'March 2025',
  startDate: '2025-02-25',
  endDate: '2025-03-24',
);

const _y24 = SalaryPeriodModel(
  id: 4,
  name: 'May 2024',
  startDate: '2024-04-25',
  endDate: '2024-05-24',
  salaryAmount: 9000000,
);

bool _fail = false;
bool _empty = false;

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  PeriodSelection selection = const SpecificPeriod(_period),
  Size size = const Size(390, 800),
  bool fail = false,
  bool empty = false,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _fail = fail;
  _empty = empty;
  final container = ProviderContainer(
    overrides: [
      todayProvider.overrideWithValue(DateTime(2026, 12, 18)),
      salaryPeriodProvider.overrideWith((ref) async {
        if (_fail) throw Exception('boom');
        return _empty ? [] : [_y24, _oct, _period, _y25];
      }),
    ],
  );
  addTearDown(container.dispose);
  container.read(selectedPeriodProvider.notifier).state = selection;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: theme,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) =>
                  const Scaffold(body: Align(child: PeriodSelector())),
            ),
            GoRoute(
              path: AppRoutes.salaryPeriods,
              builder: (_, _) => const Scaffold(body: Text('salary periods')),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.byType(PeriodSelector));
  await tester.pumpAndSettle();
}

Color _fillOf(WidgetTester tester, String text) {
  final c = tester
      .widgetList<Container>(
        find.ancestor(of: find.text(text), matching: find.byType(Container)),
      )
      .firstWhere((c) => c.color != null, orElse: () => Container());
  return c.color ?? Colors.transparent;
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

    await _openSheet(tester);

    expect(find.text('Select period'), findsOneWidget);
    expect(find.text('Current Period'), findsOneWidget);
    expect(turns(), 0.5);

    await tester.tap(find.text('All Periods').last);
    await tester.pumpAndSettle();

    expect(find.text('Select period'), findsNothing);
    expect(turns(), 0);
  });

  group('sheet', () {
    testWidgets('default content: quick rows, years desc, newest first', (
      tester,
    ) async {
      await _pump(tester, selection: const AutoPeriod());
      await _openSheet(tester);

      expect(find.text("Auto · matches today's date"), findsOneWidget);
      expect(find.text('Combined across all periods'), findsOneWidget);
      expect(_fillOf(tester, 'Current Period'), const Color(0xFF1D1A12));
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text('Current Period'),
            matching: find.byType(InkWell),
          ),
          matching: find.byIcon(Pixel.check),
        ),
        findsOneWidget,
      );
      final x = [
        for (final y in ['2026', '2025', '2024'])
          tester.getTopLeft(find.text(y)).dx,
      ];
      expect(x, [...x]..sort());
      expect(find.text('December 2026'), findsNWidgets(2)); // header + row
      expect(
        tester.getTopLeft(find.text('December 2026').last).dy,
        lessThan(tester.getTopLeft(find.text('October 2026')).dy),
      );
      expect(find.text('March 2025'), findsNothing);
    });

    testWidgets('sheet is docked, full width, scrim 68%, max 80% high', (
      tester,
    ) async {
      await _pump(tester, selection: const AutoPeriod());
      await _openSheet(tester);
      final panel = tester.getRect(
        find
            .ancestor(
              of: find.text('Select period'),
              matching: find.byType(Container),
            )
            .last,
      );
      expect(panel.width, 390);
      expect(panel.bottom, 800);
      expect(panel.height, lessThanOrEqualTo(800 * 0.8 + 0.5));
      final route =
          ModalRoute.of(tester.element(find.text('Select period')))!
              as ModalBottomSheetRoute<void>;
      expect(route.barrierColor.a, closeTo(0.68, 0.01));
      expect(
        tester.getCenter(find.text('Select period')).dx,
        closeTo(195, 0.5),
      );
    });

    testWidgets('period row: name, CURRENT badge, range, salary', (
      tester,
    ) async {
      await _pump(tester, selection: const AutoPeriod());
      await _openSheet(tester);

      expect(find.text('CURRENT'), findsOneWidget);
      expect(find.text('25 Nov – 24 Dec'), findsOneWidget);
      expect(find.text('Rp 12,5jt'), findsOneWidget);
      expect(find.text('Rp 12jt'), findsOneWidget);
      // salary text hugs the right edge of the card (390 - 16 padding - 16)
      expect(
        tester.getRect(find.text('Rp 12,5jt')).right,
        closeTo(390 - 16 - 16, 0.5),
      );
      // range sits under the name, left aligned with it
      expect(
        tester.getTopLeft(find.text('25 Nov – 24 Dec')).dx,
        tester.getTopLeft(find.text('December 2026').last).dx,
      );
    });

    testWidgets('missing salary shows a dash', (tester) async {
      await _pump(tester, selection: const SpecificPeriod(_y25));
      await _openSheet(tester);
      expect(find.text('—'), findsOneWidget);
    });

    testWidgets('switching year lists that year newest first', (tester) async {
      await _pump(tester, selection: const AutoPeriod());
      await _openSheet(tester);

      await tester.tap(find.text('2025'));
      await tester.pumpAndSettle();
      expect(find.text('March 2025'), findsOneWidget);
      expect(find.text('October 2026'), findsNothing);
      final chip = tester
          .widgetList<Container>(
            find.ancestor(
              of: find.text('2025'),
              matching: find.byType(Container),
            ),
          )
          .first;
      expect((chip.decoration! as BoxDecoration).color, AppColors.goldBadge);
    });

    testWidgets('starting year follows the selected period', (tester) async {
      await _pump(tester, selection: const SpecificPeriod(_y25));
      await _openSheet(tester);
      expect(find.text('March 2025'), findsNWidgets(2)); // header + row
      expect(find.text('October 2026'), findsNothing);
      expect(_fillOf(tester, 'March 2025'), const Color(0xFF1D1A12));
    });

    testWidgets('All Periods starts on the newest year', (tester) async {
      await _pump(tester, selection: const AllPeriods());
      await _openSheet(tester);
      expect(find.text('December 2026'), findsOneWidget);
      expect(_fillOf(tester, 'All Periods'), const Color(0xFF1D1A12));
    });

    testWidgets('picking a specific period applies and closes', (tester) async {
      final c = await _pump(tester, selection: const AutoPeriod());
      await _openSheet(tester);
      await tester.tap(find.text('October 2026'));
      await tester.pumpAndSettle();
      expect(find.text('Select period'), findsNothing);
      expect((c.read(selectedPeriodProvider) as SpecificPeriod).period.id, 2);
      await _openSheet(tester);
      expect(_fillOf(tester, 'October 2026'), const Color(0xFF1D1A12));
    });

    testWidgets('Manage closes the sheet and opens salary periods', (
      tester,
    ) async {
      await _pump(tester, selection: const AutoPeriod());
      await _openSheet(tester);
      final manage = tester.getRect(find.text('Manage'));
      expect(manage.right, closeTo(390 - 16, 0.5));
      await tester.tap(find.text('Manage'));
      await tester.pumpAndSettle();
      expect(find.text('Select period'), findsNothing);
      expect(find.text('salary periods'), findsOneWidget);
    });

    testWidgets('a year without periods shows a message', (tester) async {
      await _pump(tester, selection: const AutoPeriod(), empty: true);
      await _openSheet(tester);
      expect(find.text('No periods for 2026'), findsOneWidget);
      expect(find.text('Combined across all periods'), findsOneWidget);
    });

    testWidgets('failure shows Try Again that reloads', (tester) async {
      await _pump(tester, selection: const AutoPeriod(), fail: true);
      await _openSheet(tester);
      expect(find.text('Failed to load periods'), findsOneWidget);
      _fail = false;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();
      expect(find.text('Failed to load periods'), findsNothing);
      expect(find.text('Current Period'), findsOneWidget);
    });

    testWidgets('Try Again is gold and dims while pressed', (tester) async {
      await _pump(
        tester,
        selection: const AutoPeriod(),
        fail: true,
        theme: AppTheme.dark,
      );
      await _openSheet(tester);
      expect(_colorOf(tester, 'Try Again'), AppColors.primary);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Try Again')),
      );
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        _colorOf(tester, 'Try Again'),
        AppColors.primary.withValues(alpha: 0.6),
      );
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(_colorOf(tester, 'Try Again'), AppColors.primary);
    });

    testWidgets('fits at 320 points without overflow', (tester) async {
      await _pump(
        tester,
        selection: const AutoPeriod(),
        size: const Size(320, 640),
      );
      await _openSheet(tester);
      expect(tester.takeException(), isNull);
    });
  });
}
