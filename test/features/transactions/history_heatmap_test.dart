import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_theme.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/features/transactions/application/services/spend_heatmap.dart';
import 'package:coinsole/features/transactions/domain/models/spend_heatmap.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/transaction_screen.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_heatmap_painter.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';

String _fmt(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final window = heatmapWindow(today);
  final days = today.difference(window.start).inDays + 1;
  final todayCol = today.difference(window.start).inDays ~/ 7;
  final todayRow = today.weekday - 1;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: const Value(1),
            name: 'Meal',
            color: const Value('#E8836B'),
            type: 'expense',
          ),
        );
    await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(id: const Value(1), name: 'GoPay'));
  });

  tearDown(() => db.close());

  Future<void> addTx(
    DateTime date,
    double amount, {
    String type = 'expense',
    String? description,
  }) => db
      .into(db.transactions)
      .insert(
        TransactionsCompanion.insert(
          transactionDate: _fmt(date),
          transactionType: type,
          amount: amount,
          description: Value(description),
          categoryId: Value(type == 'expense' ? 1 : null),
          accountId: const Value(1),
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

  Future<void> open(
    WidgetTester tester, {
    double width = 390,
    bool wait = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 844);
    addTearDown(tester.view.reset);
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    addTearDown(container.dispose);
    // Bawaan layar adalah Day; tes ini mulai dari luar Day Mode.
    container.read(rangeFilterProvider.notifier).state = RangeFilter.now(
      RangeUnit.month,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const TransactionScreen(),
        ),
      ),
    );
    if (wait) await settle(tester);
  }

  final grid = find.byKey(const ValueKey('history-heatmap-grid'));
  HeatmapPainter painter(WidgetTester tester) =>
      tester.widget<CustomPaint>(grid).painter! as HeatmapPainter;

  Offset cellCenter(WidgetTester tester, int col, int row) {
    final p = painter(tester);
    return tester.getTopLeft(grid) + p.cellRect(col, row).center;
  }

  String legend(WidgetTester tester) => tester
      .widget<Text>(find.byKey(const ValueKey('history-heatmap-legend')))
      .data!;

  Text navLabel(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const ValueKey('history-range-label')));

  Future<void> tapCell(WidgetTester tester, int col, int row) async {
    await tester.tapAt(cellCenter(tester, col, row));
    await settle(tester);
  }

  group('painter', () {
    final heat = SpendHeatmap(
      start: window.start,
      today: today,
      daily: {
        _fmt(window.start.add(const Duration(days: 1))): 40000,
        _fmt(window.start.add(const Duration(days: 2))): 80000,
        _fmt(window.start.add(const Duration(days: 3))): 150000,
        _fmt(window.start.add(const Duration(days: 4))): 250000,
      },
      average: 100000,
    );
    final p = HeatmapPainter(
      heat: heat,
      activeDate: null,
      cell: 14,
      start: window.start,
      today: today,
    );

    test('colours follow the five levels', () {
      expect(p.colorAt(0, 0), const Color(0xFF1F1F23));
      expect(p.colorAt(0, 1), const Color(0xFF164A2C));
      expect(p.colorAt(0, 2), const Color(0xFF2EA043));
      expect(p.colorAt(0, 3), const Color(0xFFC94145));
      expect(p.colorAt(0, 4), const Color(0xFFF06464));
    });

    test('days after today are not drawn, today is', () {
      expect(p.isDrawn(todayCol, todayRow), isTrue);
      if (todayRow < 6) expect(p.isDrawn(todayCol, todayRow + 1), isFalse);
      expect(p.isDrawn(0, 0), isTrue);
    });

    test('loading paints neutral cells', () {
      final loading = HeatmapPainter(
        heat: null,
        activeDate: null,
        cell: 14,
        start: window.start,
        today: today,
      );
      expect(loading.colorAt(0, 1), AppColors.surfaceVariant);
    });

    test('cell rects use a pitch of cell + 4', () {
      expect(p.cellRect(1, 0).left - p.cellRect(0, 0).left, 18);
      expect(p.cellRect(0, 1).top - p.cellRect(0, 0).top, 18);
      expect(p.cellRect(0, 0).size, const Size(14, 14));
    });
  });

  group('card layout', () {
    for (final width in [390.0, 320.0]) {
      testWidgets('real width ${width.toInt()}: all 16 columns visible', (
        tester,
      ) async {
        await addTx(today, days * 10000.0);
        await open(tester, width: width);
        expect(tester.takeException(), isNull);
        final p = painter(tester);
        final expectedCell = width == 390 ? 14.0 : 10.0;
        expect(p.cell, expectedCell);
        final gridRect = tester.getRect(grid);
        final card = tester.getRect(
          find.ancestor(of: grid, matching: find.byType(Container)).first,
        );
        expect(card.left, 22);
        expect(card.right, width - 22);
        final lastRight = gridRect.left + p.cellRect(15, 0).right;
        expect(lastRight, lessThanOrEqualTo(gridRect.right));
        expect(gridRect.right, lessThanOrEqualTo(card.right - 16 + 0.5));
        final first = gridRect.left + p.cellRect(0, 0).left;
        expect(first - gridRect.left, 22);
        expect(find.text('SPEND INTENSITY'), findsOneWidget);
        expect(find.text('16 weeks'), findsOneWidget);
        expect(find.text('low'), findsOneWidget);
        expect(find.text('high'), findsOneWidget);
        for (var i = 0; i < 5; i++) {
          expect(
            tester.getSize(find.byKey(ValueKey('history-heatmap-legend-$i'))),
            const Size(8, 8),
          );
        }
        final slot = tester.getRect(
          find.byKey(const ValueKey('history-heatmap-slot')),
        );
        final nav = tester.getRect(
          find.byKey(const ValueKey('history-range-label')),
        );
        final header = tester.getRect(find.text('History'));
        expect(slot.top, greaterThanOrEqualTo(header.bottom));
        expect(slot.bottom, lessThanOrEqualTo(nav.top));
        expect(card.height, lessThan(240));
      });

      testWidgets('real width ${width.toInt()}: tap hits by pitch', (
        tester,
      ) async {
        await open(tester, width: width);
        final p = painter(tester);
        final origin = tester.getTopLeft(grid);
        final rect = p.cellRect(2, 1);
        await tester.tapAt(origin + Offset(rect.right + 1.5, rect.top + 1));
        await settle(tester);
        final range = container.read(rangeFilterProvider);
        expect(range.unit, RangeUnit.day);
        expect(range.anchor, heatmapDateOf(window.start, 2, 1));
      });
    }

    testWidgets('legend shows the average and level swatch colours', (
      tester,
    ) async {
      await addTx(today, 400000);
      await addTx(today.subtract(const Duration(days: 1)), 500000);
      await open(tester);
      expect(legend(tester), 'Avg -450k/spend day');
      for (var i = 0; i < 5; i++) {
        final box = tester.widget<Container>(
          find.byKey(ValueKey('history-heatmap-legend-$i')),
        );
        expect((box.decoration as BoxDecoration).color, heatmapLevelColors[i]);
      }
      expect(painter(tester).colorAt(todayCol, todayRow), AppColors.income);
    });

    for (final width in [390.0, 320.0]) {
      testWidgets('real width ${width.toInt()}: average legend fits', (
        tester,
      ) async {
        await addTx(today, 400000);
        await addTx(today.subtract(const Duration(days: 1)), 500000);
        await open(tester, width: width);
        expect(tester.takeException(), isNull);
        final legendRect = tester.getRect(
          find.byKey(const ValueKey('history-heatmap-legend')),
        );
        final low = tester.getRect(find.text('low'));
        final high = tester.getRect(find.text('high'));
        expect(legendRect.right, lessThanOrEqualTo(low.left));
        expect(high.right, lessThanOrEqualTo(width - 22 - 16 + 0.5));
        if (width == 390) expect(legend(tester), 'Avg -450k/spend day');
      });
    }

    testWidgets('no spend: Avg 0/spend day and all cells empty', (
      tester,
    ) async {
      await open(tester);
      expect(legend(tester), 'Avg 0/spend day');
      expect(painter(tester).colorAt(0, 0), AppColors.heatEmpty);
    });

    testWidgets('transfers are ignored', (tester) async {
      await addTx(today, 500000, type: 'transfer');
      await open(tester);
      expect(legend(tester), 'Avg 0/spend day');
    });

    testWidgets('skeleton while loading', (tester) async {
      await open(tester, wait: false);
      expect(grid, findsOneWidget);
      expect(painter(tester).heat, isNull);
      expect(painter(tester).colorAt(0, 0), AppColors.surfaceVariant);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('history-heatmap-legend')))
            .data,
        '',
      );
      await settle(tester);
      expect(painter(tester).heat, isNotNull);
    });

    testWidgets('does not follow the range dropdown', (tester) async {
      await addTx(today, 10000);
      await open(tester);
      final before = painter(tester).heat;
      container.read(rangeFilterProvider.notifier).state = RangeFilter.now(
        RangeUnit.year,
      );
      await settle(tester);
      expect(painter(tester).heat, before);
      expect(legend(tester), 'Avg -10k/spend day');
    });

    testWidgets('refreshes after a transaction is added', (tester) async {
      await addTx(today, 10000);
      await open(tester);
      expect(legend(tester), 'Avg -10k/spend day');
      await container
          .read(transactionsControllerProvider.notifier)
          .create(
            transactionDate: _fmt(today),
            transactionType: 'expense',
            amount: 10000,
          );
      for (var i = 0; i < 4; i++) {
        await settle(tester);
      }
      expect(legend(tester), 'Avg -20k/spend day');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('search hides the card and closing brings it back', (
      tester,
    ) async {
      await open(tester);
      expect(grid, findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('history-search-button')));
      await tester.pump();
      await tester.pump();
      expect(grid, findsNothing);
      await tester.tap(find.byKey(const ValueKey('history-search-button')));
      await tester.pump();
      await settle(tester);
      expect(grid, findsOneWidget);
    });
  });

  group('day mode', () {
    testWidgets('tapping a day filters the list and frames the cell', (
      tester,
    ) async {
      await addTx(today, days * 10000.0, description: 'Big lunch');
      await addTx(today, 5000, description: 'Snack');
      await addTx(today, 2000, type: 'income', description: 'Tip');
      await addTx(
        today.subtract(const Duration(days: 1)),
        7000,
        description: 'Yesterday only',
      );
      await open(tester);
      await tapCell(tester, todayCol, todayRow);
      expect(container.read(rangeFilterProvider).unit, RangeUnit.day);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('history-range-button')),
          matching: find.text('Day'),
        ),
        findsOneWidget,
      );
      expect(painter(tester).activeDate, today);
      expect(
        navLabel(tester).data,
        DateFormat('EEE, d MMM yyyy').format(today),
      );
      final spent = days * 10000.0 + 5000;
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('history-net'))).data,
        '3 tx · -${CurrencyFormatter.input(spent)}',
      );
      expect(find.text('Big lunch'), findsOneWidget);
      expect(find.text('Snack'), findsOneWidget);
      expect(find.text('Yesterday only'), findsNothing);
    });

    testWidgets(
      'legend turns neutral with the multiple of the spend-day average',
      (tester) async {
        await addTx(today, 600000);
        await addTx(today.subtract(const Duration(days: 1)), 300000);
        await open(tester);
        await tapCell(tester, todayCol, todayRow);
        expect(legend(tester), '-600k · 1.3× avg');
        final style = tester
            .widget<Text>(find.byKey(const ValueKey('history-heatmap-legend')))
            .style!;
        expect(style.color, AppColors.textSecondary);
      },
    );

    testWidgets('a day without spending shows No-spend day', (tester) async {
      await addTx(today, days * 10000.0);
      await open(tester);
      await tapCell(tester, 0, 0);
      expect(find.text('No-spend day'), findsOneWidget);
      expect(find.text('No transactions in this range'), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('history-net'))).data,
        '0 tx · 0',
      );
      expect(legend(tester), startsWith('0 · 0.0× avg'));
    });

    testWidgets('arrows step a day and the frame follows', (tester) async {
      await open(tester);
      await tapCell(tester, 3, 2);
      final first = heatmapDateOf(window.start, 3, 2);
      expect(painter(tester).activeDate, first);
      await tester.tap(find.byKey(const ValueKey('history-next')));
      await settle(tester);
      expect(painter(tester).activeDate, first.add(const Duration(days: 1)));
      await tester.tap(find.byKey(const ValueKey('history-prev')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('history-prev')));
      await settle(tester);
      expect(
        painter(tester).activeDate,
        first.subtract(const Duration(days: 1)),
      );
    });

    testWidgets('the frame disappears outside the window', (tester) async {
      await open(tester);
      await tapCell(tester, 0, 0);
      await tester.tap(find.byKey(const ValueKey('history-prev')));
      await settle(tester);
      expect(container.read(rangeFilterProvider).unit, RangeUnit.day);
      final p = painter(tester);
      expect(p.activeDate, isNotNull);
      expect(p.activeDate!.isBefore(window.start), isTrue);
    });

    testWidgets('leaving through the dropdown ends day mode', (tester) async {
      await open(tester);
      await tapCell(tester, 3, 2);
      await tester.tap(find.byKey(const ValueKey('history-range-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('history-range-month')));
      await tester.pumpAndSettle();
      await settle(tester);
      expect(painter(tester).activeDate, isNull);
      expect(container.read(rangeFilterProvider).unit, RangeUnit.month);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('history-range-button')),
          matching: find.text('Month'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('future cells and the label area ignore taps', (tester) async {
      await open(tester);
      final before = container.read(rangeFilterProvider);
      if (todayRow < 6) {
        await tapCell(tester, todayCol, todayRow + 1);
      }
      await tester.tapAt(tester.getTopLeft(grid) + const Offset(8, 60));
      await settle(tester);
      expect(container.read(rangeFilterProvider), before);
    });

    for (final width in [390.0, 320.0]) {
      testWidgets('real width ${width.toInt()}: day mode nav and legend fit', (
        tester,
      ) async {
        await addTx(today, days * 10000.0);
        await open(tester, width: width);
        await tapCell(tester, todayCol, todayRow);
        expect(tester.takeException(), isNull);
        final label = tester.getRect(
          find.byKey(const ValueKey('history-range-label')),
        );
        final next = tester.getRect(find.byKey(const ValueKey('history-next')));
        final net = tester.getRect(find.byKey(const ValueKey('history-net')));
        expect(label.right, lessThanOrEqualTo(next.left + 1));
        expect(next.right, lessThanOrEqualTo(net.left + 1));
        expect(net.right, width - 22);
        final legendRect = tester.getRect(
          find.byKey(const ValueKey('history-heatmap-legend')),
        );
        final low = tester.getRect(find.text('low'));
        expect(legendRect.right, lessThanOrEqualTo(low.left));
        expect(low.right, lessThanOrEqualTo(width - 22 - 16));
      });
    }
  });
}
