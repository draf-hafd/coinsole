import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_dither_bar.dart';
import 'package:coinsole/features/budgets/domain/models/daily_allowance.dart';
import 'package:coinsole/features/budgets/presentation/screens/widgets/allowance_hero_card.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:skeletonizer/skeletonizer.dart';

const _current = DailyAllowance(
  mode: AllowanceMode.current,
  basis: 6000000,
  income: 6000000,
  spent: 4830000,
  remaining: 1170000,
  daysLeft: 9,
  totalDays: 30,
  dayIndex: 22,
  perDay: 130000,
);

Future<void> _pump(WidgetTester tester, DailyAllowance allowance) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) =>
            Scaffold(body: AllowanceHeroCard(allowance: allowance)),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, _) => const Scaffold(body: Text('SETTINGS PAGE')),
      ),
      GoRoute(
        path: '/settings/salary-periods',
        builder: (_, _) => const Scaffold(body: Text('PERIODS PAGE')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(child: MaterialApp.router(routerConfig: router)),
  );
  await tester.pump();
}

Future<void> _reveal(WidgetTester tester) async {
  await tester.tap(find.byIcon(Pixel.eyeclosed));
  await tester.pump();
}

Color? _colorOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

void main() {
  testWidgets('starts masked but always shows the per day figure', (
    tester,
  ) async {
    await _pump(tester, _current);

    expect(find.text('Rp 130.000 / day'), findsOneWidget);
    expect(find.text('9 days left · Rp ****** left'), findsOneWidget);
    expect(find.text("Today's allowance"), findsOneWidget);
    expect(find.text('Day 22 / 30'), findsOneWidget);
    expect(find.text('******'), findsNWidgets(2));
    expect(find.textContaining('1.170.000'), findsNothing);
    expect(find.textContaining('6.000.000'), findsNothing);
    expect(find.textContaining('4.830.000'), findsNothing);
  });

  testWidgets('the eye reveals the other amounts', (tester) async {
    await _pump(tester, _current);

    await _reveal(tester);

    expect(find.text('9 days left · Rp 1.170.000 left'), findsOneWidget);
    expect(find.text('+6jt'), findsOneWidget);
    expect(find.text('-4,83jt'), findsOneWidget);
    expect(find.text('Rp 130.000 / day'), findsOneWidget);
  });

  testWidgets('one day left is singular', (tester) async {
    await _pump(
      tester,
      const DailyAllowance(
        mode: AllowanceMode.current,
        basis: 6000000,
        remaining: 80000,
        daysLeft: 1,
        totalDays: 30,
        dayIndex: 30,
        perDay: 80000,
      ),
    );

    expect(find.text('Rp 80.000 / day'), findsOneWidget);
    expect(find.textContaining('1 day left'), findsOneWidget);
  });

  testWidgets('overspending warns instead of showing a negative per day', (
    tester,
  ) async {
    await _pump(
      tester,
      const DailyAllowance(
        mode: AllowanceMode.current,
        basis: 6000000,
        spent: 6250000,
        remaining: -250000,
        daysLeft: 9,
        totalDays: 30,
        dayIndex: 22,
      ),
    );

    expect(find.text('Over by Rp 250.000'), findsOneWidget);
    expect(_colorOf(tester, 'Over by Rp 250.000'), AppColors.expense);
    expect(find.textContaining('/ day'), findsNothing);
    expect(find.text('9 days left'), findsOneWidget);
  });

  testWidgets('a finished period shows the daily average', (tester) async {
    await _pump(
      tester,
      const DailyAllowance(
        mode: AllowanceMode.past,
        basis: 4000000,
        spent: 4500000,
        remaining: -500000,
        totalDays: 30,
        dayIndex: 30,
        perDay: 150000,
      ),
    );

    expect(find.text('Average spending'), findsOneWidget);
    expect(find.text('Rp 150.000 / day'), findsOneWidget);
    expect(find.text('30 days · Rp ****** left'), findsOneWidget);

    await _reveal(tester);

    const over = '30 days · over by Rp 500.000';
    expect(find.text(over), findsOneWidget);
    expect(_colorOf(tester, over), AppColors.expense);
  });

  testWidgets('an upcoming period shows the allowance over every day', (
    tester,
  ) async {
    await _pump(
      tester,
      const DailyAllowance(
        mode: AllowanceMode.upcoming,
        basis: 6000000,
        remaining: 6000000,
        daysLeft: 30,
        totalDays: 30,
        perDay: 200000,
      ),
    );

    expect(find.text('Daily allowance'), findsOneWidget);
    expect(find.text('Rp 200.000 / day'), findsOneWidget);
    expect(find.text('30 days · Rp ****** left'), findsOneWidget);
    expect(find.text('Day 0 / 30'), findsNothing);
  });

  testWidgets('without a period it invites to set one up in Settings', (
    tester,
  ) async {
    await _pump(
      tester,
      const DailyAllowance(mode: AllowanceMode.noPeriod, income: 100),
    );

    expect(find.textContaining('/ day'), findsNothing);
    expect(find.textContaining('No salary period'), findsOneWidget);

    await tester.tap(find.text('SET UP PERIOD'));
    await tester.pumpAndSettle();

    expect(find.text('SETTINGS PAGE'), findsOneWidget);
  });

  testWidgets('all periods shows a masked balance and no per day figure', (
    tester,
  ) async {
    await _pump(
      tester,
      const DailyAllowance(
        mode: AllowanceMode.allPeriods,
        income: 100000,
        spent: 140000,
        remaining: -40000,
      ),
    );

    expect(find.text('Balance · all periods'), findsOneWidget);
    expect(find.textContaining('/ day'), findsNothing);
    expect(find.text('Rp ******'), findsOneWidget);
    expect(find.text('******'), findsNWidgets(2));
    expect(find.text('Saved'), findsNothing);

    await _reveal(tester);

    expect(find.text('-Rp 40.000'), findsOneWidget);
    expect(find.text('+100k'), findsOneWidget);
    expect(find.text('-140k'), findsOneWidget);
  });

  group('a period without money', () {
    DailyAllowance noMoney(AllowanceMode mode) => DailyAllowance(
      mode: mode,
      spent: 18000,
      remaining: -18000,
      daysLeft: 9,
      totalDays: 30,
      dayIndex: mode == AllowanceMode.upcoming ? 0 : 22,
      perDay: mode == AllowanceMode.past ? 600 : null,
    );

    for (final mode in [
      AllowanceMode.current,
      AllowanceMode.past,
      AllowanceMode.upcoming,
    ]) {
      testWidgets('${mode.name}: shows the spending, not a warning', (
        tester,
      ) async {
        await _pump(tester, noMoney(mode));

        expect(find.text('Spending this period'), findsOneWidget);
        expect(find.text('Set salary ›'), findsOneWidget);
        expect(find.text('Rp ******'), findsOneWidget);
        expect(find.textContaining('18.000'), findsNothing);

        await _reveal(tester);

        expect(find.text('Rp 18.000'), findsOneWidget);
        expect(_colorOf(tester, 'Rp 18.000'), AppColors.textPrimary);
        expect(find.text('Over budget'), findsNothing);
        expect(find.textContaining('/ day'), findsNothing);
        expect(find.textContaining('left'), findsNothing);
        expect(find.textContaining('over by'), findsNothing);
      });
    }

    testWidgets('Set salary opens the salary periods', (tester) async {
      await _pump(tester, noMoney(AllowanceMode.current));

      await tester.tap(find.text('Set salary ›'));
      await tester.pumpAndSettle();

      expect(find.text('PERIODS PAGE'), findsOneWidget);
    });

    testWidgets('is not offered once there is money', (tester) async {
      await _pump(tester, _current);

      expect(find.text('Set salary ›'), findsNothing);
    });
  });

  testWidgets('the loading state renders a skeleton', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: AllowanceHeroSkeleton())),
      ),
    );

    final skeleton = tester.widget<Skeletonizer>(
      find.byWidgetPredicate((w) => w is Skeletonizer),
    );
    expect(skeleton.enabled, isTrue);
    expect(find.byType(AllowanceHeroCard), findsOneWidget);
  });

  group('savings row', () {
    DailyAllowance withSavings({double target = 0, double saved = 0}) =>
        DailyAllowance(
          mode: AllowanceMode.current,
          basis: 8500000,
          income: 8500000,
          spent: 3000000,
          remaining: 4500000,
          daysLeft: 20,
          totalDays: 30,
          dayIndex: 11,
          perDay: 225000,
          savingsTarget: target,
          savedNet: saved,
        );

    testWidgets('shows what is saved against the target', (tester) async {
      await _pump(tester, withSavings(target: 1000000, saved: 600000));
      await _reveal(tester);

      expect(find.text('Saved'), findsOneWidget);
      const text = '600k/1jt';
      expect(find.text(text), findsOneWidget);
      expect(_colorOf(tester, text), isNot(AppColors.income));
    });

    testWidgets('turns green once the target is reached', (tester) async {
      await _pump(tester, withSavings(target: 1000000, saved: 1000000));
      await _reveal(tester);

      expect(_colorOf(tester, '1jt/1jt'), AppColors.income);
    });

    testWidgets('is hidden without a target or a transfer', (tester) async {
      await _pump(tester, withSavings());

      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('shows the transfer alone when there is no target', (
      tester,
    ) async {
      await _pump(tester, withSavings(saved: 400000));
      await _reveal(tester);

      expect(find.text('400k'), findsOneWidget);
      expect(find.textContaining('400k/'), findsNothing);
    });

    testWidgets('is masked with the balance but per day stays', (tester) async {
      await _pump(tester, withSavings(target: 1000000, saved: 600000));

      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('******'), findsNWidgets(3));
      expect(find.text('Rp 225.000 / day'), findsOneWidget);
      expect(find.textContaining('600k'), findsNothing);
    });

    testWidgets('is not shown for all periods', (tester) async {
      await _pump(
        tester,
        const DailyAllowance(
          mode: AllowanceMode.allPeriods,
          remaining: 5000000,
          savingsTarget: 1000000,
          savedNet: 400000,
        ),
      );

      expect(find.text('Saved'), findsNothing);
    });
  });

  group('open layout', () {
    testWidgets('has no card surface and shows the dither day bar', (
      tester,
    ) async {
      await _pump(tester, _current);

      expect(find.byType(AppCard), findsNothing);
      expect(find.byType(AppDitherBar), findsOneWidget);
      expect(tester.getSize(find.byType(AppDitherBar)).height, 8);
    });

    testWidgets('the day bar is only for the running period', (tester) async {
      await _pump(
        tester,
        const DailyAllowance(
          mode: AllowanceMode.past,
          basis: 4000000,
          spent: 4500000,
          remaining: -500000,
          totalDays: 30,
          dayIndex: 30,
          perDay: 150000,
        ),
      );

      expect(find.byType(AppDitherBar), findsNothing);
      expect(find.textContaining('Day '), findsNothing);
    });

    testWidgets('over budget uses a sentence-case title', (tester) async {
      await _pump(
        tester,
        const DailyAllowance(
          mode: AllowanceMode.current,
          basis: 1000000,
          remaining: -250000,
          daysLeft: 9,
          totalDays: 30,
          dayIndex: 22,
        ),
      );

      expect(find.text('Over budget'), findsOneWidget);
    });

    testWidgets('the eye sits to the right of the amount', (tester) async {
      await _pump(tester, _current);

      final amount = tester.getRect(find.text('Rp 130.000 / day'));
      final eye = tester.getRect(find.byIcon(Pixel.eyeclosed));
      expect(eye.left, greaterThan(amount.right));
      expect((eye.center.dy - amount.center.dy).abs(), lessThan(8));
      expect(
        tester
            .getSize(
              find
                  .ancestor(
                    of: find.byIcon(Pixel.eyeclosed),
                    matching: find.byType(SizedBox),
                  )
                  .first,
            )
            .shortestSide,
        greaterThanOrEqualTo(44),
      );
    });
  });

  group('summary row', () {
    const sample = DailyAllowance(
      mode: AllowanceMode.current,
      basis: 12500000,
      income: 12500000,
      spent: 4980000,
      remaining: 7520000,
      daysLeft: 18,
      totalDays: 30,
      dayIndex: 13,
      perDay: 362111,
      savingsTarget: 1000000,
      savedNet: 600000,
    );

    testWidgets('shows In, Out and Saved with compact amounts', (tester) async {
      await _pump(tester, sample);
      await _reveal(tester);

      expect(find.text('In'), findsOneWidget);
      expect(find.text('+12,5jt'), findsOneWidget);
      expect(find.text('Out'), findsOneWidget);
      expect(find.text('-4,98jt'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('600k/1jt'), findsOneWidget);
    });

    testWidgets('In and Out are left, Saved is right, on one row', (
      tester,
    ) async {
      await _pump(tester, sample);
      await _reveal(tester);

      final inRect = tester.getRect(find.text('In'));
      final outRect = tester.getRect(find.text('Out'));
      final savedRect = tester.getRect(find.text('Saved'));
      expect(inRect.left, lessThan(outRect.left));
      expect(outRect.right, lessThan(savedRect.left));
      expect(outRect.center.dy, closeTo(savedRect.center.dy, 1));
      expect(inRect.center.dy, closeTo(savedRect.center.dy, 1));
    });

    testWidgets('masked amounts keep the labels', (tester) async {
      await _pump(tester, sample);

      expect(find.text('In'), findsOneWidget);
      expect(find.text('Out'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('******'), findsNWidgets(3));
      expect(find.textContaining('jt'), findsNothing);
    });

    testWidgets('stays on one row at 320 points without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _pump(tester, sample);
      await _reveal(tester);

      expect(tester.takeException(), isNull);
      final inRect = tester.getRect(find.text('In'));
      final savedRect = tester.getRect(find.text('600k/1jt'));
      expect(inRect.center.dy, closeTo(savedRect.center.dy, 1));
      expect(savedRect.right, lessThanOrEqualTo(320));
    });
  });
}
