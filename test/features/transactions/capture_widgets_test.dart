import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_theme.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/transactions/application/services/capture_line_composer.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_parser.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_resolver.dart';
import 'package:coinsole/features/transactions/domain/models/capture_line.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_display.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_editor.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_extra_keys.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_field_registry.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_header.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_picker_buttons.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_picker_list.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_popover.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_preview_panel.dart';
import 'package:coinsole/features/transactions/presentation/states/capture_state.dart';

const accounts = [
  AccountModel(id: 1, name: 'GoPay', color: '#4A7C8C'),
  AccountModel(id: 2, name: 'BCA', color: '#5B7A8C'),
  AccountModel(id: 3, name: 'Bank Jago', color: '#8C7A3D'),
  AccountModel(id: 4, name: 'Cash', color: '#6B8C5F'),
  AccountModel(id: 5, name: 'Bank Central Asia Tabungan Utama'),
];

const categories = [
  CategoryModel(id: 1, name: 'Coffee', color: '#CC7358', type: 'expense'),
  CategoryModel(
    id: 2,
    name: 'Entertainment',
    color: '#9B6B8C',
    type: 'expense',
  ),
  CategoryModel(id: 3, name: 'Salary', color: '#6B8C5F', type: 'income'),
  CategoryModel(
    id: 4,
    name: 'Subscription and Memberships',
    color: '#7B6D8D',
    type: 'expense',
  ),
];

CaptureState stateOf(
  List<CaptureLine> lines, {
  bool partial = false,
  String? banner,
}) {
  final aliases = buildAccountAliases([
    for (final a in accounts) (id: a.id, name: a.name),
  ]);
  final catAliases = buildCategoryAliases(categories);
  const parser = LineEntryParser();
  final today = DateTime(2026, 12, 11);
  final parsed = [
    for (final l in lines)
      parser.parse(
        l.text,
        today: today,
        accounts: aliases,
        categories: catAliases,
      ),
  ];
  final session = const LineEntryResolver().resolve(
    parsed,
    ResolveContext(
      today: today,
      startDate: today,
      accounts: aliases,
      categories: categories,
      lastAccountId: 1,
      autoDefaults: false,
    ),
  );
  return CaptureState(
    startDate: today,
    lines: lines,
    session: session,
    accounts: accounts,
    categories: categories,
    hadPartialSave: partial,
    banner: banner,
    loaded: true,
    focusedLineId: lines.first.id,
  );
}

Widget host(Widget child, double width, {double height = 700}) {
  return MaterialApp(
    theme: AppTheme.dark,
    home: MediaQuery(
      data: MediaQueryData(size: Size(width, height)),
      child: Scaffold(
        body: Center(
          child: SizedBox(width: width, height: height, child: child),
        ),
      ),
    ),
  );
}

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

void main() {
  extraKeysTests();
  popoverTests();
  adminFeeAndPlaceholderTests();
  wrapTests();
  final sample = [
    const CaptureLine(id: 1, text: '11'),
    const CaptureLine(
      id: 2,
      text:
          'kopi 18k'
          ' gopay coffee',
    ),
    const CaptureLine(
      id: 3,
      text:
          '+ gaji 5jt'
          ' bca salary',
    ),
    const CaptureLine(
      id: 4,
      text:
          'bca > bank jago '
          '500k',
    ),
    const CaptureLine(
      id: 5,
      text:
          'nasi uduk 25k'
          ' cash',
    ),
    const CaptureLine(id: 6, text: '12/12'),
    const CaptureLine(id: 7, text: 'ramen dana'),
  ];

  group('captureSubtitle', () {
    test('empty session', () {
      expect(
        captureSubtitle(
          stateOf([const CaptureLine(id: 1)]).session,
          hadPartialSave: false,
        ),
        'TODAY · 0 LINES',
      );
    });

    test('single date', () {
      final s = stateOf([
        const CaptureLine(id: 1, text: 'kopi 18k'),
        const CaptureLine(id: 2, text: 'nasi 20k'),
      ]);
      expect(
        captureSubtitle(s.session, hadPartialSave: false),
        '11/12 · 2 LINES',
      );
    });

    test('range and left', () {
      final s = stateOf(sample);
      expect(
        captureSubtitle(s.session, hadPartialSave: false),
        '11/12 – 12/12 · 5 LINES',
      );
      expect(
        captureSubtitle(s.session, hadPartialSave: true),
        '11/12 – 12/12 · 2 LEFT',
      );
    });
  });

  group('preview rows', () {
    test('net, titles, subtitles and amounts', () {
      final s = stateOf(sample);
      final rows = buildPreviewRows(
        s.session,
        accounts: accounts,
        categories: categories,
      );
      expect(formatNet(s.session.net), '+4.957.000 net');
      expect(rows.map((r) => r.title), [
        'Kopi · 11/12',
        'Gaji · 11/12',
        'BCA → Bank Jago · 11/12',
        'Nasi uduk · 11/12',
      ]);
      expect(rows.map((r) => r.subtitle), [
        'Coffee · GoPay',
        'Salary · BCA',
        'Account transfer',
        '! NEEDS CATEGORY · Cash',
      ]);
      expect(rows.map((r) => r.amount), [
        '-18.000',
        '+5.000.000',
        '→ 500.000',
        '-25.000',
      ]);
      expect(rows.map((r) => r.ready), [true, true, true, false]);
    });

    test('a line without an account is flagged and still counted in net', () {
      final s = stateOf([const CaptureLine(id: 1, text: 'kopi 18k')]);
      final rows = buildPreviewRows(
        s.session,
        accounts: accounts,
        categories: categories,
      );
      expect(rows.single.subtitle, '! NEEDS ACCOUNT');
      expect(rows.single.ready, isFalse);
      expect(formatNet(s.session.net), '-18.000 net');
    });

    test('net zero and negative', () {
      expect(formatNet(0), '0 net');
      expect(formatNet(-25000), '-25.000 net');
    });
  });

  for (final width in [390.0, 320.0]) {
    group('width ${width.toInt()}', () {
      testWidgets('header shows subtitle and close target', (tester) async {
        final s = stateOf(sample);
        await tester.pumpWidget(
          host(
            CaptureHeader(
              session: s.session,
              hadPartialSave: false,
              onClose: () {},
            ),
            width,
            height: 80,
          ),
        );
        expect(find.text('NEW ENTRIES'), findsOneWidget);
        expect(find.text('11/12 – 12/12 · 5 LINES'), findsOneWidget);
        final close = tester.getSize(
          find.byKey(const ValueKey('capture-close')),
        );
        expect(close.width, greaterThanOrEqualTo(44));
        expect(close.height, greaterThanOrEqualTo(44));
        expect(tester.takeException(), isNull);
      });

      testWidgets('preview with rows and scroll strip', (tester) async {
        final lines = [
          for (var i = 0; i < 7; i++)
            CaptureLine(
              id: i + 1,
              text:
                  'kopi ${i + 1}0'
                  ' gopay coffee',
            ),
        ];
        final s = stateOf(lines);
        final rows = buildPreviewRows(
          s.session,
          accounts: accounts,
          categories: categories,
        );
        await tester.pumpWidget(
          host(
            Align(
              alignment: Alignment.topCenter,
              child: CapturePreviewPanel(rows: rows, net: s.session.net),
            ),
            width,
          ),
        );
        await tester.pump();
        expect(find.text('LIVE RECEIPT PREVIEW'), findsOneWidget);
        expect(
          find.text('↑ 4 earlier entries · scroll to view'),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('capture-net')), findsOneWidget);
        final panel = tester.getSize(find.byType(CapturePreviewPanel));
        expect(panel.height, lessThan(230));
        expect(find.text('Kopi · 11/12'), findsWidgets);
        expect(tester.takeException(), isNull);
      });

      testWidgets('preview empty state', (tester) async {
        await tester.pumpWidget(
          host(const CapturePreviewPanel(rows: [], net: 0), width),
        );
        expect(find.text('0 net'), findsOneWidget);
        expect(find.text('No ready entries yet · type below'), findsOneWidget);
        expect(find.textContaining('earlier entries'), findsNothing);
      });

      testWidgets('warning row uses needs category copy', (tester) async {
        final s = stateOf(sample);
        final rows = buildPreviewRows(
          s.session,
          accounts: accounts,
          categories: categories,
        );
        await tester.pumpWidget(
          host(
            Align(
              alignment: Alignment.topCenter,
              child: CapturePreviewPanel(rows: rows, net: s.session.net),
            ),
            width,
          ),
        );
        await tester.pump();
        expect(find.text('! NEEDS CATEGORY · Cash'), findsOneWidget);
      });

      testWidgets(
        'recognised words are coloured in place, status stays right',
        (tester) async {
          final s = stateOf(sample);
          await tester.pumpWidget(host(_editor(s), width));
          await tester.pump();
          expect(tester.takeException(), isNull);
          expect(find.text('OK:3'), findsOneWidget);
          expect(find.text('!FIX:2'), findsOneWidget);
          final editorRect = tester.getRect(find.byType(CaptureEditor));
          for (final id in [2, 3, 4, 5]) {
            final field = tester.getRect(find.byKey(ValueKey('field-$id')));
            final status = tester.getRect(find.byKey(ValueKey('status-$id')));
            expect(status.right, lessThanOrEqualTo(editorRect.right));
            expect(field.right, lessThanOrEqualTo(status.left + 0.5));
            expect(field.width, greaterThanOrEqualTo(39));
          }
          expect(coloredWords(tester, 2), ['gopay', 'coffee']);
          expect(coloredWords(tester, 3), ['bca', 'salary']);
          expect(coloredWords(tester, 4), ['bca', 'bank jago']);
          expect(coloredWords(tester, 5), ['cash']);
          expect(find.text('transfer'), findsOneWidget);
          expect(find.text('pick cat'), findsOneWidget);
          expect(find.text('no amount'), findsOneWidget);
          expect(find.text('11 Dec \'26'), findsOneWidget);
          expect(find.text('12 Dec \'26'), findsOneWidget);
        },
      );

      testWidgets('long names wrap inside the text instead of overflowing', (
        tester,
      ) async {
        final s = stateOf([
          const CaptureLine(
            id: 1,
            text:
                'langganan tahunan 1jt'
                ' Bank Central Asia Tabungan Utama Subscription and Memberships',
          ),
          const CaptureLine(
            id: 2,
            text: 'Bank Central Asia Tabungan Utama > bank jago 500k',
          ),
          const CaptureLine(
            id: 3,
            text:
                'hiburan malam minggu ramai sekali 150k'
                ' Bank Central Asia Tabungan Utama entertainment',
          ),
        ]);
        await tester.pumpWidget(host(_editor(s), width, height: 900));
        await tester.pump();
        expect(tester.takeException(), isNull);
        final editorRect = tester.getRect(find.byType(CaptureEditor));
        for (final id in [1, 2, 3]) {
          final field = tester.getRect(find.byKey(ValueKey('field-$id')));
          expect(field.right, lessThanOrEqualTo(editorRect.right));
          expect(field.width, greaterThanOrEqualTo(39));
          expect(
            tester.getRect(find.byKey(ValueKey('status-$id'))).right,
            lessThanOrEqualTo(editorRect.right),
          );
        }
        expect(coloredWords(tester, 1), [
          'Bank Central Asia Tabungan Utama',
          'Subscription and Memberships',
        ]);
        expect(coloredWords(tester, 2), [
          'Bank Central Asia Tabungan Utama',
          'bank jago',
        ]);
      });

      testWidgets('invalid date line shows red caption', (tester) async {
        final s = stateOf([const CaptureLine(id: 1, text: '31/06')]);
        await tester.pumpWidget(host(_editor(s), width));
        await tester.pump();
        expect(find.text('invalid date'), findsOneWidget);
      });

      testWidgets('empty session shows placeholder and hint', (tester) async {
        final s = stateOf([const CaptureLine(id: 1)]);
        await tester.pumpWidget(host(_editor(s), width));
        await tester.pump();
        expect(find.text('kopi 18k gopay'), findsOneWidget);
        expect(find.byKey(const ValueKey('capture-hint')), findsOneWidget);
        expect(find.text('+ gaji 5jt bca'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }

  group('line tile behaviour', () {
    testWidgets('typing reports raw text without the guard', (tester) async {
      final typed = <String>[];
      final s = stateOf([const CaptureLine(id: 1)]);
      await tester.pumpWidget(
        host(_editor(s, onText: (id, t) => typed.add(t)), 390),
      );
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('field-1')),
        '${captureGuard}kopi',
      );
      expect(typed.last, 'kopi');
    });

    testWidgets('clearing an empty line reports backspace', (tester) async {
      var backspaced = 0;
      final s = stateOf([const CaptureLine(id: 1), const CaptureLine(id: 2)]);
      await tester.pumpWidget(
        host(_editor(s, onBackspace: (_) => backspaced++), 390),
      );
      await tester.pump();
      await tester.enterText(find.byKey(const ValueKey('field-2')), '');
      expect(backspaced, 1);
    });

    testWidgets('clearing a line with text only clears the text', (
      tester,
    ) async {
      var backspaced = 0;
      final typed = <String>[];
      final s = stateOf([const CaptureLine(id: 1, text: 'abc')]);
      await tester.pumpWidget(
        host(
          _editor(
            s,
            onBackspace: (_) => backspaced++,
            onText: (id, t) => typed.add(t),
          ),
          390,
        ),
      );
      await tester.pump();
      await tester.enterText(find.byKey(const ValueKey('field-1')), '');
      expect(backspaced, 0);
      expect(typed.last, '');
    });

    testWidgets('submitting reports enter', (tester) async {
      var entered = 0;
      final s = stateOf([const CaptureLine(id: 1, text: 'kopi 18k')]);
      await tester.pumpWidget(host(_editor(s, onEnter: (_) => entered++), 390));
      await tester.pump();
      await tester.showKeyboard(find.byKey(const ValueKey('field-1')));
      await tester.testTextInput.receiveAction(TextInputAction.next);
      expect(entered, 1);
    });

    testWidgets('first line is focused on open', (tester) async {
      final s = stateOf([const CaptureLine(id: 1)]);
      await tester.pumpWidget(host(_editor(s), 390));
      await tester.pump();
      await tester.pump();
      final field = tester.widget<TextField>(
        find.byKey(const ValueKey('field-1')),
      );
      expect(field.focusNode!.hasFocus, isTrue);
    });

    testWidgets(
      'pick cat status asks for the category list, text only focuses',
      (tester) async {
        final picks = <int>[];
        final s = stateOf(sample);
        await tester.pumpWidget(
          host(_editor(s, onPickCategory: picks.add), 390),
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('field-2')));
        expect(picks, isEmpty);
        await tester.tap(find.byKey(const ValueKey('status-5')));
        expect(picks, [5]);
      },
    );
  });
}

Widget _editor(
  CaptureState s, {
  void Function(int, String)? onText,
  ValueChanged<int>? onEnter,
  ValueChanged<int>? onBackspace,
  ValueChanged<int>? onPickCategory,
}) {
  return CaptureEditor(
    state: s,
    registry: CaptureFieldRegistry(),
    onText: onText ?? (_, _) {},
    onPaste: (_, _, _, _) => null,
    onEnter: onEnter ?? (_) {},
    onBackspaceEmpty: onBackspace ?? (_) {},
    onFocused: (_) {},
    onPickCategory: onPickCategory ?? (_) {},
    onScan: () {},
  );
}

void extraKeysTests() {
  for (final width in [390.0, 320.0]) {
    group('extra keys ${width.toInt()}', () {
      testWidgets('two rows, save gold when ready', (tester) async {
        final tokens = <CaptureToken>[];
        var saved = 0;
        var date = 0;
        var tab = 0;
        await tester.pumpWidget(
          host(
            Align(
              alignment: Alignment.bottomCenter,
              child: CaptureExtraKeys(
                readyCount: 3,
                onSave: () => saved++,
                onToken: tokens.add,
                onDate: () => date++,
                onTab: () => tab++,
                onBackspace: () {},
              ),
            ),
            width,
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('SAVE (3)'), findsOneWidget);
        for (final k in ['+', '-', '+date', '>', 'adm', 'k', 'jt', 'TAB']) {
          expect(find.byKey(ValueKey('key-$k')), findsOneWidget);
          expect(
            tester.getSize(find.byKey(ValueKey('key-$k'))).width,
            greaterThanOrEqualTo(30),
          );
        }
        final save = tester.widget<Container>(
          find.descendant(
            of: find.byKey(const ValueKey('key-save')),
            matching: find.byType(Container),
          ),
        );
        expect((save.decoration as BoxDecoration).color, AppColors.primary);

        await tester.tap(find.byKey(const ValueKey('key-save')));
        await tester.tap(find.byKey(const ValueKey('key-+')));
        await tester.tap(find.byKey(const ValueKey('key--')));
        await tester.tap(find.byKey(const ValueKey('key->')));
        await tester.tap(find.byKey(const ValueKey('key-adm')));
        await tester.tap(find.byKey(const ValueKey('key-k')));
        await tester.tap(find.byKey(const ValueKey('key-jt')));
        await tester.tap(find.byKey(const ValueKey('key-+date')));
        await tester.tap(find.byKey(const ValueKey('key-TAB')));
        expect(saved, 1);
        expect(date, 1);
        expect(tab, 1);
        expect(tokens, [
          CaptureToken.plus,
          CaptureToken.minus,
          CaptureToken.arrow,
          CaptureToken.adm,
          CaptureToken.thousand,
          CaptureToken.million,
        ]);
      });

      testWidgets('save is dim and inert with nothing ready', (tester) async {
        var saved = 0;
        await tester.pumpWidget(
          host(
            Align(
              alignment: Alignment.bottomCenter,
              child: CaptureExtraKeys(
                readyCount: 0,
                onSave: () => saved++,
                onToken: (_) {},
                onDate: () {},
                onTab: () {},
                onBackspace: () {},
              ),
            ),
            width,
          ),
        );
        expect(find.text('SAVE (0)'), findsOneWidget);
        final save = tester.widget<Container>(
          find.descendant(
            of: find.byKey(const ValueKey('key-save')),
            matching: find.byType(Container),
          ),
        );
        expect(
          (save.decoration as BoxDecoration).color,
          AppColors.surfaceVariant,
        );
        await tester.tap(find.byKey(const ValueKey('key-save')));
        expect(saved, 0);
      });
    });
  }
}

void popoverTests() {
  group('popover and picker list', () {
    Widget popoverHost({
      required bool open,
      required VoidCallback onClose,
      required Widget child,
    }) {
      final link = LayerLink();
      return host(
        Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 100, left: 30),
            child: Stack(
              children: [
                CompositedTransformTarget(
                  link: link,
                  child: Container(
                    key: const ValueKey('anchor'),
                    width: 80,
                    height: 22,
                    color: Colors.blue,
                  ),
                ),
                CapturePopover(
                  link: link,
                  open: open,
                  onClose: onClose,
                  child: child,
                ),
              ],
            ),
          ),
        ),
        390,
      );
    }

    final items = [
      const CapturePickerItem(id: 3, label: 'Meal', color: Color(0xFFCC7358)),
      const CapturePickerItem(id: 1, label: 'Coffee'),
      const CapturePickerItem(id: 2, label: 'Groceries'),
    ];

    testWidgets('opens below the anchor and lists items in order', (
      tester,
    ) async {
      await tester.pumpWidget(
        popoverHost(
          open: true,
          onClose: () {},
          child: CapturePickerList(
            items: items,
            suggestedId: 3,
            footnote: "Remembered for 'nasi uduk' (-)",
            onPick: (_) {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      final anchor = tester.getRect(find.byKey(const ValueKey('anchor')));
      final list = tester.getRect(find.byType(CapturePickerList));
      expect(list.top, closeTo(anchor.bottom + 4, 0.5));
      expect(list.left, closeTo(anchor.left, 0.5));
      final order = [3, 1, 2];
      final tops = [
        for (final id in order)
          tester.getTopLeft(find.byKey(ValueKey('picker-$id'))).dy,
      ];
      expect(tops, [...tops]..sort());
      expect(find.byKey(const ValueKey('picker-suggested')), findsOneWidget);
      expect(find.text("Remembered for 'nasi uduk' (-)"), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('picking reports the id', (tester) async {
      int? picked;
      await tester.pumpWidget(
        popoverHost(
          open: true,
          onClose: () {},
          child: CapturePickerList(items: items, onPick: (id) => picked = id),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('picker-2')));
      expect(picked, 2);
    });

    testWidgets('tapping outside closes without picking', (tester) async {
      var closed = 0;
      int? picked;
      await tester.pumpWidget(
        popoverHost(
          open: true,
          onClose: () => closed++,
          child: CapturePickerList(items: items, onPick: (id) => picked = id),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.tapAt(const Offset(350, 500));
      expect(closed, 1);
      expect(picked, isNull);
    });

    testWidgets('closed popover shows nothing', (tester) async {
      await tester.pumpWidget(
        popoverHost(
          open: false,
          onClose: () {},
          child: CapturePickerList(items: items, onPick: (_) {}),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(CapturePickerList), findsNothing);
    });

    testWidgets('long labels do not overflow at 320 wide list', (tester) async {
      await tester.pumpWidget(
        popoverHost(
          open: true,
          onClose: () {},
          child: CapturePickerList(
            items: const [
              CapturePickerItem(
                id: 1,
                label: 'Subscription and Memberships and more',
              ),
            ],
            suggestedId: 1,
            onPick: (_) {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(CapturePickerList)).width,
        lessThanOrEqualTo(220),
      );
    });
  });
}

void adminFeeAndPlaceholderTests() {
  List<PreviewRow> rowsOf(CaptureState s) =>
      buildPreviewRows(s.session, accounts: accounts, categories: categories);

  test('admin fee row sits right under its transfer and keeps net', () {
    final s = stateOf([
      const CaptureLine(
        id: 1,
        text:
            'kopi 18k'
            ' gopay coffee',
      ),
      const CaptureLine(
        id: 2,
        text:
            'bca > bank jago '
            '500k adm 2,5k',
      ),
    ]);
    final rows = rowsOf(s);
    expect(rows.map((r) => r.title), [
      'Kopi · 11/12',
      'BCA → Bank Jago · 11/12',
      'Admin fee · 11/12',
    ]);
    expect(rows[2].subtitle, 'Admin Fee · BCA');
    expect(rows[2].amount, '-2.500');
    expect(rows[2].ready, isTrue);
    expect(s.session.net, -18000 - 2500);
    expect(
      captureSubtitle(s.session, hadPartialSave: false),
      '11/12 · 2 LINES',
    );
    expect(s.readyCount, 2);
    expect(s.fixCount, 0);
  });

  test('no admin row without a fee or for an unfinished transfer', () {
    final plain = stateOf([
      const CaptureLine(
        id: 1,
        text:
            'bca > bank jago '
            '500k',
      ),
    ]);
    expect(rowsOf(plain), hasLength(1));
    final unfinished = stateOf([
      const CaptureLine(
        id: 1,
        text:
            'bca '
            '500k adm 2,5k',
      ),
    ]);
    expect(
      rowsOf(unfinished).map((r) => r.title),
      isNot(contains('Admin fee · 11/12')),
    );
  });

  for (final width in [390.0, 320.0]) {
    group('admin fee and placeholder ${width.toInt()}', () {
      testWidgets('preview shows the admin fee row without overflow', (
        tester,
      ) async {
        final s = stateOf([
          const CaptureLine(
            id: 1,
            text:
                'Bank Central Asia Tabungan Utama > bank jago '
                '500k adm 2,5k',
          ),
        ]);
        await tester.pumpWidget(
          host(
            Align(
              alignment: Alignment.topCenter,
              child: CapturePreviewPanel(rows: rowsOf(s), net: s.session.net),
            ),
            width,
          ),
        );
        await tester.pump();
        expect(find.text('Admin fee · 11/12'), findsOneWidget);
        expect(
          find.text('Admin Fee · Bank Central Asia Tabungan Utama'),
          findsOneWidget,
        );
        expect(find.text('-2.500'), findsOneWidget);
        expect(find.text('-2.500 net'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      Future<void> pumpEditor(WidgetTester tester, CaptureState s) async {
        await tester.pumpWidget(host(_editor(s), width));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }

      testWidgets('empty session placeholder', (tester) async {
        await pumpEditor(tester, stateOf([const CaptureLine(id: 1)]));
        expect(find.text('kopi 18k gopay'), findsOneWidget);
      });

      testWidgets('other empty line has no placeholder', (tester) async {
        await pumpEditor(
          tester,
          stateOf([
            const CaptureLine(id: 1, text: 'kopi 18k'),
            const CaptureLine(id: 2),
          ]),
        );
        expect(find.byKey(const ValueKey('placeholder-2')), findsNothing);
        expect(find.byKey(const ValueKey('placeholder-1')), findsNothing);
      });

      testWidgets('placeholder disappears once text exists', (tester) async {
        await pumpEditor(
          tester,
          stateOf([
            const CaptureLine(
              id: 1,
              text:
                  'bca '
                  '5',
            ),
          ]),
        );
        expect(find.byKey(const ValueKey('placeholder-1')), findsNothing);
      });

      testWidgets('adm key is dim and inert unless enabled', (tester) async {
        final tokens = <CaptureToken>[];
        Widget keys(bool enabled) => host(
          Align(
            alignment: Alignment.bottomCenter,
            child: CaptureExtraKeys(
              readyCount: 1,
              admEnabled: enabled,
              onSave: () {},
              onToken: tokens.add,
              onDate: () {},
              onTab: () {},
              onBackspace: () {},
            ),
          ),
          width,
        );
        await tester.pumpWidget(keys(false));
        await tester.tap(find.byKey(const ValueKey('key-adm')));
        expect(tokens, isEmpty);
        final dim = tester.widget<Text>(
          find.descendant(
            of: find.byKey(const ValueKey('key-adm')),
            matching: find.text('adm'),
          ),
        );
        expect(dim.style!.color!.a, lessThan(1));
        await tester.pumpWidget(keys(true));
        await tester.tap(find.byKey(const ValueKey('key-adm')));
        expect(tokens, [CaptureToken.adm]);
        expect(tester.takeException(), isNull);
      });
    });
  }

  for (final width in [390.0, 320.0]) {
    testWidgets('nine utility keys fit on row 2 at ${width.toInt()}', (
      tester,
    ) async {
      var backspaced = 0;
      await tester.pumpWidget(
        host(
          Align(
            alignment: Alignment.bottomCenter,
            child: CaptureExtraKeys(
              readyCount: 2,
              onSave: () {},
              onToken: (_) {},
              onDate: () {},
              onTab: () {},
              onBackspace: () => backspaced++,
            ),
          ),
          width,
        ),
      );
      const labels = [
        '+',
        '-',
        '+date',
        '>',
        'adm',
        'k',
        'jt',
        'TAB',
        'backspace',
      ];
      final bar = tester.getRect(find.byType(CaptureExtraKeys));
      final rects = [
        for (final l in labels) tester.getRect(find.byKey(ValueKey('key-$l'))),
      ];
      for (var i = 0; i < rects.length; i++) {
        expect(rects[i].height, greaterThanOrEqualTo(40));
        expect(rects[i].width, greaterThanOrEqualTo(width == 390 ? 36 : 34));
        expect(rects[i].left, greaterThanOrEqualTo(bar.left));
        expect(rects[i].right, lessThanOrEqualTo(bar.right));
        expect(rects[i].top, rects.first.top);
        if (i > 0) {
          expect(rects[i].left, greaterThanOrEqualTo(rects[i - 1].right));
        }
      }
      expect(rects.last.right, greaterThan(bar.right - 6));
      final save = tester.getRect(find.byKey(const ValueKey('key-save')));
      expect(save.bottom, lessThan(rects.first.top));
      expect(save.width, 104);
      await tester.tap(find.byKey(const ValueKey('key-backspace')));
      expect(backspaced, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'picker buttons share row 1 with a fixed SAVE at ${width.toInt()}',
      (tester) async {
        final picked = <CapturePickKind>[];
        final s = stateOf([
          const CaptureLine(
            id: 1,
            text:
                'langganan tahunan 1jt'
                ' Bank Central Asia Tabungan Utama Subscription and Memberships',
          ),
        ]);
        await tester.pumpWidget(
          host(
            Align(
              alignment: Alignment.bottomCenter,
              child: CaptureExtraKeys(
                readyCount: 1,
                onSave: () {},
                onToken: (_) {},
                onDate: () {},
                onTab: () {},
                onBackspace: () {},
                pickers: CapturePickerButtons(
                  buttons: buildPickerButtons(s, 1),
                  onTapLabel: (m) => picked.add(m.kind),
                  onOpenList: (m) => picked.add(m.kind),
                ),
              ),
            ),
            width,
          ),
        );
        expect(tester.takeException(), isNull);
        final acc = tester.getRect(
          find.byKey(const ValueKey('pick-btn-account')),
        );
        final cat = tester.getRect(
          find.byKey(const ValueKey('pick-btn-category')),
        );
        final save = tester.getRect(find.byKey(const ValueKey('key-save')));
        expect(acc.right, lessThanOrEqualTo(cat.left));
        expect(cat.right, lessThanOrEqualTo(save.left));
        expect(save.width, 104);
        expect(acc.width, greaterThan(40));
        expect(cat.width, greaterThan(40));
        await tester.tap(find.byKey(const ValueKey('pick-btn-account')));
        await tester.tap(find.byKey(const ValueKey('pick-btn-category')));
        expect(picked, [CapturePickKind.account, CapturePickKind.category]);
      },
    );
  }

  group('buildPickerButtons', () {
    test('entry shows account and category values with colors', () {
      final s = stateOf([
        const CaptureLine(
          id: 1,
          text:
              'kopi 18k'
              ' gopay coffee',
        ),
      ]);
      final b = buildPickerButtons(s, 1);
      expect(b.map((e) => e.kind), [
        CapturePickKind.account,
        CapturePickKind.category,
      ]);
      expect(b.map((e) => e.label), ['gopay', 'coffee']);
      expect(b.every((e) => e.enabled && e.color != null), isTrue);
    });

    test('entry without choices shows suggestions, not values', () {
      final s = stateOf([const CaptureLine(id: 1, text: 'kopi 18k')]);
      final b = buildPickerButtons(
        s,
        1,
        suggestions: (accountId: 1, categoryId: 1),
      );
      expect(b[0].label, isNull);
      expect(b[0].hasSuggestion, isTrue);
      expect(b[0].suggestedLabel, 'gopay');
      expect(b[0].suggestedId, 1);
      expect(b[1].hasSuggestion, isTrue);
      expect(b[1].suggestedLabel, 'Coffee');
      expect(b.every((e) => e.enabled), isTrue);
    });

    test('a chosen value hides the suggestion', () {
      final s = stateOf([
        const CaptureLine(
          id: 1,
          text:
              'kopi 18k'
              ' bca coffee',
        ),
      ]);
      final b = buildPickerButtons(
        s,
        1,
        suggestions: (accountId: 1, categoryId: 3),
      );
      expect(b[0].label, 'bca');
      expect(b[0].hasSuggestion, isFalse);
      expect(b[1].label, 'coffee');
      expect(b[1].hasSuggestion, isFalse);
    });

    test('without suggestion the button shows its hint', () {
      final s = stateOf([const CaptureLine(id: 1, text: 'kopi 18k')]);
      final b = buildPickerButtons(s, 1);
      expect(b[0].hasSuggestion, isFalse);
      expect(b[0].label, isNull);
      expect(b[1].hint, 'category');
      expect(b.every((e) => e.enabled), isTrue);
    });

    test('transfer ignores suggestions', () {
      final s = stateOf([const CaptureLine(id: 1, text: 'bca')]);
      final b = buildPickerButtons(
        s,
        1,
        suggestions: (accountId: 1, categoryId: 1),
      );
      expect(b.map((e) => e.kind), [CapturePickKind.from, CapturePickKind.to]);
      expect(b.every((e) => !e.hasSuggestion), isTrue);
    });

    test('transfer shows from and to, no category', () {
      final s = stateOf([
        const CaptureLine(
          id: 1,
          text:
              'bca > bank jago '
              '500k',
        ),
      ]);
      final b = buildPickerButtons(s, 1);
      expect(b.map((e) => e.kind), [CapturePickKind.from, CapturePickKind.to]);
      expect(b.map((e) => e.label), ['bca', 'bank jago']);
    });

    test('transfer without destination shows the to hint', () {
      final s = stateOf([const CaptureLine(id: 1, text: 'bca')]);
      final b = buildPickerButtons(s, 1);
      expect(b[1].label, isNull);
      expect(b[1].hint, 'to');
      expect(b.every((e) => e.enabled), isTrue);
    });

    test('blank line without choices and date lines are disabled', () {
      final blank = stateOf([const CaptureLine(id: 1)]);
      expect(buildPickerButtons(blank, 1).every((e) => !e.enabled), isTrue);
      final date = stateOf([const CaptureLine(id: 1, text: '12/12')]);
      expect(buildPickerButtons(date, 1).every((e) => !e.enabled), isTrue);
    });
  });
}

void wrapTests() {
  const veryLong =
      'makan siang bersama tim kantor di warung padang dekat stasiun lama '
      'sekali sambil membahas rencana kerja bulan depan 85k';

  for (final width in [390.0, 320.0]) {
    group('wrapping ${width.toInt()}', () {
      Future<void> pump(WidgetTester tester, CaptureState s) async {
        await tester.pumpWidget(host(_editor(s), width, height: 900));
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
      }

      testWidgets('long entry wraps with coloured words inside the flow', (
        tester,
      ) async {
        await pump(
          tester,
          stateOf([
            const CaptureLine(
              id: 1,
              text:
                  '$veryLong Bank Central Asia Tabungan Utama '
                  'Subscription and Memberships',
            ),
          ]),
        );
        final editor = tester.getRect(find.byType(CaptureEditor));
        final field = tester.getRect(find.byKey(const ValueKey('field-1')));
        expect(field.height, greaterThan(60));
        expect(field.right, lessThanOrEqualTo(editor.right));
        final status = tester.getRect(find.byKey(const ValueKey('status-1')));
        expect(status.center.dy, lessThan(field.top + 26));
        expect(status.right, lessThanOrEqualTo(editor.right));
        expect(status.left, greaterThanOrEqualTo(field.right - 1));
        expect(coloredWords(tester, 1), [
          'Bank Central Asia Tabungan Utama',
          'Subscription and Memberships',
        ]);
        expect(find.byKey(const ValueKey('text-1-account')), findsNothing);
      });

      testWidgets('short entry stays on one line with its coloured words', (
        tester,
      ) async {
        await pump(
          tester,
          stateOf([const CaptureLine(id: 1, text: 'a 8k gopay coffee')]),
        );
        final field = tester.getRect(find.byKey(const ValueKey('field-1')));
        expect(field.height, lessThan(40));
        expect(coloredWords(tester, 1), ['gopay', 'coffee']);
      });

      testWidgets('transfer words stay in the text when wrapping', (
        tester,
      ) async {
        await pump(
          tester,
          stateOf([
            const CaptureLine(
              id: 1,
              text:
                  'Bank Central Asia Tabungan Utama > bank jago 500k adm 2,5k '
                  'untuk membayar tagihan listrik rumah ibu di kampung halaman',
            ),
          ]),
        );
        final field = tester.getRect(find.byKey(const ValueKey('field-1')));
        final status = tester.getRect(find.byKey(const ValueKey('status-1')));
        expect(field.height, greaterThan(40));
        expect(status.center.dy, lessThan(field.top + 26));
        expect(coloredWords(tester, 1), [
          'Bank Central Asia Tabungan Utama',
          'bank jago',
        ]);
        expect(find.text('transfer'), findsOneWidget);
      });

      testWidgets('date line never wraps', (tester) async {
        await pump(tester, stateOf([const CaptureLine(id: 1, text: '12/12')]));
        final tf = tester.widget<TextField>(
          find.byKey(const ValueKey('field-1')),
        );
        expect(tf.maxLines, 1);
      });

      testWidgets('entry field is multi-line but Return still submits', (
        tester,
      ) async {
        var entered = 0;
        final typed = <String>[];
        final s = stateOf([const CaptureLine(id: 1, text: veryLong)]);
        await tester.pumpWidget(
          host(
            _editor(
              s,
              onEnter: (_) => entered++,
              onText: (_, t) => typed.add(t),
            ),
            width,
            height: 900,
          ),
        );
        await tester.pump();
        final tf = tester.widget<TextField>(
          find.byKey(const ValueKey('field-1')),
        );
        expect(tf.maxLines, isNull);
        expect(tf.keyboardType, TextInputType.text);
        expect(tf.textInputAction, TextInputAction.next);
        await tester.showKeyboard(find.byKey(const ValueKey('field-1')));
        await tester.testTextInput.receiveAction(TextInputAction.next);
        expect(entered, 1);
        await tester.enterText(
          find.byKey(const ValueKey('field-1')),
          '${captureGuard}abc\ndef',
        );
        expect(typed.last, 'abcdef');
      });

      testWidgets('guard stays out of the layout and wrapping lines align', (
        tester,
      ) async {
        await pump(tester, stateOf([const CaptureLine(id: 1, text: veryLong)]));
        final guardless = tester.getRect(find.byKey(const ValueKey('field-1')));
        expect(guardless.left, greaterThanOrEqualTo(0));
        final rich = tester.widget<EditableText>(find.byType(EditableText));
        final span = rich.controller.buildTextSpan(
          context: tester.element(find.byType(EditableText)),
          style: rich.style,
          withComposing: false,
        );
        expect(span.children, hasLength(2));
      });
    });
  }

  for (final width in [390.0, 320.0]) {
    group('split picker buttons ${width.toInt()}', () {
      Widget bar(List<PickerButtonModel> buttons, {List<String>? log}) => host(
        Align(
          alignment: Alignment.bottomCenter,
          child: CaptureExtraKeys(
            readyCount: 1,
            onSave: () {},
            onToken: (_) {},
            onDate: () {},
            onTab: () {},
            onBackspace: () {},
            pickers: CapturePickerButtons(
              buttons: buttons,
              onTapLabel: (m) => log?.add('label-${m.kind.name}'),
              onOpenList: (m) => log?.add('list-${m.kind.name}'),
            ),
          ),
        ),
        width,
      );

      const suggested = [
        PickerButtonModel(
          kind: CapturePickKind.account,
          hint: 'account',
          suggestedId: 5,
          suggestedLabel: 'bank central asia tabungan utama',
        ),
        PickerButtonModel(
          kind: CapturePickKind.category,
          hint: 'category',
          suggestedId: 4,
          suggestedLabel: 'Subscription and Memberships',
        ),
      ];

      testWidgets('long labels ellipsize and arrows keep a 36 tap area', (
        tester,
      ) async {
        await tester.pumpWidget(bar(suggested));
        expect(tester.takeException(), isNull);
        final save = tester.getRect(find.byKey(const ValueKey('key-save')));
        for (final k in ['account', 'category']) {
          final btn = tester.getRect(find.byKey(ValueKey('pick-btn-$k')));
          final arrow = tester.getRect(find.byKey(ValueKey('pick-arrow-$k')));
          final label = tester.getRect(find.byKey(ValueKey('pick-label-$k')));
          expect(arrow.width, greaterThanOrEqualTo(36));
          expect(arrow.height, greaterThanOrEqualTo(40));
          expect(label.width, greaterThan(20));
          expect(label.right, lessThanOrEqualTo(arrow.left + 0.5));
          expect(btn.right, lessThanOrEqualTo(save.left));
        }
        expect(save.width, 104);
      });

      testWidgets('tap label, tap arrow, long press report separately', (
        tester,
      ) async {
        final log = <String>[];
        await tester.pumpWidget(bar(suggested, log: log));
        await tester.tap(find.byKey(const ValueKey('pick-label-category')));
        await tester.tap(find.byKey(const ValueKey('pick-arrow-account')));
        await tester.longPress(
          find.byKey(const ValueKey('pick-label-category')),
        );
        expect(log, ['label-category', 'list-account', 'list-category']);
      });

      testWidgets('suggestion is dashed, a chosen value is solid', (
        tester,
      ) async {
        await tester.pumpWidget(bar(suggested));
        CustomPaint paint(String k) => tester.widget<CustomPaint>(
          find
              .ancestor(
                of: find.byKey(ValueKey('pick-btn-$k')),
                matching: find.byType(CustomPaint),
              )
              .first,
        );
        expect(paint('account').foregroundPainter, isNotNull);
        await tester.pumpWidget(
          bar(const [
            PickerButtonModel(
              kind: CapturePickKind.account,
              hint: 'account',
              label: 'bca',
              suggestedId: 1,
              suggestedLabel: 'gopay',
            ),
            PickerButtonModel(kind: CapturePickKind.category, hint: 'category'),
          ]),
        );
        expect(paint('account').foregroundPainter, isNull);
        expect(find.text('bca'), findsOneWidget);
        expect(find.text('gopay'), findsNothing);
        expect(find.text('category'), findsOneWidget);
      });

      testWidgets('disabled buttons ignore every gesture', (tester) async {
        final log = <String>[];
        await tester.pumpWidget(
          bar(const [
            PickerButtonModel(
              kind: CapturePickKind.account,
              hint: 'account',
              enabled: false,
            ),
            PickerButtonModel(
              kind: CapturePickKind.category,
              hint: 'category',
              enabled: false,
            ),
          ], log: log),
        );
        await tester.tap(find.byKey(const ValueKey('pick-label-account')));
        await tester.tap(find.byKey(const ValueKey('pick-arrow-category')));
        await tester.longPress(
          find.byKey(const ValueKey('pick-label-category')),
        );
        expect(log, isEmpty);
      });
    });
  }
}
