import 'dart:ui' show CheckedState;

import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_theme.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_segmented_filter.dart';
import 'package:coinsole/features/auth/presentation/controllers/auto_lock_controller.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:coinsole/features/transactions/presentation/screens/capture_screen.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_field_registry.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/import_history_rows.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/import_sheet.dart';
import 'package:drift/drift.dart' show ComparableExpr, Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'payment_image_fakes.dart';
import 'payment_image_fixtures.dart';

void main() {
  late AppDatabase db;
  late FakeGallery gallery;
  late FakeRecognizer recognizer;
  final today = DateTime(2026, 12, 26);
  const history = 'jago_history_android';

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gallery = FakeGallery();
    recognizer = FakeRecognizer();
    for (final (id, name, type) in [
      (1, 'Snack', 'expense'),
      (2, 'Gift', 'income'),
    ]) {
      await db.into(db.categories).insert(
        CategoriesCompanion.insert(id: Value(id), name: name, type: type),
      );
    }
    for (final (id, name) in [(1, 'Jago'), (2, 'GoPay'), (3, 'Tabungan')]) {
      await db
          .into(db.accounts)
          .insert(AccountsCompanion.insert(id: Value(id), name: name));
    }
  });
  tearDown(() => db.close());

  Future<void> save(
    String date,
    String type,
    double amount,
    String description, [
    int? categoryId,
  ]) => db.into(db.transactions).insert(
    TransactionsCompanion.insert(
      transactionDate: date,
      transactionType: type,
      amount: amount,
      description: Value(description),
      categoryId: Value(categoryId),
      accountId: const Value(1),
    ),
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 2; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();
    }
  }

  Finder key(String k) => find.byKey(ValueKey(k));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> scan(
    WidgetTester tester,
    List<String> images, {
    double width = 390,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          nowProvider.overrideWithValue(() => today),
          ...gallery.overrides(recognizer),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CaptureScreen(startDate: today),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
    gallery.next = images;
    await tap(tester, key('scan-receipt'));
  }

  AppButton addButton(WidgetTester tester) =>
      tester.widget<AppButton>(key('import-add'));

  Finder inRow(int row, String text) => find.descendant(
    of: key('import-row-0-$row'),
    matching: find.textContaining(text, findRichText: true),
  );

  testWidgets('kartu: jumlah, centang, nominal, dan jenis', (tester) async {
    await scan(tester, [history]);
    expect(find.text('Bank Jago history'), findsOneWidget);
    expect(find.text('11 found · 10 selected'), findsOneWidget);
    expect(inRow(0, '24 Dec · Expense'), findsOneWidget);
    expect(inRow(0, '-7.500'), findsOneWidget);
    expect(inRow(3, '22 Dec · Income'), findsOneWidget);
    final income = tester.widget<Text>(find.text('+45.000'));
    expect(income.style!.color, AppColors.income);
    expect(inRow(9, 'Transfer · Choose account'), findsOneWidget);
    expect(inRow(10, '20 Dec · Check type'), findsOneWidget);
    expect(find.text('Possible duplicate'), findsNothing);

    // Transfer tanpa rekening menahan tombol utama.
    expect(addButton(tester).label, 'Add 10 lines');
    expect(addButton(tester).onPressed, isNull);
    await tap(tester, key('import-check-0-9'));
    expect(addButton(tester).label, 'Add 9 lines');
    expect(addButton(tester).onPressed, isNotNull);

    await tap(tester, find.text('Select all'));
    expect(find.text('11 found · 11 selected'), findsOneWidget);
    await tap(tester, find.text('Clear all'));
    expect(find.text('11 found · 0 selected'), findsOneWidget);
    expect(addButton(tester).onPressed, isNull);
  });

  testWidgets('nominal tanpa tanda: tanpa arah sampai diputuskan', (
    tester,
  ) async {
    await scan(tester, [history]);
    Color? amountColor(String text) =>
        tester.widget<Text>(find.text(text)).style!.color;
    void undecided() {
      expect(inRow(10, '20 Dec · Check type'), findsOneWidget);
      expect(find.text('175.000'), findsOneWidget);
      expect(amountColor('175.000'), isNot(AppColors.income));
    }

    undecided();
    await tap(tester, key('import-check-0-10'));
    expect(inRow(10, '20 Dec · Income'), findsOneWidget);
    expect(amountColor('+175.000'), AppColors.income);
    await tap(tester, key('import-check-0-10'));
    undecided();

    // Memilih jenis, walau sama dengan jenis awalnya, sudah merupakan keputusan.
    await tap(tester, key('import-row-0-10'));
    expect(
      find.descendant(
        of: find.byType(ImportRowSheet),
        matching: find.text('175.000'),
      ),
      findsOneWidget,
    );
    await tap(tester, find.text('Expense'));
    expect(inRow(10, '20 Dec · Expense'), findsOneWidget);
    expect(find.text('-175.000'), findsOneWidget);
  });

  testWidgets('tanpa tanda dan sudah tercatat: cukup tanda tercatat', (
    tester,
  ) async {
    await save('2026-12-20', 'income', 175000, 'x');
    await scan(tester, [history]);
    expect(inRow(10, '20 Dec · Already recorded'), findsOneWidget);
    expect(inRow(10, 'Check type'), findsNothing);
    expect(find.text('175.000'), findsOneWidget);
  });

  testWidgets('Edit row mengganti jenis dan rekening lawan', (tester) async {
    await scan(tester, [history]);
    await tap(tester, key('import-row-0-9'));
    expect(find.text('Edit row'), findsOneWidget);
    expect(find.text('To account'), findsOneWidget);
    expect(key('picker-1'), findsNothing); // rekening gambar
    await tap(tester, key('picker-2'));
    expect(find.byType(ImportRowSheet), findsNothing);
    expect(inRow(9, '20 Dec · Transfer · GoPay'), findsOneWidget);
    expect(addButton(tester).onPressed, isNotNull);

    await tap(tester, key('import-row-0-3'));
    await tap(tester, find.text('Transfer'));
    expect(find.text('From account'), findsOneWidget);
    await tap(tester, key('picker-3'));
    expect(inRow(3, 'Transfer · Tabungan'), findsOneWidget);
    expect(inRow(3, '+45.000'), findsOneWidget);

    await tap(tester, key('import-row-0-0'));
    await tap(tester, find.text('Income'));
    expect(find.byType(ImportRowSheet), findsNothing);
    expect(inRow(0, '24 Dec · Income'), findsOneWidget);
    expect(inRow(0, '+7.500'), findsOneWidget);
  });

  testWidgets('satu rekening aktif: transfer tidak ditawarkan', (tester) async {
    await (db.update(db.accounts)..where((a) => a.id.isBiggerThanValue(1)))
        .write(const AccountsCompanion(isArchived: Value(true)));
    await scan(tester, [history]);
    expect(inRow(9, '20 Dec · Expense'), findsOneWidget);
    await tap(tester, key('import-row-0-9'));
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('Transfer'), findsNothing);
  });

  testWidgets('sudah tercatat dan terpotong ditandai', (tester) async {
    await save('2026-12-21', 'expense', 27000, 'roti');
    recognizer.extra['cut'] = [
      for (final l in loadOcrFixture(history))
        if (l.centerY < 0.97) l,
    ];
    await scan(tester, ['cut']);
    expect(find.text('10 found · 9 selected'), findsOneWidget);
    expect(inRow(5, '21 Dec · Already recorded'), findsOneWidget);
    expect(find.text('Some rows were cut off'), findsOneWidget);
    await tap(tester, key('import-check-0-5'));
    expect(find.text('10 found · 10 selected'), findsOneWidget);
  });

  testWidgets('alur penuh: pengeluaran, pemasukan, dan transfer tersimpan', (
    tester,
  ) async {
    for (final name in [
      'penjahit rumah keliling',
      'kedais jamur crisp abc',
      'toko rotiku ab - kota',
    ]) {
      await save('2026-11-01', 'expense', 1, name, 1);
    }
    await save('2026-11-01', 'income', 1, 'johnny sampel contoha', 2);
    await scan(tester, [history]);
    await tap(tester, find.text('Select all'));
    await tap(tester, find.text('Clear all'));
    for (final row in [0, 1, 2, 3, 5, 9]) {
      await tap(tester, key('import-check-0-$row'));
    }
    await tap(tester, key('import-row-0-9'));
    await tap(tester, key('picker-2'));
    expect(gallery.discarded, isEmpty);
    await tap(tester, key('import-add'));

    expect(find.byType(ImportSheet), findsNothing);
    expect(gallery.discarded, [history]);
    expect([
      for (final f in tester.widgetList<TextField>(
        find.descendant(
          of: find.byType(CaptureScreen),
          matching: find.byType(TextField),
        ),
      ))
        f.controller!.text.replaceFirst(captureGuard, ''),
    ], [
      '20/12/2026',
      'Jago > GoPay 300.000',
      '21/12/2026',
      '- toko rotiku ab - kota 27.000 Jago Snack',
      '22/12/2026',
      '+ johnny sampel contoha 45.000 Jago Gift',
      '- kedais jamur crisp abc 9.000 Jago Snack',
      '24/12/2026',
      '- penjahit rumah keliling 36.000 Jago Snack',
      '- penjahit rumah keliling 7.500 Jago Snack',
    ]);

    await tap(tester, find.text('SAVE (6)'));
    final saved =
        await (db.select(db.transactions)
              ..where((t) => t.transactionDate.isBiggerThanValue('2026-12-01')))
            .get();
    expect(
      {
        for (final t in saved)
          (
            t.transactionDate,
            t.transactionType,
            t.amount,
            t.accountId,
            t.toAccountId,
          ),
      },
      {
        ('2026-12-20', 'transfer', 300000.0, 1, 2),
        ('2026-12-21', 'expense', 27000.0, 1, null),
        ('2026-12-22', 'income', 45000.0, 1, null),
        ('2026-12-22', 'expense', 9000.0, 1, null),
        ('2026-12-24', 'expense', 36000.0, 1, null),
        ('2026-12-24', 'expense', 7500.0, 1, null),
      },
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  for (final width in [390.0, 320.0]) {
    testWidgets('area ketuk dan tata letak, lebar ${width.toInt()}', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await save('2026-12-20', 'transfer', 300000, 'x');
      await scan(tester, [history], width: width);
      expect(tester.takeException(), isNull);
      for (var row = 0; row < 11; row++) {
        final check = key('import-check-0-$row');
        await tester.ensureVisible(check);
        await tester.pumpAndSettle();
        final box = tester.getSize(check);
        expect(box.width, greaterThanOrEqualTo(44));
        expect(box.height, greaterThanOrEqualTo(44));
        final body = tester.getRect(key('import-row-0-$row'));
        expect(body.height, greaterThanOrEqualTo(44));
        expect(body.left, greaterThanOrEqualTo(tester.getRect(check).right));
        expect(body.right, lessThanOrEqualTo(width));
      }
      expect(
        tester.getSize(key('import-all-0')).height,
        greaterThanOrEqualTo(44),
      );
      CheckedState checked(String name) => tester
          .getSemantics(find.bySemanticsLabel('Select $name'))
          .getSemanticsData()
          .flagsCollection
          .isChecked;
      expect(checked('hartanto santoso'), CheckedState.isTrue);
      expect(checked('pencairan dana buat mitra'), CheckedState.isFalse);

      await tap(tester, key('import-row-0-9'));
      expect(tester.takeException(), isNull);
      Finder inSheet(Finder f) =>
          find.descendant(of: find.byType(ImportRowSheet), matching: f);
      for (final f in [
        find.text('fulan contoh saputra'),
        find.byType(AppSegmentedFilter<ImportKind>),
        find.text('To account'),
      ]) {
        expect(tester.getRect(inSheet(f)).left, 16);
      }
      expect(tester.getRect(inSheet(find.text('-300.000'))).right, width - 16);
      expect(tester.getRect(key('picker-3')).bottom, lessThanOrEqualTo(828));
      handle.dispose();
    });
  }
}
