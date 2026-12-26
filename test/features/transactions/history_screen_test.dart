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
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/transactions/data/datasources/transaction_dao.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/transaction_screen.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_swipe_row.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_range_dropdown.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_row.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';

String _fmt(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final periodStart = today.subtract(const Duration(days: 40));
  final periodEnd = today.add(const Duration(days: 10));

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
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: const Value(2),
            name: 'Salary',
            color: const Value('#2EA043'),
            type: 'income',
          ),
        );
    for (final (id, name) in [(1, 'GoPay'), (2, 'BCA')]) {
      await db
          .into(db.accounts)
          .insert(AccountsCompanion.insert(id: Value(id), name: name));
    }
    await db
        .into(db.salaryPeriods)
        .insert(
          SalaryPeriodsCompanion.insert(
            id: const Value(1),
            name: 'Current',
            startDate: _fmt(periodStart),
            endDate: _fmt(periodEnd),
          ),
        );
  });

  tearDown(() => db.close());

  Future<void> addTx(
    DateTime date,
    String type,
    double amount, {
    String? description,
    int? categoryId,
    int? accountId,
    int? toAccountId,
  }) => db
      .into(db.transactions)
      .insert(
        TransactionsCompanion.insert(
          transactionDate: _fmt(date),
          transactionType: type,
          amount: amount,
          description: Value(description),
          categoryId: Value(categoryId),
          accountId: Value(accountId),
          toAccountId: Value(toAccountId),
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

  /// Rentang awal tes: periode berjalan, kecuali [day] (bawaan layar).
  Future<void> open(
    WidgetTester tester, {
    double width = 390,
    bool day = false,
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
    if (!day) {
      container.read(rangeFilterProvider.notifier).state = RangeFilter.period(
        SalaryPeriodModel(
          id: 1,
          name: 'Current',
          startDate: _fmt(periodStart),
          endDate: _fmt(periodEnd),
        ),
      );
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const TransactionScreen(),
        ),
      ),
    );
    await settle(tester);
  }

  Text textOf(WidgetTester tester, Finder f) => tester.widget<Text>(f);

  group('header and range dropdown', () {
    for (final width in [390.0, 320.0]) {
      testWidgets('real width ${width.toInt()}: header fits', (tester) async {
        await open(tester, width: width);
        expect(tester.takeException(), isNull);
        expect(find.text('History'), findsOneWidget);
        final search = tester.getRect(
          find.byKey(const ValueKey('history-search-button')),
        );
        final range = tester.getRect(
          find.byKey(const ValueKey('history-range-button')),
        );
        expect(search.width, greaterThanOrEqualTo(44));
        expect(search.height, greaterThanOrEqualTo(44));
        expect(range.height, greaterThanOrEqualTo(44));
        expect(search.right, lessThanOrEqualTo(range.left));
        expect(range.right, lessThanOrEqualTo(width));
        expect(tester.getTopLeft(find.text('History')).dx, 22);
        expect(
          tester.getRect(find.text('History')).right,
          lessThanOrEqualTo(search.left),
        );
      });
    }

    testWidgets('search icon is 34 x 34 on a card background', (tester) async {
      await open(tester);
      final box = find.descendant(
        of: find.byKey(const ValueKey('history-search-button')),
        matching: find.byType(Container),
      );
      expect(tester.getSize(box.first), const Size(34, 34));
    });

    testWidgets('default is today and no chip row or search field', (
      tester,
    ) async {
      await addTx(today, 'expense', 1000, description: 'Now', categoryId: 1);
      await addTx(yesterday, 'expense', 1000, description: 'Then');
      await open(tester, day: true);
      expect(find.text('Day'), findsOneWidget);
      expect(find.text('Now'), findsOneWidget);
      expect(find.text('Then'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('TRANSACTIONS'), findsNothing);
      expect(
        container.read(rangeFilterProvider),
        RangeFilter(unit: RangeUnit.day, anchor: today),
      );
    });

    testWidgets('default stays Day without a period', (tester) async {
      await db.delete(db.salaryPeriods).go();
      await open(tester, day: true);
      expect(find.text('Day'), findsOneWidget);
      expect(find.text('No-spend day'), findsOneWidget);
    });

    testWidgets('opens six choices and the chevron flips', (tester) async {
      await open(tester);
      AnimatedRotation chevron() => tester.widget<AnimatedRotation>(
        find.byKey(const ValueKey('history-range-chevron')),
      );
      expect(chevron().turns, 0);
      await tester.tap(find.byKey(const ValueKey('history-range-button')));
      await tester.pumpAndSettle();
      expect(chevron().turns, 0.5);
      for (final c in HistoryRangeChoice.values) {
        expect(find.byKey(ValueKey('history-range-${c.name}')), findsOneWidget);
      }
      await tester.tap(find.byKey(const ValueKey('popover-barrier')));
      await tester.pumpAndSettle();
      expect(chevron().turns, 0);
      expect(find.byKey(const ValueKey('history-range-week')), findsNothing);
    });

    testWidgets('choosing Week applies it and updates the label', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.byKey(const ValueKey('history-range-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('history-range-week')));
      await tester.pumpAndSettle();
      await settle(tester);
      expect(container.read(rangeFilterProvider).unit, RangeUnit.week);
      expect(container.read(rangeFilterProvider).isSalaryPeriod, isFalse);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('history-range-button')),
          matching: find.text('Week'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('history-range-week')), findsNothing);
    });

    testWidgets('choosing Period returns to the current period', (
      tester,
    ) async {
      await open(tester);
      container.read(rangeFilterProvider.notifier).state = RangeFilter.now(
        RangeUnit.year,
      );
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('history-range-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('history-range-period')));
      await tester.pumpAndSettle();
      await settle(tester);
      expect(container.read(rangeFilterProvider).salaryPeriod?.id, 1);
    });

    testWidgets('the heatmap slot sits between header and nav row', (
      tester,
    ) async {
      await open(tester);
      final header = tester.getRect(find.text('History'));
      final nav = tester.getRect(
        find.byKey(const ValueKey('history-range-label')),
      );
      expect(
        find.byKey(const ValueKey('history-heatmap-slot')),
        findsOneWidget,
      );
      final slot = tester.getRect(
        find.byKey(const ValueKey('history-heatmap-slot')),
      );
      expect(slot.top, greaterThan(header.bottom));
      expect(slot.bottom, lessThanOrEqualTo(nav.top));
    });
  });

  group('nav row', () {
    testWidgets('shows period dates and signed net from all transactions', (
      tester,
    ) async {
      await addTx(today, 'income', 12500000, categoryId: 2, accountId: 2);
      for (var i = 0; i < 12; i++) {
        await addTx(
          yesterday,
          'expense',
          415166.67,
          categoryId: 1,
          accountId: 1,
        );
      }
      await addTx(today, 'transfer', 700000, accountId: 2, toAccountId: 1);
      await open(tester);
      final fmt = DateFormat('d MMM');
      expect(
        textOf(tester, find.byKey(const ValueKey('history-range-label'))).data,
        '${fmt.format(periodStart)} – ${fmt.format(periodEnd)}',
      );
      expect(
        textOf(tester, find.byKey(const ValueKey('history-net'))).data,
        '+7,52jt',
      );
    });

    testWidgets('net is negative with a minus sign', (tester) async {
      await addTx(today, 'expense', 4980000, categoryId: 1, accountId: 1);
      await open(tester);
      expect(
        textOf(tester, find.byKey(const ValueKey('history-net'))).data,
        '-4,98jt',
      );
    });

    testWidgets('period arrows walk the period list; end arrows disabled', (
      tester,
    ) async {
      await db
          .into(db.salaryPeriods)
          .insert(
            SalaryPeriodsCompanion.insert(
              id: const Value(2),
              name: 'Older',
              startDate: _fmt(periodStart.subtract(const Duration(days: 40))),
              endDate: _fmt(periodStart.subtract(const Duration(days: 1))),
            ),
          );
      await open(tester);
      InkWell arrow(String k) => tester.widget<InkWell>(
        find.descendant(
          of: find.byKey(ValueKey(k)),
          matching: find.byType(InkWell),
        ),
      );
      expect(arrow('history-next').onTap, isNull);
      expect(arrow('history-prev').onTap, isNotNull);
      await tester.tap(find.byKey(const ValueKey('history-prev')));
      await settle(tester);
      expect(container.read(rangeFilterProvider).salaryPeriod?.id, 2);
      expect(arrow('history-next').onTap, isNotNull);
      expect(arrow('history-prev').onTap, isNull);
    });

    testWidgets('week arrows shift the range', (tester) async {
      await open(tester);
      container.read(rangeFilterProvider.notifier).state = RangeFilter.now(
        RangeUnit.week,
      );
      await settle(tester);
      final before = container.read(rangeFilterProvider).anchor;
      await tester.tap(find.byKey(const ValueKey('history-prev')));
      await settle(tester);
      expect(
        container.read(rangeFilterProvider).anchor,
        before.subtract(const Duration(days: 7)),
      );
    });

    testWidgets('All shows All time with no arrows', (tester) async {
      await open(tester);
      container.read(rangeFilterProvider.notifier).state = RangeFilter.now(
        RangeUnit.all,
      );
      await settle(tester);
      expect(
        textOf(tester, find.byKey(const ValueKey('history-range-label'))).data,
        'All time',
      );
      expect(find.byKey(const ValueKey('history-prev')), findsNothing);
      expect(find.byKey(const ValueKey('history-next')), findsNothing);
    });

    for (final width in [390.0, 320.0]) {
      testWidgets('real width ${width.toInt()}: nav row fits', (tester) async {
        await addTx(today, 'income', 12500000, categoryId: 2, accountId: 2);
        await open(tester, width: width);
        expect(tester.takeException(), isNull);
        final label = tester.getRect(
          find.byKey(const ValueKey('history-range-label')),
        );
        final next = tester.getRect(find.byKey(const ValueKey('history-next')));
        final net = tester.getRect(find.byKey(const ValueKey('history-net')));
        expect(label.right, lessThanOrEqualTo(next.left + 1));
        expect(next.right, lessThanOrEqualTo(net.left + 1));
        expect(net.right, width - 22);
      });
    }
  });

  group('day card and rows', () {
    testWidgets('day total covers the whole day beyond the first page', (
      tester,
    ) async {
      for (var i = 0; i < 14; i++) {
        await addTx(today, 'expense', 10000, categoryId: 1, accountId: 1);
      }
      await open(tester);
      expect(find.byType(HistoryRow).evaluate().length, lessThan(14));
      expect(
        textOf(tester, find.byKey(const ValueKey('history-day-total'))).data,
        '-140.000',
      );
    });

    testWidgets('titles: gold on newest, grey on older', (tester) async {
      await addTx(today, 'expense', 10000, categoryId: 1, accountId: 1);
      final older = today.subtract(const Duration(days: 5));
      await addTx(older, 'expense', 25000, categoryId: 1, accountId: 1);
      await open(tester);
      final titles = tester
          .widgetList<Text>(find.byKey(const ValueKey('history-day-title')))
          .toList();
      final first = DateFormat('d MMM').format(today).toUpperCase();
      expect(titles.first.data, 'TODAY · $first');
      expect(titles.first.style!.color, AppColors.primary);
      expect(titles, hasLength(2));
      expect(
        titles.last.data,
        DateFormat('d MMM yyyy').format(older).toUpperCase(),
      );
      expect(titles.last.style!.color, AppColors.textSecondary);
      final totals = tester
          .widgetList<Text>(find.byKey(const ValueKey('history-day-total')))
          .map((t) => t.data)
          .toList();
      expect(totals, ['-10.000', '-25.000']);
    });

    testWidgets('yesterday title', (tester) async {
      await addTx(yesterday, 'expense', 1000, categoryId: 1, accountId: 1);
      await open(tester);
      expect(
        find.text(
          'YESTERDAY · ${DateFormat('d MMM').format(yesterday).toUpperCase()}',
        ),
        findsOneWidget,
      );
    });

    testWidgets('expense row: dot, title, subtitle, signed amount', (
      tester,
    ) async {
      await addTx(
        today,
        'expense',
        67000,
        description: 'Ramen',
        categoryId: 1,
        accountId: 1,
      );
      await open(tester);
      expect(find.text('Ramen'), findsOneWidget);
      expect(find.text('Meal · GoPay'), findsOneWidget);
      final amount = find.descendant(
        of: find.byType(HistoryRow),
        matching: find.text('-67.000'),
      );
      expect(amount, findsOneWidget);
      final dot = find.byKey(const ValueKey('history-row-dot'));
      expect(tester.getSize(dot), const Size(6, 6));
      expect(tester.widget<Container>(dot).color, AppColors.fromHex('#E8836B'));
      expect(textOf(tester, amount).style!.color, AppColors.textPrimary);
      expect(find.textContaining('Rp'), findsNothing);
      expect(find.text(historyShortDate(_fmt(today))), findsNothing);
    });

    testWidgets('income and transfer rows', (tester) async {
      await addTx(today, 'income', 5000000, categoryId: 2, accountId: 2);
      await addTx(today, 'transfer', 500000, accountId: 2, toAccountId: 1);
      await open(tester);
      expect(
        find.descendant(
          of: find.byType(HistoryRow),
          matching: find.text('+5.000.000'),
        ),
        findsOneWidget,
      );
      expect(find.text('→ 500.000'), findsOneWidget);
      expect(find.text('BCA → GoPay'), findsOneWidget);
      final total = tester
          .widget<Text>(find.byKey(const ValueKey('history-day-total')))
          .data;
      expect(total, '+5.000.000');
    });

    for (final width in [390.0, 320.0]) {
      testWidgets('real width ${width.toInt()}: long text and big amounts', (
        tester,
      ) async {
        await addTx(
          today,
          'expense',
          123456789,
          description: 'Langganan tahunan layanan hiburan keluarga besar',
          categoryId: 1,
          accountId: 1,
        );
        await open(tester, width: width);
        expect(tester.takeException(), isNull);
        final card = tester.getRect(
          find.byKey(const ValueKey('history-day-title')),
        );
        expect(card.left, 22 + 16);
        final amount = tester.getRect(
          find.descendant(
            of: find.byType(HistoryRow),
            matching: find.text('-123.456.789'),
          ),
        );
        expect(amount.right, width - 22 - 16);
        final row = tester.getSize(find.byType(HistoryRow).first);
        expect(row.height, greaterThanOrEqualTo(44));
        expect(row.width, width - 44 - 32);
      });
    }

    testWidgets('empty range shows the empty message', (tester) async {
      await open(tester);
      expect(find.text('No transactions in this range'), findsOneWidget);
    });

    testWidgets('tapping a row opens the edit sheet', (tester) async {
      await addTx(
        today,
        'expense',
        67000,
        description: 'Ramen',
        categoryId: 1,
        accountId: 1,
      );
      await open(tester);
      await tester.tap(find.text('Ramen'));
      await tester.pumpAndSettle();
      expect(find.text('Edit entry'), findsOneWidget);
    });
  });

  Future<void> openSearch(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('history-search-button')));
    await tester.pump();
    await tester.pump();
  }

  Future<void> typeQuery(WidgetTester tester, String text) async {
    await tester.enterText(
      find.byKey(const ValueKey('history-search-field')),
      text,
    );
    await tester.pump(const Duration(milliseconds: 350));
    await settle(tester);
  }

  Future<void> seedCoffee() async {
    await addTx(
      today,
      'expense',
      37000,
      description: 'Iced coffee',
      categoryId: 1,
      accountId: 1,
    );
    await addTx(
      yesterday,
      'expense',
      27000,
      description: 'Kopi coffee susu',
      categoryId: 1,
      accountId: 1,
    );
    await addTx(
      yesterday,
      'expense',
      18000,
      description: 'Coffee hitam',
      categoryId: 1,
      accountId: 2,
    );
    await addTx(
      yesterday,
      'income',
      99000,
      description: 'Ramen refund',
      categoryId: 2,
      accountId: 2,
    );
    await addTx(
      today,
      'income',
      5000,
      description: 'coffee gift',
      categoryId: 2,
      accountId: 2,
    );
  }

  group('search mode', () {
    testWidgets('icon opens a terminal bar with chips and hides the nav row', (
      tester,
    ) async {
      await open(tester);
      expect(find.byKey(const ValueKey('history-search-field')), findsNothing);
      await openSearch(tester);
      expect(
        find.byKey(const ValueKey('history-search-field')),
        findsOneWidget,
      );
      expect(find.text(r'$'), findsOneWidget);
      for (final k in ['all', 'expense', 'income', 'transfer']) {
        expect(find.byKey(ValueKey('history-chip-$k')), findsOneWidget);
      }
      expect(
        find.byKey(const ValueKey('history-search-clear')),
        findsOneWidget,
      );
      final field = tester.widget<TextField>(
        find.byKey(const ValueKey('history-search-field')),
      );
      expect(field.focusNode?.hasFocus ?? field.autofocus, isTrue);
    });

    testWidgets('typing shows summary, total and a SEARCH RESULTS card', (
      tester,
    ) async {
      await seedCoffee();
      await open(tester);
      await openSearch(tester);
      await typeQuery(tester, 'coffee');
      expect(
        textOf(
          tester,
          find.byKey(const ValueKey('history-summary-count')),
        ).data,
        '4 matches in Period',
      );
      expect(
        textOf(
          tester,
          find.byKey(const ValueKey('history-summary-total')),
        ).data,
        '-77.000',
      );
      expect(find.text('SEARCH RESULTS · "coffee"'), findsOneWidget);
      expect(find.byKey(const ValueKey('history-range-label')), findsNothing);
      final short = DateFormat('d MMM').format(yesterday);
      expect(find.text('Kopi coffee susu · $short'), findsOneWidget);
      expect(
        find.text('Iced coffee · ${DateFormat('d MMM').format(today)}'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('history-day-title')), findsOneWidget);
    });

    testWidgets('type chips filter results and the summary follows', (
      tester,
    ) async {
      await seedCoffee();
      await open(tester);
      await openSearch(tester);
      await typeQuery(tester, 'coffee');
      await tester.tap(find.byKey(const ValueKey('history-chip-expense')));
      await settle(tester);
      expect(
        textOf(
          tester,
          find.byKey(const ValueKey('history-summary-count')),
        ).data,
        '3 matches in Period',
      );
      expect(
        textOf(
          tester,
          find.byKey(const ValueKey('history-summary-total')),
        ).data,
        '-82.000',
      );
      await tester.tap(find.byKey(const ValueKey('history-chip-income')));
      await settle(tester);
      expect(
        textOf(
          tester,
          find.byKey(const ValueKey('history-summary-count')),
        ).data,
        '1 match in Period',
      );
      expect(
        textOf(
          tester,
          find.byKey(const ValueKey('history-summary-total')),
        ).data,
        '+5.000',
      );
    });

    testWidgets('selected chip is gold, others are not', (tester) async {
      await open(tester);
      await openSearch(tester);
      Color? fill(String k) =>
          (tester
                      .widget<Container>(
                        find.descendant(
                          of: find.byKey(ValueKey('history-chip-$k')),
                          matching: find.byType(Container),
                        ),
                      )
                      .decoration!
                  as BoxDecoration)
              .color;
      expect(fill('all'), AppColors.primary);
      expect(fill('expense'), AppColors.surface);
      await tester.tap(find.byKey(const ValueKey('history-chip-expense')));
      await settle(tester);
      expect(fill('all'), AppColors.surface);
      expect(fill('expense'), AppColors.primary);
    });

    testWidgets('no matches shows 0 matches and the empty message', (
      tester,
    ) async {
      await seedCoffee();
      await open(tester);
      await openSearch(tester);
      await typeQuery(tester, 'zzzz');
      expect(
        textOf(
          tester,
          find.byKey(const ValueKey('history-summary-count')),
        ).data,
        '0 matches in Period',
      );
      expect(find.text('No transactions in this range'), findsOneWidget);
    });

    testWidgets('the x button clears the text and keeps search open', (
      tester,
    ) async {
      await seedCoffee();
      await open(tester);
      await openSearch(tester);
      await typeQuery(tester, 'coffee');
      await tester.tap(find.byKey(const ValueKey('history-search-clear')));
      await settle(tester);
      expect(container.read(transactionSearchProvider), '');
      expect(
        tester
            .widget<TextField>(
              find.byKey(const ValueKey('history-search-field')),
            )
            .controller!
            .text,
        '',
      );
      expect(
        find.byKey(const ValueKey('history-search-field')),
        findsOneWidget,
      );
    });

    testWidgets('tapping the search icon again closes and resets everything', (
      tester,
    ) async {
      await seedCoffee();
      await open(tester);
      await openSearch(tester);
      await typeQuery(tester, 'coffee');
      await tester.tap(find.byKey(const ValueKey('history-chip-expense')));
      await settle(tester);
      await openSearch(tester);
      await settle(tester);
      expect(find.byKey(const ValueKey('history-search-field')), findsNothing);
      expect(container.read(transactionSearchProvider), '');
      expect(container.read(historyTypeFilterProvider), HistoryTypeFilter.all);
      expect(container.read(historySearchOpenProvider), isFalse);
      expect(find.byKey(const ValueKey('history-range-label')), findsOneWidget);
      expect(find.text('SEARCH RESULTS · "coffee"'), findsNothing);
      expect(find.byKey(const ValueKey('history-day-title')), findsWidgets);
    });

    testWidgets('search spans the whole range, not only loaded pages', (
      tester,
    ) async {
      for (var i = 0; i < 25; i++) {
        await addTx(
          today,
          'expense',
          1000,
          description: 'bulk $i',
          categoryId: 1,
          accountId: 1,
        );
      }
      await open(tester);
      await openSearch(tester);
      await typeQuery(tester, 'bulk');
      expect(
        textOf(
          tester,
          find.byKey(const ValueKey('history-summary-count')),
        ).data,
        '25 matches in Period',
      );
      expect(
        textOf(
          tester,
          find.byKey(const ValueKey('history-summary-total')),
        ).data,
        '-25.000',
      );
    });

    group('opened from Day', () {
      String label(WidgetTester tester) => tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const ValueKey('history-range-button')),
              matching: find.byType(Text),
            ),
          )
          .data!;

      testWidgets('looks through the current period', (tester) async {
        for (final back in [1, 5, 20]) {
          await addTx(
            today.subtract(Duration(days: back)),
            'expense',
            1000,
            description: 'coffee',
            categoryId: 1,
          );
        }
        await open(tester, day: true);
        await openSearch(tester);
        await typeQuery(tester, 'coffee');
        expect(
          textOf(
            tester,
            find.byKey(const ValueKey('history-summary-count')),
          ).data,
          '3 matches in Period',
        );
      });

      testWidgets('without a period looks through the month', (tester) async {
        await db.delete(db.salaryPeriods).go();
        await open(tester, day: true);
        await openSearch(tester);
        await settle(tester);
        expect(label(tester), 'Month');
        await openSearch(tester);
        await settle(tester);
        expect(label(tester), 'Day');
      });

      testWidgets('closing brings the opened day back', (tester) async {
        await open(tester, day: true);
        final opened = RangeFilter(
          unit: RangeUnit.day,
          anchor: today.subtract(const Duration(days: 20)),
        );
        container.read(rangeFilterProvider.notifier).state = opened;
        await settle(tester);
        for (var i = 0; i < 2; i++) {
          await openSearch(tester);
          await settle(tester);
          expect(label(tester), 'Period');
          await openSearch(tester);
          await settle(tester);
          expect(container.read(rangeFilterProvider), opened);
        }
      });

      testWidgets('a range picked while searching stays', (tester) async {
        await open(tester, day: true);
        await openSearch(tester);
        await settle(tester);
        await tester.tap(find.byKey(const ValueKey('history-range-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('history-range-year')));
        await tester.pumpAndSettle();
        await settle(tester);
        await openSearch(tester);
        await settle(tester);
        expect(label(tester), 'Year');
      });

      testWidgets('closing before the periods load keeps the day', (
        tester,
      ) async {
        await open(tester, day: true);
        expect(container.exists(salaryPeriodProvider), isFalse);
        toggle() => tester.tap(
          find.byKey(const ValueKey('history-search-button')),
        );
        await toggle();
        await toggle();
        await tester.pump();
        await settle(tester);
        expect(container.read(historySearchOpenProvider), isFalse);
        expect(label(tester), 'Day');
      });
    });

    testWidgets('other ranges do not change with the search', (tester) async {
      await open(tester);
      final range = RangeFilter.now(RangeUnit.week);
      container.read(rangeFilterProvider.notifier).state = range;
      await settle(tester);
      await openSearch(tester);
      await settle(tester);
      expect(container.read(rangeFilterProvider), range);
      await openSearch(tester);
      await settle(tester);
      expect(container.read(rangeFilterProvider), range);
    });

    for (final width in [390.0, 320.0]) {
      testWidgets('real width ${width.toInt()}: bar, chips, summary fit', (
        tester,
      ) async {
        await seedCoffee();
        await open(tester, width: width);
        await openSearch(tester);
        await typeQuery(tester, 'coffee');
        expect(tester.takeException(), isNull);
        final bar = tester.getRect(
          find
              .ancestor(
                of: find.byKey(const ValueKey('history-search-field')),
                matching: find.byType(Container),
              )
              .first,
        );
        expect(bar.left, 22);
        expect(bar.right, width - 22);
        expect(bar.height, greaterThanOrEqualTo(44));
        final chips = [
          for (final k in ['all', 'expense', 'income', 'transfer'])
            tester.getRect(find.byKey(ValueKey('history-chip-$k'))),
        ];
        if (width >= 390) {
          expect(chips.map((c) => c.top).toSet(), hasLength(1));
        }
        for (final c in chips) {
          expect(c.width, lessThan(120));
          expect(c.left, greaterThanOrEqualTo(22));
          expect(c.right, lessThanOrEqualTo(width - 22));
          expect(c.height, 30);
        }
        final count = tester.getRect(
          find.byKey(const ValueKey('history-summary-count')),
        );
        final total = tester.getRect(
          find.byKey(const ValueKey('history-summary-total')),
        );
        expect(count.right, lessThanOrEqualTo(total.left));
        expect(total.right, width - 22);
      });
    }
  });

  group('swipe to delete', () {
    Future<void> seedRows() async {
      await addTx(
        today,
        'expense',
        180000,
        description: 'Supermarket run',
        categoryId: 1,
        accountId: 1,
      );
      await addTx(
        today,
        'expense',
        67000,
        description: 'Ramen',
        categoryId: 1,
        accountId: 2,
      );
    }

    Finder rowOf(String title) => find.ancestor(
      of: find.text(title),
      matching: find.byType(HistorySwipeRow),
    );

    testWidgets('dragging reveals a 78 x 44 Delete slot and lifts the row', (
      tester,
    ) async {
      await seedRows();
      await open(tester);
      expect(find.byKey(const ValueKey('history-delete-slot')), findsNothing);
      final gesture = await tester.startGesture(
        tester.getCenter(rowOf('Ramen')),
      );
      await gesture.moveBy(const Offset(-60, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(-20, 0));
      await tester.pump();
      expect(
        tester.getSize(find.byKey(const ValueKey('history-delete-slot'))),
        const Size(78, 44),
      );
      expect(find.text('Delete'), findsOneWidget);
      final lifted = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: rowOf('Ramen'),
              matching: find.byKey(const ValueKey('history-swipe-surface')),
            ),
          )
          .single;
      final deco = lifted.decoration as BoxDecoration;
      expect(deco.color, AppColors.liftedRow);
      expect(deco.border, isNotNull);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('history-delete-slot')), findsNothing);
    });

    testWidgets('releasing before the threshold springs back with no dialog', (
      tester,
    ) async {
      await seedRows();
      await open(tester);
      await tester.drag(rowOf('Ramen'), const Offset(-60, 0));
      await tester.pumpAndSettle();
      expect(find.text('Delete transaction?'), findsNothing);
      expect(find.text('Ramen'), findsOneWidget);
    });

    testWidgets('past the threshold opens the confirm with a mini receipt', (
      tester,
    ) async {
      await seedRows();
      await open(tester);
      await tester.drag(rowOf('Supermarket run'), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.text('Delete transaction?'), findsOneWidget);
      expect(find.text('This action cannot be undone.'), findsOneWidget);
      final preview = find.byKey(const ValueKey('history-delete-preview'));
      expect(
        find.descendant(of: preview, matching: find.text('Supermarket run')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: preview,
          matching: find.text(
            'Meal · GoPay · ${DateFormat('d MMM').format(today)}',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: preview, matching: find.text('-Rp 180.000')),
        findsOneWidget,
      );
      expect(find.text('CANCEL'), findsOneWidget);
    });

    testWidgets('cancel keeps the row', (tester) async {
      await seedRows();
      await open(tester);
      await tester.drag(rowOf('Supermarket run'), const Offset(-300, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CANCEL'));
      await tester.pumpAndSettle();
      expect(find.text('Delete transaction?'), findsNothing);
      expect(find.text('Supermarket run'), findsOneWidget);
      expect(find.text('Transaction deleted'), findsNothing);
    });

    testWidgets('confirm deletes, shows the snackbar, totals refresh', (
      tester,
    ) async {
      await seedRows();
      await open(tester);
      await tester.drag(rowOf('Supermarket run'), const Offset(-300, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DELETE'));
      await tester.pump();
      await settle(tester);
      await settle(tester);
      await tester.pump(const Duration(milliseconds: 400));
      await settle(tester);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Transaction deleted'), findsOneWidget);
      expect(find.text('Supermarket run'), findsNothing);
      expect(find.text('Ramen'), findsOneWidget);
      expect(
        textOf(tester, find.byKey(const ValueKey('history-day-total'))).data,
        '-67.000',
      );
      expect(
        textOf(tester, find.byKey(const ValueKey('history-net'))).data,
        '-67k',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('swipe also works on a search result', (tester) async {
      await seedCoffee();
      await open(tester);
      await openSearch(tester);
      await typeQuery(tester, 'Iced');
      await tester.drag(
        find.byType(HistorySwipeRow).first,
        const Offset(-300, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('Delete transaction?'), findsOneWidget);
    });
  });

  group('kept behaviour', () {
    testWidgets('adjustment rows ask to delete when tapped', (tester) async {
      await addTx(today, 'adjustment', -5000, accountId: 1);
      await open(tester);
      await tester.tap(find.text('Adjustment'));
      await tester.pumpAndSettle();
      expect(find.text('Delete transaction?'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('history-delete-preview')),
          matching: find.text('-Rp 5.000'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('CANCEL'));
      await tester.pumpAndSettle();
      expect(find.text('Adjustment'), findsOneWidget);
    });

    testWidgets('an admin fee row opens its parent transfer', (tester) async {
      await TransactionDao(db).createTransfer(
        TransactionModel(
          id: 0,
          transactionDate: _fmt(today),
          transactionType: 'transfer',
          amount: 500000,
          accountId: 2,
          toAccountId: 1,
        ),
        fee: 6500,
      );
      await open(tester);
      await tester.tap(find.text('Admin Fee'));
      await tester.pumpAndSettle();
      expect(find.text('Edit transfer'), findsOneWidget);
    });

    testWidgets('more pages load when scrolled to the end', (tester) async {
      for (var i = 0; i < 25; i++) {
        await addTx(
          today.subtract(Duration(days: i % 5)),
          'expense',
          1000,
          description: 'bulk $i',
          categoryId: 1,
          accountId: 1,
        );
      }
      await open(tester);
      int loaded() =>
          container.read(transactionsControllerProvider).value!.length;
      expect(loaded(), 10);
      for (var i = 0; i < 4; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -2000));
        await settle(tester);
      }
      expect(loaded(), greaterThan(10));
    });

    testWidgets('a salary period range lists only its transactions', (
      tester,
    ) async {
      await addTx(
        today,
        'expense',
        1000,
        description: 'inside',
        categoryId: 1,
        accountId: 1,
      );
      await addTx(
        periodStart.subtract(const Duration(days: 3)),
        'expense',
        2000,
        description: 'outside',
        categoryId: 1,
        accountId: 1,
      );
      await open(tester);
      expect(find.text('inside'), findsOneWidget);
      expect(find.text('outside'), findsNothing);
    });
  });
}
