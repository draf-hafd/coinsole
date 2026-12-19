import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/theme/app_theme.dart';
import 'package:coinsole/features/auth/presentation/controllers/auto_lock_controller.dart';
import 'package:coinsole/features/transactions/application/services/capture_hint.dart';
import 'package:coinsole/features/transactions/data/datasources/transaction_dao.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_filter.dart';
import 'package:coinsole/features/transactions/presentation/screens/capture_screen.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_extra_keys.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_field_registry.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_picker_list.dart';

void main() {
  late AppDatabase db;
  late TransactionDao dao;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = TransactionDao(db);
    Future<void> cat(int id, String name, String type) => db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(id: Value(id), name: name, type: type),
        );
    await cat(1, 'Coffee', 'expense');
    await cat(2, 'Meal', 'expense');
    await cat(3, 'Salary', 'income');
    for (final (id, name) in [(1, 'BCA'), (2, 'GoPay'), (3, 'Jago')]) {
      await db
          .into(db.accounts)
          .insert(AccountsCompanion.insert(id: Value(id), name: name));
    }
  });

  tearDown(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> open(WidgetTester tester, {double width = 390}) async {
    final prefs = await SharedPreferences.getInstance();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          nowProvider.overrideWithValue(() => DateTime(2026, 12, 18)),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          CaptureScreen(startDate: DateTime(2026, 12, 11)),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await settle(tester);
  }

  Future<void> typeIn(WidgetTester tester, int id, String text) async {
    await tester.enterText(
      find.byKey(ValueKey('field-$id')),
      '$captureGuard$text',
    );
    await settle(tester);
  }

  String fieldText(WidgetTester tester, int id) => tester
      .widget<TextField>(find.byKey(ValueKey('field-$id')))
      .controller!
      .text
      .substring(1);

  List<String> coloredWords(WidgetTester tester, int id) {
    final controller = tester
        .widget<TextField>(find.byKey(ValueKey('field-$id')))
        .controller!;
    final span = controller.buildTextSpan(
      context: tester.element(find.byKey(ValueKey('field-$id'))),
      style: const TextStyle(),
      withComposing: false,
    );
    return [
      for (final c in span.children ?? const <InlineSpan>[])
        if (c is TextSpan && c.style?.color != null) c.text!,
    ];
  }

  Future<void> pump2(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  Finder btn(String k) => find.byKey(ValueKey('pick-btn-$k'));
  Finder label(String k) => find.byKey(ValueKey('pick-label-$k'));
  Finder arrow(String k) => find.byKey(ValueKey('pick-arrow-$k'));

  Future<void> tapAway(WidgetTester tester) async {
    await tester.tapAt(const Offset(200, 20));
    await pump2(tester);
  }

  testWidgets('opens empty with focus, placeholder, hint and no bar', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('NEW ENTRIES'), findsOneWidget);
    expect(find.text('TODAY · 0 LINES'), findsOneWidget);
    expect(find.text('kopi 18k gopay'), findsOneWidget);
    expect(find.byKey(const ValueKey('capture-hint')), findsOneWidget);
    expect(find.text('SAVE (0)'), findsOneWidget);
    expect(find.text('add transaction...'), findsNothing);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('field-1')),
    );
    expect(field.focusNode!.hasFocus, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('typed words stay in the text and get coloured in place', (
    tester,
  ) async {
    await open(tester);
    await typeIn(tester, 1, 'kopi 18k gopay ');
    expect(fieldText(tester, 1), 'kopi 18k gopay ');
    expect(coloredWords(tester, 1), ['gopay']);
    expect(find.text('pick cat'), findsOneWidget);
    expect(find.text('Kopi · 11/12'), findsOneWidget);
    expect(find.text('! NEEDS CATEGORY · GoPay'), findsOneWidget);
    expect(find.text('11/12 · 1 LINE'), findsOneWidget);
    expect(find.byKey(const ValueKey('capture-hint')), findsNothing);
    await typeIn(tester, 1, 'kopi 18k gopay coffee');
    expect(coloredWords(tester, 1), ['gopay', 'coffee']);
    expect(find.text('ok'), findsOneWidget);
    await typeIn(tester, 1, 'kopi 18k gopa');
    expect(coloredWords(tester, 1), isEmpty);
  });

  testWidgets('a space after a recognised word leaves it untouched', (
    tester,
  ) async {
    await open(tester);
    await typeIn(tester, 1, 'gaji 5jt bca');
    await typeIn(tester, 1, 'gaji 5jt bca ');
    expect(fieldText(tester, 1), 'gaji 5jt bca ');
    expect(coloredWords(tester, 1), ['bca']);
  });

  testWidgets('transfer text is never rewritten', (tester) async {
    await open(tester);
    await typeIn(tester, 1, 'bca > jago 500k');
    expect(fieldText(tester, 1), 'bca > jago 500k');
    expect(coloredWords(tester, 1), ['bca', 'jago']);
    expect(find.text('transfer'), findsOneWidget);
  });

  testWidgets('a marked first word is not coloured as an account', (
    tester,
  ) async {
    await open(tester);
    await typeIn(tester, 1, '- cash 50k ');
    expect(coloredWords(tester, 1), isEmpty);
  });

  testWidgets('no choice is hidden: plain text needs account', (tester) async {
    await open(tester);
    await typeIn(tester, 1, 'kopi 18k');
    expect(find.text('needs account'), findsOneWidget);
    expect(find.text('! NEEDS ACCOUNT'), findsOneWidget);
    expect(find.text('SAVE (0)'), findsOneWidget);
    expect(coloredWords(tester, 1), isEmpty);
  });

  testWidgets('category list opens above the bar and writes the name', (
    tester,
  ) async {
    await open(tester);
    await typeIn(tester, 1, 'kopi 18k gopay');
    await tester.tap(arrow('category'));
    await pump2(tester);
    final list = tester.getRect(find.byType(CapturePickerList));
    final bar = tester.getRect(find.byType(CaptureExtraKeys));
    expect(list.bottom, lessThanOrEqualTo(bar.top));
    expect(find.byKey(const ValueKey('picker-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('picker-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('picker-3')), findsNothing);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('field-1')),
    );
    expect(field.focusNode!.hasFocus, isTrue);

    await tester.tap(find.byKey(const ValueKey('picker-2')));
    await pump2(tester);
    expect(find.byType(CapturePickerList), findsNothing);
    expect(fieldText(tester, 1), 'kopi 18k gopay Meal');
    expect(coloredWords(tester, 1), ['gopay', 'Meal']);
    expect(find.text('ok'), findsOneWidget);
    expect(find.text('SAVE (1)'), findsOneWidget);
  });

  testWidgets('picking replaces the recognised word of the same kind', (
    tester,
  ) async {
    await open(tester);
    await typeIn(tester, 1, 'kopi 18k gopay coffee');
    await tester.tap(label('account'));
    await pump2(tester);
    await tester.tap(find.byKey(const ValueKey('picker-3')));
    await pump2(tester);
    expect(fieldText(tester, 1), 'kopi 18k Jago coffee');
    expect(coloredWords(tester, 1), ['Jago', 'coffee']);
  });

  testWidgets('tapping outside the list closes it without a change', (
    tester,
  ) async {
    await open(tester);
    await typeIn(tester, 1, 'kopi 18k gopay');
    await tester.tap(find.byKey(const ValueKey('status-1')));
    await pump2(tester);
    expect(find.byType(CapturePickerList), findsOneWidget);
    await tapAway(tester);
    expect(find.byType(CapturePickerList), findsNothing);
    expect(fieldText(tester, 1), 'kopi 18k gopay');
  });

  group('picker buttons', () {
    testWidgets('disabled on an empty line and on a date line', (tester) async {
      await open(tester);
      await tester.tap(label('category'));
      await tester.pump();
      expect(find.byType(CapturePickerList), findsNothing);
      await typeIn(tester, 1, '12/12');
      await tester.tap(label('account'));
      await tester.pump();
      expect(find.byType(CapturePickerList), findsNothing);
      expect(fieldText(tester, 1), '12/12');
    });

    testWidgets('tapping the account suggestion writes it to the text', (
      tester,
    ) async {
      await open(tester);
      await typeIn(tester, 1, 'kopi 18k');
      expect(
        find.descendant(of: label('account'), matching: find.text('bca')),
        findsOneWidget,
      );
      await tester.tap(label('account'));
      await pump2(tester);
      expect(find.byType(CapturePickerList), findsNothing);
      expect(fieldText(tester, 1), 'kopi 18k BCA');
      expect(coloredWords(tester, 1), ['BCA']);
      expect(find.text('pick cat'), findsOneWidget);
    });

    testWidgets('after the word exists the label opens the full list', (
      tester,
    ) async {
      await open(tester);
      await typeIn(tester, 1, 'kopi 18k');
      await tester.tap(label('account'));
      await pump2(tester);
      await tester.tap(label('account'));
      await pump2(tester);
      expect(find.byKey(const ValueKey('picker-3')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('picker-3')));
      await pump2(tester);
      expect(fieldText(tester, 1), 'kopi 18k Jago');
    });

    testWidgets('arrow and long press open the list despite a suggestion', (
      tester,
    ) async {
      await open(tester);
      await typeIn(tester, 1, 'kopi 18k');
      await tester.tap(arrow('account'));
      await pump2(tester);
      expect(find.byType(CapturePickerList), findsOneWidget);
      expect(fieldText(tester, 1), 'kopi 18k');
      await tapAway(tester);
      await tester.longPress(label('category'));
      await pump2(tester);
      expect(find.byType(CapturePickerList), findsOneWidget);
      expect(find.byKey(const ValueKey('picker-3')), findsNothing);
    });

    testWidgets('history suggestion is written only on tap', (tester) async {
      await tester.runAsync(
        () => dao.create(
          TransactionModel(
            id: 0,
            transactionDate: '2026-07-01',
            transactionType: 'expense',
            amount: 10000,
            categoryId: 2,
            description: 'nasi',
            accountId: 1,
          ),
        ),
      );
      await open(tester);
      await typeIn(tester, 1, 'nasi 20k gopay');
      expect(find.text('pick cat'), findsOneWidget);
      expect(coloredWords(tester, 1), ['gopay']);
      expect(
        find.descendant(of: label('category'), matching: find.text('Meal')),
        findsOneWidget,
      );
      await tester.tap(label('category'));
      await pump2(tester);
      expect(fieldText(tester, 1), 'nasi 20k gopay Meal');
      expect(find.text('ok'), findsOneWidget);
      expect(find.text('SAVE (1)'), findsOneWidget);
    });

    testWidgets('transfer buttons show and write origin and destination', (
      tester,
    ) async {
      await open(tester);
      await typeIn(tester, 1, 'bca 500k');
      expect(btn('from'), findsOneWidget);
      expect(btn('category'), findsNothing);
      await tester.tap(label('to'));
      await pump2(tester);
      await tester.tap(find.byKey(const ValueKey('picker-3')));
      await pump2(tester);
      expect(fieldText(tester, 1), 'bca > Jago 500k');
      expect(coloredWords(tester, 1), ['bca', 'Jago']);
      expect(find.text('transfer'), findsOneWidget);
      await tester.tap(label('from'));
      await pump2(tester);
      await tester.tap(find.byKey(const ValueKey('picker-2')));
      await pump2(tester);
      expect(fieldText(tester, 1), 'GoPay > Jago 500k');
    });

    testWidgets('changing line closes the list, buttons follow the line', (
      tester,
    ) async {
      await open(tester);
      await typeIn(tester, 1, 'kopi 18k');
      await tester.tap(find.byKey(const ValueKey('key-TAB')));
      await settle(tester);
      await typeIn(tester, 2, 'bca > jago 500k');
      expect(btn('to'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('field-1')));
      await pump2(tester);
      expect(btn('category'), findsOneWidget);
      await tester.tap(arrow('category'));
      await pump2(tester);
      expect(find.byType(CapturePickerList), findsOneWidget);
      await tapAway(tester);
      expect(find.byType(CapturePickerList), findsNothing);
    });

    testWidgets('pick cat status focuses the line and opens categories', (
      tester,
    ) async {
      await open(tester);
      await typeIn(tester, 1, 'kopi 18k gopay');
      await tester.tap(find.byKey(const ValueKey('key-TAB')));
      await settle(tester);
      await typeIn(tester, 2, 'nasi 20k gopay');
      await tester.tap(find.byKey(const ValueKey('status-1')));
      await pump2(tester);
      expect(find.byType(CapturePickerList), findsOneWidget);
      final f = tester.widget<TextField>(find.byKey(const ValueKey('field-1')));
      expect(f.focusNode!.hasFocus, isTrue);
    });

    for (final width in [390.0, 320.0]) {
      testWidgets('real width ${width.toInt()}: long names, fixed SAVE', (
        tester,
      ) async {
        await open(tester, width: width);
        await typeIn(tester, 1, 'langganan tahunan hiburan 150k gopay');
        await tester.tap(arrow('category'));
        await pump2(tester);
        await tester.tap(find.byKey(const ValueKey('picker-2')));
        await pump2(tester);
        expect(tester.takeException(), isNull);
        final save = tester.getRect(find.byKey(const ValueKey('key-save')));
        expect(save.width, 104);
        final cat = tester.getRect(btn('category'));
        expect(cat.right, lessThanOrEqualTo(save.left));
        expect(cat.width, greaterThan(40));
        expect(fieldText(tester, 1), endsWith('gopay Meal'));
      });
    }
  });

  testWidgets('partial save keeps the rest, then full save closes', (
    tester,
  ) async {
    await open(tester);
    await typeIn(tester, 1, 'kopi 18k gopay coffee');
    await tester.tap(find.byKey(const ValueKey('key-+date')));
    await pump2(tester);
    await typeIn(tester, 2, 'ramen');
    expect(find.text('OK:1'), findsOneWidget);
    expect(find.text('!FIX:1'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('key-save')));
    await settle(tester);
    expect(find.text('✓ 1 saved · 1 left to fix'), findsOneWidget);
    expect(find.text('11/12 · 1 LEFT'), findsOneWidget);
    expect(find.text('SAVE (0)'), findsOneWidget);
    expect(find.byKey(const ValueKey('field-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('field-1')), findsNothing);

    await typeIn(tester, 2, 'ramen 20k gopay meal');
    await tester.tap(find.byKey(const ValueKey('key-save')));
    await settle(tester);
    await tester.pumpAndSettle();
    expect(find.text('NEW ENTRIES'), findsNothing);
    expect(find.text('1 transaction saved'), findsOneWidget);
    final rows = await tester.runAsync(
      () => dao.getAll(const TransactionFilter(limit: 100)),
    );
    expect(rows, hasLength(2));
  });

  testWidgets('what is typed is what is saved: description has no guard', (
    tester,
  ) async {
    await open(tester);
    await typeIn(tester, 1, 'kopi 18k gopay coffee');
    await tester.tap(find.byKey(const ValueKey('key-save')));
    await settle(tester);
    await tester.pumpAndSettle();
    final rows = await tester.runAsync(
      () => dao.getAll(const TransactionFilter(limit: 100)),
    );
    expect(rows!.single.description, 'kopi');
    expect(rows.single.amount, 18000);
    expect(rows.single.categoryId, 1);
    expect(rows.single.accountId, 2);
  });

  testWidgets('extra keys edit the active line', (tester) async {
    await open(tester);
    await typeIn(tester, 1, 'gaji 5jt');
    await tester.tap(find.byKey(const ValueKey('key-+')));
    await settle(tester);
    expect(fieldText(tester, 1), '+ gaji 5jt');
    await tester.tap(find.byKey(const ValueKey('key--')));
    await settle(tester);
    expect(fieldText(tester, 1), '- gaji 5jt');
    await tester.tap(find.byKey(const ValueKey('key-TAB')));
    await settle(tester);
    expect(find.byKey(const ValueKey('field-2')), findsOneWidget);
  });

  testWidgets('adm key follows the active line kind', (tester) async {
    await open(tester);
    Color admColor() => tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const ValueKey('key-adm')),
            matching: find.text('adm'),
          ),
        )
        .style!
        .color!;
    await typeIn(tester, 1, 'kopi 18k');
    expect(admColor().a, lessThan(1));
    await tester.tap(find.byKey(const ValueKey('key-adm')));
    await settle(tester);
    expect(fieldText(tester, 1), 'kopi 18k');

    await typeIn(tester, 1, 'bca > jago 500k');
    expect(admColor().a, 1);
    await tester.tap(find.byKey(const ValueKey('key-adm')));
    await settle(tester);
    expect(fieldText(tester, 1), 'bca > jago 500k adm');
  });

  testWidgets('backspace key removes characters, then the empty line', (
    tester,
  ) async {
    await open(tester);
    await typeIn(tester, 1, 'kopi 18k');
    await tester.tap(find.byKey(const ValueKey('key-backspace')));
    await settle(tester);
    expect(fieldText(tester, 1), 'kopi 18');
    await tester.tap(find.byKey(const ValueKey('key-TAB')));
    await settle(tester);
    expect(find.byKey(const ValueKey('field-2')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('key-backspace')));
    await settle(tester);
    expect(find.byKey(const ValueKey('field-2')), findsNothing);
    expect(fieldText(tester, 1), 'kopi 18');
  });

  testWidgets('keyboard backspace on an empty line removes it', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('key-TAB')));
    await settle(tester);
    await tester.enterText(find.byKey(const ValueKey('field-2')), '');
    await settle(tester);
    expect(find.byKey(const ValueKey('field-2')), findsNothing);
    expect(find.byKey(const ValueKey('field-1')), findsOneWidget);
  });

  testWidgets('a lone empty line stays', (tester) async {
    await open(tester);
    await tester.enterText(find.byKey(const ValueKey('field-1')), '');
    await settle(tester);
    expect(find.byKey(const ValueKey('field-1')), findsOneWidget);
  });

  testWidgets('close with unsaved lines asks, Keep editing keeps content', (
    tester,
  ) async {
    await open(tester);
    await typeIn(tester, 1, 'kopi 18k');
    await tester.tap(find.byKey(const ValueKey('capture-close')));
    await tester.pumpAndSettle();
    expect(find.text('Close without saving?'), findsOneWidget);
    expect(
      find.text('1 unsaved line will be lost (0 ready, 1 need fixing).'),
      findsOneWidget,
    );
    await tester.tap(find.text('KEEP EDITING'));
    await tester.pumpAndSettle();
    expect(find.text('Close without saving?'), findsNothing);
    expect(find.text('NEW ENTRIES'), findsOneWidget);
    expect(fieldText(tester, 1), 'kopi 18k');
  });

  testWidgets('Discard closes without saving', (tester) async {
    await open(tester);
    await typeIn(tester, 1, 'kopi 18k');
    await tester.tap(find.byKey(const ValueKey('capture-close')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('DISCARD'));
    await tester.pumpAndSettle();
    expect(find.text('NEW ENTRIES'), findsNothing);
    final rows = await tester.runAsync(
      () => dao.getAll(const TransactionFilter(limit: 100)),
    );
    expect(rows, isEmpty);
  });

  testWidgets('system back asks like the close button', (tester) async {
    await open(tester);
    await typeIn(tester, 1, 'kopi 18k');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Close without saving?'), findsOneWidget);
  });

  testWidgets('empty editor closes without a dialog', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('capture-close')));
    await tester.pumpAndSettle();
    expect(find.text('Close without saving?'), findsNothing);
    expect(find.text('NEW ENTRIES'), findsNothing);
  });

  for (final width in [390.0, 320.0]) {
    testWidgets(
      'caret stays above extra-keys while a long line wraps ${width.toInt()}',
      (tester) async {
        await open(tester, width: width);
        for (var i = 0; i < 6; i++) {
          await tester.tap(find.byKey(const ValueKey('key-TAB')));
          await settle(tester);
        }
        await typeIn(
          tester,
          7,
          'makan siang bersama tim kantor di warung padang dekat stasiun lama '
          'sekali sambil membahas rencana kerja bulan depan dan seterusnya '
          '85k gopay groceries',
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final field = tester.getRect(find.byKey(const ValueKey('field-7')));
        final bar = tester.getRect(find.byType(CaptureExtraKeys));
        expect(field.height, greaterThan(40));
        expect(field.bottom, lessThanOrEqualTo(bar.top + 0.5));
        expect(field.top, greaterThan(0));
        expect(coloredWords(tester, 7), ['gopay']);
      },
    );
  }

  testWidgets('Enter on a wrapped entry adds exactly one entry', (
    tester,
  ) async {
    await open(tester, width: 320);
    await typeIn(
      tester,
      1,
      'makan siang bersama tim kantor di warung padang dekat stasiun 85k',
    );
    await tester.showKeyboard(find.byKey(const ValueKey('field-1')));
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await settle(tester);
    expect(find.byKey(const ValueKey('field-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('field-3')), findsNothing);
  });

  testWidgets('whole flow: type, tap suggestions, save everything', (
    tester,
  ) async {
    await open(tester);
    await typeIn(tester, 1, 'kopi 18k');
    await tester.tap(label('account'));
    await pump2(tester);
    await tester.tap(arrow('category'));
    await pump2(tester);
    await tester.tap(find.byKey(const ValueKey('picker-1')));
    await pump2(tester);
    expect(fieldText(tester, 1), 'kopi 18k BCA Coffee');
    await tester.tap(find.byKey(const ValueKey('key-TAB')));
    await settle(tester);
    await typeIn(tester, 2, 'bca > gopay 500k adm 2,5k');
    expect(find.text('SAVE (2)'), findsOneWidget);
    expect(find.text('Admin fee · 11/12'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('key-save')));
    await settle(tester);
    await tester.pumpAndSettle();
    expect(find.text('NEW ENTRIES'), findsNothing);
    final rows = await tester.runAsync(
      () => dao.getAll(const TransactionFilter(limit: 100)),
    );
    expect(rows!.length, greaterThanOrEqualTo(3));
  });

  Future<void> paste(
    WidgetTester tester,
    int id,
    String text, {
    int? cursor,
  }) async {
    final finder = find.byKey(ValueKey('field-$id'));
    final controller = tester.widget<TextField>(finder).controller!;
    final old = controller.text;
    final at = cursor == null ? old.length : cursor + 1;
    controller.selection = TextSelection.collapsed(offset: at);
    await tester.enterText(
      finder,
      old.substring(0, at) + text + old.substring(at),
    );
    await settle(tester);
  }

  List<String> allTexts(WidgetTester tester) => [
    for (final f in find.byType(TextField).evaluate())
      (f.widget as TextField).controller!.text.substring(1),
  ];

  for (final width in [390.0, 320.0]) {
    group('paste and hints at ${width.toInt()}', () {
      testWidgets('three lines become three entries', (tester) async {
        await open(tester, width: width);
        await paste(
          tester,
          1,
          'kopi 18k gopay\n+ gaji 5jt bca\nbca > jago 500k',
        );
        expect(allTexts(tester), [
          'kopi 18k gopay',
          '+ gaji 5jt bca',
          'bca > jago 500k',
        ]);
        expect(find.byKey(const ValueKey('line-4')), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('date lines become headings, blanks dropped, crlf', (
        tester,
      ) async {
        await open(tester, width: width);
        await paste(
          tester,
          1,
          '11/06\r\nkopi 18k gopay\r\n\r\n12/06\r\nramen 67k bca',
        );
        expect(allTexts(tester), [
          '11/06',
          'kopi 18k gopay',
          '12/06',
          'ramen 67k bca',
        ]);
        expect(find.byKey(const ValueKey('line-5')), findsNothing);
        expect(find.textContaining('invalid date'), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('paste in the middle of a line', (tester) async {
        await open(tester, width: width);
        await typeIn(tester, 1, 'kopi gopay');
        await paste(tester, 1, '18k\nramen 67k', cursor: 5);
        expect(allTexts(tester), [
          'kopi 18kgopay'.replaceFirst('kopi 18kgopay', 'kopi 18k'),
          'ramen 67k gopay',
        ]);
      });

      testWidgets('single line paste is inserted with no new entry', (
        tester,
      ) async {
        await open(tester, width: width);
        await typeIn(tester, 1, 'kopi gopay');
        await paste(tester, 1, '18k ', cursor: 5);
        expect(allTexts(tester), ['kopi 18k gopay']);
      });

      testWidgets('hints follow the focused line', (tester) async {
        await open(tester, width: width);
        await typeIn(tester, 1, 'bca');
        expect(find.text(captureHintTransfer), findsOneWidget);
        await typeIn(tester, 1, 'kopi 18k');
        expect(find.text(captureHintAccount), findsOneWidget);
        expect(find.text(captureHintTransfer), findsNothing);
        await typeIn(tester, 1, 'nasi uduk 25k bca');
        expect(find.text(captureHintCategory), findsOneWidget);
        expect(find.text(captureHintAccount), findsNothing);
        await tester.tap(find.byKey(const ValueKey('status-1')));
        await pump2(tester);
        await tester.tap(find.byKey(const ValueKey('picker-1')));
        await pump2(tester);
        expect(find.byKey(const ValueKey('hint-1')), findsNothing);
        await tester.tap(find.byKey(const ValueKey('key-TAB')));
        await settle(tester);
        await typeIn(tester, 2, 'kopi 18k');
        expect(find.text(captureHintAccount), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('field-1')));
        await settle(tester);
        expect(find.byKey(const ValueKey('hint-2')), findsNothing);
        expect(tester.takeException(), isNull);
      });
    });
  }
}
