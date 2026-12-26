import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_theme.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/features/auth/presentation/controllers/auto_lock_controller.dart';
import 'package:coinsole/features/transactions/data/datasources/transaction_dao.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/controllers/capture_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/capture_screen.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_field_registry.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_header.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_editor.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/import_sheet.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/import_image_view.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'payment_image_fakes.dart';
import 'payment_image_fixtures.dart';

void main() {
  late AppDatabase db;
  late FakeGallery gallery;
  late FakeRecognizer recognizer;
  final today = DateTime(2026, 12, 24);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gallery = FakeGallery();
    recognizer = FakeRecognizer();
    await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: const Value(1),
            name: 'Snack',
            type: 'expense',
          ),
        );
    for (final (id, name) in [(1, 'BCA'), (2, 'Jago')]) {
      await db
          .into(db.accounts)
          .insert(AccountsCompanion.insert(id: Value(id), name: name));
    }
  });
  tearDown(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 2; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> open(
    WidgetTester tester, {
    double width = 390,
    bool startScan = false,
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
                    builder: (_) =>
                        CaptureScreen(startDate: today, startScan: startScan),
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
  }

  Finder key(String k) => find.byKey(ValueKey(k));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> scan(WidgetTester tester, List<String> images) async {
    gallery.next = images;
    await tap(tester, key('scan-receipt'));
  }

  List<String> lines(WidgetTester tester) => [
    for (final f in tester.widgetList<TextField>(
      find.descendant(
        of: find.byType(CaptureScreen),
        matching: find.byType(TextField),
      ),
    ))
      f.controller!.text.replaceFirst(captureGuard, ''),
  ];

  AppButton addButton(WidgetTester tester) =>
      tester.widget<AppButton>(key('import-add'));

  testWidgets('dari ketukan sampai baris masuk sesi', (tester) async {
    await open(tester);
    await scan(tester, ['alfamart_android', 'jago_android']);

    expect(find.text('Alfamart'), findsOneWidget);
    expect(find.text('Bank Jago'), findsOneWidget);
    expect(find.text('sedaap aymbwg5s'), findsOneWidget);
    expect(find.text('Rp 15.500'), findsOneWidget);
    expect(find.text('tebs cool 330ml'), findsOneWidget);
    expect(find.text('alfamart mangkan'), findsOneWidget);
    expect(find.text('23 Dec 2026'), findsOneWidget);
    expect(find.text('19 Dec 2026'), findsOneWidget);
    expect(find.text('Possible duplicate'), findsNothing);
    expect(addButton(tester).label, 'Add 3 lines');

    await tap(tester, key('import-add'));
    expect(find.byType(ImportSheet), findsNothing);
    expect(lines(tester), [
      '19/12/2026',
      '- alfamart mangkan 3.500 Jago',
      '23/12/2026',
      '- sedaap aymbwg5s 15.500',
      '- tebs cool 330ml 6.200',
    ]);

    await tap(tester, key('capture-close'));
    expect(find.text('Close without saving?'), findsOneWidget);
  });

  testWidgets('mengeluarkan hasil dan menutup sheet', (tester) async {
    await open(tester);
    await tester.enterText(key('field-1'), '${captureGuard}kopi 18k bca');
    await settle(tester);
    await scan(tester, ['alfamart_android', 'jago_android']);
    await tap(tester, key('import-remove-1'));
    expect(find.text('Bank Jago'), findsNothing);
    expect(addButton(tester).label, 'Add 2 lines');

    await tap(tester, key('sheet-close'));
    expect(find.byType(ImportSheet), findsNothing);
    expect(lines(tester), ['kopi 18k bca']);
  });

  testWidgets('pemilihan dibatalkan: sesi tidak berubah, tanpa pesan', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(key('field-1'), '${captureGuard}kopi 18k bca');
    await settle(tester);
    await scan(tester, const []);
    expect(gallery.opened, 1);
    expect(find.byType(ImportSheet), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(lines(tester), ['kopi 18k bca']);
  });

  testWidgets('dua ketukan cepat hanya membuka satu pemilih', (tester) async {
    await open(tester);
    gallery
      ..next = ['jago_android']
      ..gate = Completer<void>();
    await tester.tap(key('scan-receipt'));
    await tester.tap(key('scan-receipt'));
    await tester.pump();
    expect(gallery.opened, 1);
    gallery.gate!.complete();
    await settle(tester);
    expect(find.byType(ImportSheet), findsOneWidget);

    await tap(tester, key('sheet-close'));
    gallery.gate = null;
    await scan(tester, ['jago_android']);
    expect(gallery.opened, 2);
  });

  testWidgets('ditutup saat masih membaca: salinan terhapus, sesi kosong', (
    tester,
  ) async {
    await open(tester);
    final gate = recognizer.gate = Completer<void>();
    await scan(tester, ['jago_android', 'alfamart_android', 'photo']);
    expect(find.text('Reading 1 of 3...'), findsOneWidget);
    await tap(tester, key('sheet-close'));
    gate.complete();
    await settle(tester);
    expect(recognizer.read, ['jago_android']);
    expect(gallery.discarded, ['jago_android', 'alfamart_android', 'photo']);
    expect(find.byType(ImportSheet), findsNothing);
    expect(lines(tester), ['']);
  });

  testWidgets('rekening: Jago terisi, struk tidak ditebak', (tester) async {
    // Rekening terakhir dipakai adalah BCA; tidak boleh menjadi isian awal.
    await TransactionDao(db).create(
      const TransactionModel(
        id: 0,
        transactionDate: '2026-12-01',
        transactionType: 'expense',
        amount: 1,
        accountId: 1,
      ),
    );
    await open(tester);
    await scan(tester, ['alfamart_android', 'jago_android']);
    Finder inRow(String row, String text) =>
        find.descendant(of: key(row), matching: find.text(text));
    expect(inRow('import-account-0', 'Choose account'), findsOneWidget);
    expect(inRow('import-account-1', 'Jago'), findsOneWidget);

    await tap(tester, key('import-account-0'));
    await tap(tester, key('picker-2'));
    await tap(tester, key('import-account-1'));
    await tap(tester, key('picker-1'));
    expect(inRow('import-account-0', 'Jago'), findsOneWidget);
    expect(inRow('import-account-1', 'BCA'), findsOneWidget);
    await tap(tester, key('import-add'));
    expect(lines(tester), [
      '19/12/2026',
      '- alfamart mangkan 3.500 BCA',
      '23/12/2026',
      '- sedaap aymbwg5s 15.500 Jago',
      '- tebs cool 330ml 6.200 Jago',
    ]);
  });

  testWidgets('tanpa rekening: baris berstatus needs account', (tester) async {
    await open(tester);
    await scan(tester, ['alfamart_android']);
    await tap(tester, key('import-add'));
    expect(find.text('needs account'), findsWidgets);
  });

  testWidgets('Total only dapat dinyalakan dan dibatalkan', (tester) async {
    await open(tester);
    await scan(tester, ['alfamart_ios']);
    await tap(tester, key('import-total-0'));
    expect(find.text('Rp 21.700'), findsOneWidget);
    expect(find.text('sedaap aymbwg5s'), findsNothing);
    expect(addButton(tester).label, 'Add 1 line');
    await tap(tester, key('import-total-0'));
    expect(addButton(tester).label, 'Add 2 lines');
    await tap(tester, key('import-total-0'));
    await tap(tester, key('import-add'));
    expect(lines(tester), ['23/12/2026', '- alfamart 21.700']);
  });

  testWidgets('peringatan tampil tanpa menghalangi penambahan', (tester) async {
    recognizer.extra['mismatch'] = [
      for (final l in loadOcrFixture('alfamart_ios'))
        l.text == '15,500' ? piece('18,500', l.left, l.top) : l,
    ];
    recognizer.extra['noTotal'] = [
      for (final l in loadOcrFixture('alfamart_ios'))
        if (!l.text.startsWith('Total') && !l.text.startsWith('Tgl')) l,
    ];
    recognizer.extra['bare'] = [
      piece('Transaksi Berhasil', 0.3, 0.2),
      piece('Rp25.000', 0.35, 0.3, height: 0.03),
    ];
    await open(tester);
    await scan(tester, ['mismatch', 'noTotal', 'bare']);
    expect(find.text('Items 24.700 ≠ total 21.700'), findsOneWidget);
    expect(key('import-total-0'), findsOneWidget);
    expect(find.text('Total not found'), findsOneWidget);
    expect(key('import-total-1'), findsNothing);
    expect(find.text('Merchant not found'), findsOneWidget);
    expect(find.text('No description'), findsOneWidget);
    expect(find.text('Date not found, using today'), findsNWidgets(2));
    await tap(tester, key('import-add'));
    expect(lines(tester), [
      '23/12/2026',
      '- sedaap aymbwg5s 18.500',
      '- tebs cool 330ml 6.200',
      '24/12/2026',
      '- sedaap aymbwg5s 15.500',
      '- tebs cool 330ml 6.200',
      '- 25.000',
    ]);
  });

  testWidgets('kemungkinan dobel ditandai dan tetap dapat ditambahkan', (
    tester,
  ) async {
    await TransactionDao(db).create(
      const TransactionModel(
        id: 0,
        transactionDate: '2026-12-19',
        transactionType: 'expense',
        amount: 3500,
      ),
    );
    await open(tester);
    await scan(tester, ['jago_android']);
    expect(find.text('Possible duplicate'), findsOneWidget);
    await tap(tester, key('import-add'));
    expect(lines(tester).last, '- alfamart mangkan 3.500 Jago');

    // Sekarang dobel karena sudah ada di sesi, bukan hanya di basis data.
    await scan(tester, ['jago_ios']);
    expect(find.text('Possible duplicate'), findsOneWidget);
  });

  testWidgets('gambar yang tidak dapat dipakai', (tester) async {
    recognizer.extra['pending'] = [
      piece('Transaksi sedang diproses', 0.3, 0.2),
      piece('Rp25.000', 0.35, 0.3, height: 0.03),
    ];
    await open(tester);
    await scan(tester, ['photo', 'pending']);
    expect(find.text("Couldn't read this image"), findsOneWidget);
    expect(find.text('Payment not completed'), findsOneWidget);
    expect(find.text('Rp 25.000'), findsNothing);
    expect(addButton(tester).label, 'Add 0 lines');
    expect(addButton(tester).onPressed, isNull);
    await tap(tester, key('sheet-close'));

    await scan(tester, ['photo', 'jago_android']);
    expect(find.text("Couldn't read this image"), findsOneWidget);
    expect(addButton(tester).label, 'Add 1 line');
  });

  testWidgets('galeri gagal dibuka: pesan galat', (tester) async {
    gallery.failure = const Failure(message: "Couldn't open the gallery");
    await open(tester);
    await scan(tester, const []);
    expect(find.text("Couldn't open the gallery"), findsOneWidget);
  });

  testWidgets('startScan membuka pemilih; batal lalu tutup tanpa dialog', (
    tester,
  ) async {
    await open(tester, startScan: true);
    expect(gallery.opened, 1);
    expect(lines(tester), ['']);
    await tap(tester, key('capture-close'));
    expect(find.text('Close without saving?'), findsNothing);
    expect(find.byType(CaptureScreen), findsNothing);
  });

  group('baris scan di kartu input', () {
    for (final width in [390.0, 320.0]) {
      testWidgets('tombol utuh, header bersih, lebar ${width.toInt()}', (
        tester,
      ) async {
        await open(tester, width: width);
        expect(tester.takeException(), isNull);
        final card = tester.getRect(find.byType(CaptureEditor));
        final button = tester.getRect(key('scan-receipt'));
        expect(button.height, greaterThanOrEqualTo(44));
        expect(button.width, greaterThanOrEqualTo(44));
        expect(button.right, lessThan(card.right));
        expect(find.bySemanticsLabel('Scan receipt'), findsOneWidget);
        final box = tester.widget<Container>(
          find.descendant(
            of: key('scan-receipt'),
            matching: find.byType(Container),
          ),
        );
        final decoration = box.decoration! as BoxDecoration;
        expect(decoration.color, AppColors.primary);
        expect(decoration.border, isNull);
        expect(decoration.boxShadow, isNull);
        final label = tester.getRect(find.text('Offline OCR · max 10 imgs'));
        expect(label.left, greaterThan(card.left));
        expect(label.right, lessThan(button.left));
        expect(
          find.descendant(
            of: find.byType(CaptureHeader),
            matching: key('scan-receipt'),
          ),
          findsNothing,
        );
      });
    }

    testWidgets('tidak ikut bergulir dan tampil di atas keyboard', (
      tester,
    ) async {
      await open(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(CaptureScreen)),
      );
      container
          .read(captureControllerProvider(today).notifier)
          .paste(1, '', List.filled(30, 'kopi 18k bca').join('\n'), '');
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await settle(tester);
      final before = tester.getRect(key('scan-receipt'));
      expect(before.bottom, lessThanOrEqualTo(844 - 300));

      final list = find.descendant(
        of: find.byType(CaptureEditor),
        matching: find.byType(SingleChildScrollView),
      );
      final first = tester.getTopLeft(key('line-1')).dy;
      await tester.drag(list, const Offset(0, 200));
      await settle(tester);
      expect(tester.getTopLeft(key('line-1')).dy, isNot(first));
      expect(tester.getRect(key('scan-receipt')), before);
    });
  });

  group('salinan sementara', () {
    const images = ['jago_android', 'photo'];
    Future<void> openSheet(WidgetTester tester) async {
      await open(tester);
      await scan(tester, images);
      expect(find.byType(ImportSheet), findsOneWidget);
      expect(gallery.discarded, isEmpty);
    }

    for (final (name, button) in [
      ('ditambahkan', 'import-add'),
      ('ditutup', 'sheet-close'),
    ]) {
      testWidgets('$name: dihapus setelah animasi tutup selesai', (
        tester,
      ) async {
        await openSheet(tester);
        await tester.runAsync(() async {
          await tester.tap(key(button));
          await Future<void>.delayed(const Duration(milliseconds: 60));
        });
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(ImportSheet), findsOneWidget);
        expect(gallery.discarded, isEmpty);
        await settle(tester);
        expect(find.byType(ImportSheet), findsNothing);
        expect(gallery.discarded, images);
      });
    }

    testWidgets('back sistem', (tester) async {
      await openSheet(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(ImportSheet), findsNothing);
      expect(gallery.discarded, images);
    });

    testWidgets('layar capture ditutup bersama sheet', (tester) async {
      await openSheet(tester);
      Navigator.of(
        tester.element(find.byType(CaptureScreen)),
      ).popUntil((route) => route.isFirst);
      await settle(tester);
      expect(find.byType(CaptureScreen), findsNothing);
      expect(gallery.discarded, images);
    });

    testWidgets('scan baru saat sheet lama masih menutup', (tester) async {
      await openSheet(tester);
      gallery.next = ['jago_ios'];
      await tester.tap(key('sheet-close'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(key('scan-receipt'));
      await settle(tester);
      expect(gallery.opened, 2);
      expect(gallery.discarded, images);
      expect(find.text('Bank Jago'), findsOneWidget);
    });
  });

  group('melihat gambar asli', () {
    late Directory dir;
    late String real;

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('import_image_view');
      addTearDown(() => dir.deleteSync(recursive: true));
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawPaint(Paint()..color = const Color(0xFFFFFFFF));
      final image = await recorder.endRecording().toImage(300, 900);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      real = (File(
        '${dir.path}/struk.png',
      )..writeAsBytesSync(png!.buffer.asUint8List())).path;
      recognizer.extra[real] = loadOcrFixture('alfamart_android');
    });

    /// Membaca dan mendekode berkas butuh beberapa putaran event loop asli.
    Future<void> loadImages(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await settle(tester);
      }
    }

    RawImage rawIn(WidgetTester tester, Finder parent) =>
        tester.widget<RawImage>(
          find.descendant(of: parent, matching: find.byType(RawImage)),
        );

    testWidgets('diperbesar lalu ditutup: pilihan tidak berubah', (
      tester,
    ) async {
      await open(tester);
      await scan(tester, [real]);
      await tap(tester, key('import-account-0'));
      await tap(tester, key('picker-2'));
      await tap(tester, key('import-total-0'));

      await loadImages(tester);
      // Didekode sesuai ukuran tampil, bukan 300 piksel penuh.
      expect(rawIn(tester, key('import-thumb-0')).image!.width, 44);
      expect(find.bySemanticsLabel('View image'), findsOneWidget);
      final size = tester.getSize(key('import-thumb-0'));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));

      await tap(tester, key('import-thumb-0'));
      final viewer = find.byType(ImportImageViewer);
      expect(viewer, findsOneWidget);
      await loadImages(tester);
      expect(rawIn(tester, viewer).image!.width, 300);
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      expect(tester.getSize(key('import-viewer-close')), const Size(44, 44));

      final center = tester.getCenter(viewer);
      final a = await tester.startGesture(center - const Offset(20, 0));
      final b = await tester.startGesture(center + const Offset(20, 0));
      await a.moveBy(const Offset(-60, 0));
      await b.moveBy(const Offset(60, 0));
      await tester.pump();
      await a.up();
      await b.up();
      await tester.pumpAndSettle();
      final before = tester.getRect(
        find.descendant(of: viewer, matching: find.byType(RawImage)),
      );
      expect(before.width, greaterThan(390));

      await tap(tester, key('import-viewer-close'));
      expect(viewer, findsNothing);
      expect(gallery.discarded, isEmpty);
      expect(
        find.descendant(
          of: key('import-account-0'),
          matching: find.text('Jago'),
        ),
        findsOneWidget,
      );
      expect(find.text('Rp 21.700'), findsOneWidget);
      expect(addButton(tester).label, 'Add 1 line');
    });

    testWidgets('kartu gagal juga menampilkan gambarnya', (tester) async {
      recognizer.extra[real] = const [];
      await open(tester);
      await scan(tester, ['jago_android', real, 'alfamart_android']);
      final card = key('import-image-1');
      expect(
        find.descendant(
          of: card,
          matching: find.text("Couldn't read this image"),
        ),
        findsOneWidget,
      );
      await loadImages(tester);
      expect(rawIn(tester, card).image, isNotNull);
    });

    testWidgets('berkas tidak dapat ditampilkan: kotak pengganti', (
      tester,
    ) async {
      await open(tester);
      await scan(tester, ['jago_android']);
      expect(
        find.descendant(
          of: key('import-thumb-0'),
          matching: find.byIcon(Pixel.image),
        ),
        findsOneWidget,
      );
      await tap(tester, key('import-add'));
      expect(lines(tester).last, '- alfamart mangkan 3.500 Jago');
    });

    testWidgets('lebar 320 tanpa overflow', (tester) async {
      await open(tester, width: 320);
      await scan(tester, [real, 'photo']);
      expect(tester.takeException(), isNull);
      await tap(tester, key('import-thumb-0'));
      await loadImages(tester);
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(key('import-viewer-close')).left,
        greaterThanOrEqualTo(0),
      );
    });
  });

  testWidgets('lebar 320 tanpa overflow', (tester) async {
    recognizer.extra['long'] = [
      piece('Transaksi Berhasil', 0.3, 0.2),
      piece('Rp125.000.000', 0.35, 0.3, height: 0.03),
      piece('Penerima: ${'PT SUMBER ALFARIA TRIJAYA ' * 4}', 0.1, 0.4),
    ];
    await open(tester, width: 320);
    await scan(tester, ['alfamart_android', 'long', 'photo']);
    expect(tester.takeException(), isNull);
    await tap(tester, key('import-add'));
    expect(tester.takeException(), isNull);
    final button = tester.getRect(key('scan-receipt'));
    expect(button.height, greaterThanOrEqualTo(44));
    expect(button.right, lessThanOrEqualTo(320));
  });
}
