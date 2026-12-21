import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_theme.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_error_view.dart';
import 'package:coinsole/features/chart/domain/models/chart_data.dart';
import 'package:coinsole/features/chart/presentation/screens/chart_screen.dart';
import 'package:coinsole/features/chart/presentation/screens/widgets/chart_breakdown_card.dart';
import 'package:coinsole/features/chart/presentation/screens/widgets/chart_card.dart';
import 'package:coinsole/features/chart/presentation/screens/widgets/chart_hero.dart';
import 'package:coinsole/features/chart/presentation/screens/widgets/chart_plot.dart';
import 'package:coinsole/features/chart/presentation/states/chart_state.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';

String _fmt(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

ChartData _weekly(int count, {double max = 27000000}) {
  final start = DateTime(2026, 12, 1);
  final ranges = [
    for (var i = 0; i < count; i++)
      (
        start: DateTime(start.year, start.month, start.day + i * 7),
        end: DateTime(start.year, start.month, start.day + i * 7 + 6),
      ),
  ];
  return ChartData(
    labels: [for (var i = 0; i < count; i++) 'W${i + 1}'],
    captions: [for (var i = 0; i < count; i++) '${1 + i * 7}-${7 + i * 7} Dec'],
    ranges: ranges,
    income: [for (var i = 0; i < count; i++) max * (i + 1) / count],
    expense: [for (var i = 0; i < count; i++) max * (count - i) / count / 2],
  );
}

ChartData _monthly() {
  final months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return ChartData(
    labels: months,
    captions: [for (final m in months) '$m 2026'],
    ranges: [
      for (var m = 1; m <= 12; m++)
        (start: DateTime(2026, m), end: DateTime(2026, m + 1, 0)),
    ],
    income: [for (var i = 0; i < 12; i++) 1000000.0 * (i + 1)],
    expense: [for (var i = 0; i < 12; i++) 500000.0 * (i + 1)],
  );
}

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final periodStart = today.subtract(const Duration(days: 20));
  final periodEnd = today.add(const Duration(days: 10));

  setUpAll(() async {
    final loader = FontLoader('IBMPlexMono');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(rootBundle.load('assets/fonts/IBMPlexMono-$weight.ttf'));
    }
    await loader.load();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<void> addPeriod(int id, DateTime start, DateTime end) => db
      .into(db.salaryPeriods)
      .insert(
        SalaryPeriodsCompanion.insert(
          id: Value(id),
          name: 'P$id',
          startDate: _fmt(start),
          endDate: _fmt(end),
        ),
      );

  Future<void> addTx(
    DateTime date,
    String type,
    double amount, {
    int? categoryId,
    int? accountId,
  }) => db
      .into(db.transactions)
      .insert(
        TransactionsCompanion.insert(
          transactionDate: _fmt(date),
          transactionType: type,
          amount: amount,
          categoryId: Value(categoryId),
          accountId: Value(accountId),
        ),
      );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<void> openScreen(
    WidgetTester tester, {
    double width = 390,
    List<Override> overrides = const [],
  }) async {
    final prefs = await SharedPreferences.getInstance();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 844);
    addTearDown(tester.view.reset);
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        ...overrides,
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.dark, home: const ChartScreen()),
      ),
    );
    await settle(tester);
  }

  Future<ProviderContainer> openCard(
    WidgetTester tester,
    ChartData data, {
    double width = 390,
    DateTime? on,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 844);
    addTearDown(tester.view.reset);
    final c = ProviderContainer(
      overrides: [
        todayProvider.overrideWithValue(on ?? DateTime(2026, 12, 18)),
      ],
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: ChartCard(data: data),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return c;
  }

  String stripTitle(WidgetTester tester) => tester
      .widget<Text>(find.byKey(const ValueKey('chart-inspect-title')))
      .data!;

  Future<void> tapBucket(WidgetTester tester, int index, int count) async {
    final rect = tester.getRect(find.byKey(const ValueKey('chart-plot')));
    final slot = rect.width / count;
    await tester.tapAt(
      Offset(rect.left + slot * (index + 0.5), rect.center.dy),
    );
    await tester.pump();
  }

  group('hero', () {
    for (final width in [390.0, 320.0]) {
      testWidgets('real width ${width.toInt()}: period hero fits', (
        tester,
      ) async {
        await addPeriod(1, periodStart, periodEnd);
        await addTx(periodStart, 'income', 12500000);
        await addTx(periodStart, 'expense', 4982000);
        await openScreen(tester, width: width);
        expect(tester.takeException(), isNull);

        final fmt = DateFormat('d MMM', 'en_US');
        expect(
          tester
              .widget<Text>(find.byKey(const ValueKey('chart-hero-range')))
              .data,
          '${fmt.format(periodStart)} - ${fmt.format(periodEnd)}'.toUpperCase(),
        );
        expect(
          tester
              .widget<Text>(find.byKey(const ValueKey('chart-hero-net')))
              .data,
          '+Rp 7.518.000',
        );
        expect(
          tester
              .widget<Text>(find.byKey(const ValueKey('chart-ledger-income')))
              .data,
          '+Rp 12.500.000',
        );
        expect(
          tester
              .widget<Text>(find.byKey(const ValueKey('chart-ledger-expense')))
              .data,
          '-Rp 4.982.000',
        );
        final save = tester.widget<Text>(
          find.byKey(const ValueKey('chart-save-label')),
        );
        expect(save.data, '60% saved');
        expect(save.style!.color, AppColors.income);
        expect(find.byKey(const ValueKey('receipt-dash')), findsOneWidget);
        final labelRight = tester.getRect(
          find.byKey(const ValueKey('chart-save-label')),
        );
        expect(labelRight.right, width - 22);
        final nextArrow = tester.getRect(
          find.byKey(const ValueKey('chart-next-period')),
        );
        expect(nextArrow.right, lessThanOrEqualTo(labelRight.left));
      });
    }

    testWidgets('overspent is red and negative net is red', (tester) async {
      await addPeriod(1, periodStart, periodEnd);
      await addTx(periodStart, 'income', 1000000);
      await addTx(periodStart, 'expense', 1200000);
      await openScreen(tester);
      final save = tester.widget<Text>(
        find.byKey(const ValueKey('chart-save-label')),
      );
      expect(save.data, 'overspent');
      expect(save.style!.color, AppColors.expense);
      final net = tester.widget<Text>(
        find.byKey(const ValueKey('chart-hero-net')),
      );
      expect(net.data, '-Rp 200.000');
      expect(net.style!.color, AppColors.expense);
    });

    testWidgets('no income hides the save label', (tester) async {
      await addPeriod(1, periodStart, periodEnd);
      await addTx(periodStart, 'expense', 50000);
      await openScreen(tester);
      expect(find.byKey(const ValueKey('chart-save-label')), findsNothing);
    });

    testWidgets('month has no arrows and a month label', (tester) async {
      await openScreen(tester);
      expect(find.byKey(const ValueKey('chart-prev-period')), findsNothing);
      expect(find.byKey(const ValueKey('chart-next-period')), findsNothing);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('chart-hero-range')))
            .data,
        DateFormat('MMM yyyy', 'en_US').format(today).toUpperCase(),
      );
    });

    testWidgets('period arrows move between periods', (tester) async {
      final prevStart = periodStart.subtract(const Duration(days: 40));
      final prevEnd = periodStart.subtract(const Duration(days: 1));
      await addPeriod(1, prevStart, prevEnd);
      await addPeriod(2, periodStart, periodEnd);
      await addTx(prevStart, 'income', 900000);
      await openScreen(tester);
      expect(container.read(chartFilterProvider).salaryPeriod!.id, 2);

      await tester.tap(find.byKey(const ValueKey('chart-prev-period')));
      await settle(tester);
      expect(container.read(chartFilterProvider).salaryPeriod!.id, 1);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('chart-hero-net'))).data,
        '+Rp 900.000',
      );

      await tester.tap(find.byKey(const ValueKey('chart-prev-period')));
      await settle(tester);
      expect(container.read(chartFilterProvider).salaryPeriod!.id, 1);

      await tester.tap(find.byKey(const ValueKey('chart-next-period')));
      await settle(tester);
      expect(container.read(chartFilterProvider).salaryPeriod!.id, 2);
    });

    testWidgets('year label shows only the year', (tester) async {
      await openScreen(tester);
      container.read(chartFilterProvider.notifier).state = const ChartFilter(
        unit: ChartUnit.year,
      );
      await settle(tester);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('chart-hero-range')))
            .data,
        '${today.year}',
      );
    });

    for (final width in [390.0, 320.0]) {
      testWidgets('real width ${width.toInt()}: billion-size amounts fit', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.reset);
        final c = ProviderContainer(
          overrides: [todayProvider.overrideWithValue(today)],
        );
        addTearDown(c.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: c,
            child: MaterialApp(
              theme: AppTheme.dark,
              home: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: ChartHero(
                    data: ChartData(
                      labels: const ['W1'],
                      captions: const ['x'],
                      ranges: [(start: today, end: today)],
                      income: const [1234567890],
                      expense: const [234567890],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.byKey(const ValueKey('chart-hero-net'))).right,
          lessThanOrEqualTo(width - 22),
        );
        expect(
          tester
              .getRect(find.byKey(const ValueKey('chart-ledger-income')))
              .right,
          lessThanOrEqualTo(width - 22),
        );
      });
    }
  });

  group('range dropdown', () {
    testWidgets('default is Period and the chevron flips while open', (
      tester,
    ) async {
      await addPeriod(1, periodStart, periodEnd);
      await openScreen(tester);
      expect(find.text('Period'), findsWidgets);
      expect(find.byKey(const ValueKey('chart-range-week')), findsNothing);

      double turns() => tester
          .widget<AnimatedRotation>(
            find.byKey(const ValueKey('chart-range-chevron')),
          )
          .turns;
      expect(turns(), 0);
      await tester.tap(find.byKey(const ValueKey('chart-range-button')));
      await tester.pump();
      await tester.pump();
      expect(turns(), 0.5);
      for (final name in ['week', 'month', 'year', 'period']) {
        expect(find.byKey(ValueKey('chart-range-$name')), findsOneWidget);
      }

      await tester.tap(find.byKey(const ValueKey('chart-range-year')));
      await settle(tester);
      expect(turns(), 0);
      expect(container.read(chartFilterProvider).unit, ChartUnit.year);
      expect(container.read(chartFilterProvider).isSalaryPeriod, isFalse);
    });

    testWidgets('default is Month without a covering period', (tester) async {
      await openScreen(tester);
      expect(container.read(chartFilterProvider).unit, ChartUnit.month);
    });

    testWidgets('choosing Period goes back to the current period', (
      tester,
    ) async {
      await addPeriod(1, periodStart, periodEnd);
      await openScreen(tester);
      container.read(chartFilterProvider.notifier).state = const ChartFilter(
        unit: ChartUnit.week,
      );
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('chart-range-button')));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('chart-range-period')));
      await settle(tester);
      expect(container.read(chartFilterProvider).salaryPeriod!.id, 1);
    });

    testWidgets('changing range resets the selected bucket', (tester) async {
      await addPeriod(1, periodStart, periodEnd);
      await addTx(periodStart, 'income', 1000);
      await openScreen(tester);
      container.read(chartSelectedBucketProvider.notifier).state = 0;
      container.read(chartFilterProvider.notifier).state = const ChartFilter();
      await settle(tester);
      expect(container.read(chartSelectedBucketProvider), isNull);
    });

    for (final width in [390.0, 320.0]) {
      testWidgets('real width ${width.toInt()}: header fits', (tester) async {
        await openScreen(tester, width: width);
        expect(tester.takeException(), isNull);
        expect(tester.getTopLeft(find.text('Chart')).dx, 22);
        final range = tester.getRect(
          find.byKey(const ValueKey('chart-range-button')),
        );
        expect(range.height, greaterThanOrEqualTo(44));
        expect(range.right, lessThanOrEqualTo(width));
      });
    }
  });

  group('chart card', () {
    for (final width in [390.0, 320.0]) {
      for (final count in [5, 7, 12]) {
        for (final bar in [false, true]) {
          testWidgets(
            'real width ${width.toInt()}, $count buckets, ${bar ? 'bar' : 'line'}: fits',
            (tester) async {
              final data = count == 12 ? _monthly() : _weekly(count);
              final c = await openCard(tester, data, width: width);
              if (bar) c.read(chartViewProvider.notifier).state = ChartView.bar;
              await tester.pump();
              expect(tester.takeException(), isNull);

              final card = tester.getRect(find.byType(ChartCard));
              expect(card.left, 22);
              expect(card.right, width - 22);

              for (var i = 0; i < 4; i++) {
                final label = find.byKey(ValueKey('chart-y-label-$i'));
                expect(tester.getSize(label).height, lessThan(16));
                expect(
                  tester.getRect(label).right,
                  lessThanOrEqualTo(
                    tester
                            .getRect(find.byKey(const ValueKey('chart-plot')))
                            .left +
                        1,
                  ),
                );
              }

              final xs = <Rect>[];
              for (var i = 0; i < count; i++) {
                final f = find.byKey(ValueKey('chart-x-label-$i'));
                if (f.evaluate().isEmpty) continue;
                final r = tester.getRect(f);
                expect(tester.getSize(f).height, lessThan(16));
                xs.add(r);
              }
              expect(xs, isNotEmpty);
              for (var i = 1; i < xs.length; i++) {
                expect(xs[i - 1].right, lessThanOrEqualTo(xs[i].left + 0.01));
              }
              if (width == 320 && count == 12) {
                expect(xs.length, lessThan(12));
              }
              if (width == 390 && count <= 7) {
                expect(xs.length, count);
              }

              final strip = tester.getRect(
                find.byKey(const ValueKey('chart-inspect-strip')),
              );
              final values = tester.getRect(
                find.byKey(const ValueKey('chart-inspect-values')),
              );
              expect(values.right, lessThanOrEqualTo(strip.right));
              expect(
                tester
                    .getRect(find.byKey(const ValueKey('chart-inspect-title')))
                    .right,
                lessThanOrEqualTo(values.left),
              );
            },
          );
        }
      }
    }

    testWidgets('y labels are tidy and single line', (tester) async {
      await openCard(tester, _weekly(5));
      final texts = [
        for (var i = 0; i < 4; i++)
          tester.widget<Text>(find.byKey(ValueKey('chart-y-label-$i'))).data,
      ];
      expect(texts, ['0', '10jt', '20jt', '30jt']);
    });

    testWidgets('initial selection is the bucket containing today', (
      tester,
    ) async {
      await openCard(tester, _weekly(5), on: DateTime(2026, 12, 18));
      expect(stripTitle(tester), 'W3 · 15-21 Dec');
      final c = tester.widget<Text>(
        find.byKey(const ValueKey('chart-x-label-2')),
      );
      expect(c.style!.color, AppColors.primary);
      final other = tester.widget<Text>(
        find.byKey(const ValueKey('chart-x-label-1')),
      );
      expect(other.style!.color, AppColors.textMuted);
    });

    testWidgets('falls back to the last bucket when today is outside', (
      tester,
    ) async {
      await openCard(tester, _weekly(5), on: DateTime(2027, 3, 1));
      expect(stripTitle(tester), 'W5 · 29-35 Dec');
    });

    testWidgets('tapping a bucket selects it in line and bar', (tester) async {
      final c = await openCard(tester, _weekly(5));
      await tapBucket(tester, 1, 5);
      expect(stripTitle(tester), 'W2 · 8-14 Dec');
      expect(c.read(chartSelectedBucketProvider), 1);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('chart-x-label-1')))
            .style!
            .color,
        AppColors.primary,
      );

      await tester.tap(find.byKey(const ValueKey('chart-view-bar')));
      await tester.pump();
      expect(c.read(chartViewProvider), ChartView.bar);
      expect(stripTitle(tester), 'W2 · 8-14 Dec');
      await tapBucket(tester, 4, 5);
      expect(stripTitle(tester), 'W5 · 29-35 Dec');
      final painter =
          tester
                  .widget<CustomPaint>(
                    find.byKey(const ValueKey('chart-highlight')),
                  )
                  .painter!
              as ChartHighlightPainter;
      expect(painter.selected, 4);
      expect(painter.bar, isTrue);
    });

    testWidgets('strip shows signed compact numbers', (tester) async {
      final data = ChartData(
        labels: const ['Nov'],
        captions: const ['Nov 2026'],
        ranges: [(start: DateTime(2026, 11), end: DateTime(2026, 11, 30))],
        income: const [24800000],
        expense: const [14200000],
      );
      await openCard(tester, data);
      expect(stripTitle(tester), 'Nov 2026');
      final values = tester.widget<Text>(
        find.byKey(const ValueKey('chart-inspect-values')),
      );
      expect(values.textSpan!.toPlainText(), '+24,8jt · -14,2jt');
    });

    testWidgets('empty bucket shows zeros', (tester) async {
      final data = ChartData(
        labels: const ['W1', 'W2'],
        captions: const ['1-7 Dec', '8-14 Dec'],
        ranges: [
          (start: DateTime(2026, 12, 1), end: DateTime(2026, 12, 7)),
          (start: DateTime(2026, 12, 8), end: DateTime(2026, 12, 14)),
        ],
        income: const [0, 1000000],
        expense: const [0, 400000],
      );
      await openCard(tester, data, on: DateTime(2026, 12, 2));
      final values = tester.widget<Text>(
        find.byKey(const ValueKey('chart-inspect-values')),
      );
      expect(values.textSpan!.toPlainText(), '0 · 0');
    });

    testWidgets('taps outside the plot are ignored', (tester) async {
      final c = await openCard(tester, _weekly(5));
      final rect = tester.getRect(find.byKey(const ValueKey('chart-plot')));
      await tester.tapAt(Offset(rect.left - 10, rect.center.dy));
      await tester.pump();
      expect(c.read(chartSelectedBucketProvider), isNull);
    });

    testWidgets('toggle styles: gold when active', (tester) async {
      await openCard(tester, _weekly(5));
      Color bg(String key) => tester
          .widget<Container>(
            find.descendant(
              of: find.byKey(ValueKey(key)),
              matching: find.byType(Container),
            ),
          )
          .color!;
      expect(bg('chart-view-line'), AppColors.primary);
      expect(bg('chart-view-bar'), AppColors.background);
      await tester.tap(find.byKey(const ValueKey('chart-view-bar')));
      await tester.pump();
      expect(bg('chart-view-bar'), AppColors.primary);
      expect(bg('chart-view-line'), AppColors.background);
    });
  });

  group('breakdown', () {
    Future<void> seed() async {
      await db
          .into(db.accounts)
          .insert(
            AccountsCompanion.insert(
              id: const Value(1),
              name: 'BCA',
              color: const Value('#4A90E2'),
            ),
          );
      await db
          .into(db.accounts)
          .insert(AccountsCompanion.insert(id: const Value(2), name: 'GoPay'));
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: const Value(1),
              name: 'Housing',
              color: const Value('#D4A5A0'),
              type: 'expense',
            ),
          );
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: const Value(2),
              name: 'Groceries',
              type: 'expense',
            ),
          );
      await addPeriod(1, periodStart, periodEnd);
      await addTx(
        periodStart,
        'expense',
        57100000,
        accountId: 1,
        categoryId: 1,
      );
      await addTx(periodStart, 'expense', 640000, accountId: 2, categoryId: 2);
      await addTx(periodStart, 'expense', 335000);
    }

    testWidgets('account mode rows, percent and No account', (tester) async {
      await seed();
      await openScreen(tester);
      await tester.scrollUntilVisible(
        find.text('EXPENSE BREAKDOWN'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('BCA'), findsOneWidget);
      expect(find.text('Rp 57,1jt'), findsOneWidget);
      expect(find.text('Rp 640k'), findsOneWidget);
      expect(find.text('No account'), findsOneWidget);
      final total = 57100000 + 640000 + 335000;
      expect(
        find.text(chartPercentText(57100000 / total * 100)),
        findsOneWidget,
      );
      expect(chartPercentText(50.34), '50.3%');
      final names = [
        for (final t in tester.widgetList<Text>(find.byType(Text)))
          if (['BCA', 'GoPay', 'No account'].contains(t.data)) t.data,
      ];
      expect(names, ['BCA', 'GoPay', 'No account']);
      expect(find.byType(ChartBreakdownRow), findsNWidgets(3));
    });

    testWidgets('category mode switches rows and keeps colors', (tester) async {
      await seed();
      await openScreen(tester);
      await tester.scrollUntilVisible(
        find.text('EXPENSE BREAKDOWN'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('chart-breakdown-category')));
      await settle(tester);
      expect(
        container.read(chartBreakdownModeProvider),
        ChartBreakdownMode.category,
      );
      expect(find.text('Housing'), findsOneWidget);
      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('No category'), findsOneWidget);
      expect(find.text('BCA'), findsNothing);
      final swatch = tester.widget<Container>(
        find.byKey(const ValueKey('chart-breakdown-swatch')).first,
      );
      expect(swatch.color, AppColors.fromHex('#D4A5A0'));
      Color bg(String key) => tester
          .widget<Container>(
            find.descendant(
              of: find.byKey(ValueKey(key)),
              matching: find.byType(Container),
            ),
          )
          .color!;
      expect(bg('chart-breakdown-category'), AppColors.surfaceVariant);
      expect(bg('chart-breakdown-account'), AppColors.background);
    });

    for (final width in [390.0, 320.0]) {
      testWidgets('real width ${width.toInt()}: rows fit', (tester) async {
        await seed();
        await openScreen(tester, width: width);
        await tester.scrollUntilVisible(
          find.text('EXPENSE BREAKDOWN'),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        final card = tester.getRect(find.byType(ChartBreakdownCard));
        expect(card.left, 22);
        expect(card.right, width - 22);
        final toggle = tester.getRect(
          find.byKey(const ValueKey('chart-breakdown-account')),
        );
        final cat = tester.getRect(
          find.byKey(const ValueKey('chart-breakdown-category')),
        );
        expect(cat.right, lessThanOrEqualTo(card.right - 16 + 1));
        expect(toggle.height, lessThan(24));
        final title = tester.getRect(find.text('EXPENSE BREAKDOWN'));
        expect(title.right, lessThanOrEqualTo(toggle.left));
        for (final t in ['Rp 57,1jt', 'Rp 640k']) {
          expect(
            tester.getRect(find.text(t)).right,
            lessThanOrEqualTo(card.right - 16),
          );
        }
      });
    }

    testWidgets('no accounts used keeps the card with an account hint', (
      tester,
    ) async {
      await addPeriod(1, periodStart, periodEnd);
      await addTx(periodStart, 'expense', 1000);
      await openScreen(tester);
      await tester.scrollUntilVisible(
        find.text('EXPENSE BREAKDOWN'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.byKey(const ValueKey('chart-breakdown-empty')),
        findsOneWidget,
      );
    });
  });

  group('states', () {
    testWidgets('empty range shows the message and keeps the hero', (
      tester,
    ) async {
      await addPeriod(1, periodStart, periodEnd);
      await openScreen(tester);
      expect(find.text('No data for this range.'), findsOneWidget);
      expect(find.byType(ChartCard), findsNothing);
      expect(find.byKey(const ValueKey('chart-prev-period')), findsOneWidget);
    });

    testWidgets('loading shows a skeleton without errors', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          chartProvider.overrideWith(
            (ref) => Future<ChartData>.delayed(
              const Duration(days: 1),
              () => _weekly(2),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(theme: AppTheme.dark, home: const ChartScreen()),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(ChartCard), findsNothing);
      expect(find.byType(ChartHero), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(days: 2));
    });

    testWidgets('failure shows the error view with retry', (tester) async {
      await openScreen(
        tester,
        overrides: [
          chartProvider.overrideWith(
            (ref) => Future<ChartData>.error(Exception('boom')),
          ),
        ],
      );
      expect(find.byType(AppErrorView), findsOneWidget);
      expect(find.byType(AppButton), findsOneWidget);
    });
  });
}
