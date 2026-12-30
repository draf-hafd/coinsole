import 'dart:async';

import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/features/auth/presentation/controllers/auth_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/auto_lock_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/pin_controller.dart';
import 'package:coinsole/features/auth/presentation/states/auth_state.dart';
import 'package:coinsole/features/transactions/application/services/history_matcher.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:coinsole/features/transactions/presentation/controllers/payment_import_controller.dart';
import 'package:coinsole/features/transactions/presentation/states/capture_state.dart';
import 'package:coinsole/features/transactions/presentation/states/payment_import_state.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'payment_image_fakes.dart';
import 'payment_image_fixtures.dart';

class _SignedIn extends AuthController {
  @override
  AuthState build() => const AuthSignedIn(null);
}

class _HasPin extends PinController {
  @override
  bool? build() => true;
}

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late FakeGallery gallery;
  late FakeRecognizer recognizer;
  late ProviderSubscription<PaymentImportState> keepAlive;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'auto_lock_option': 'immediately'});
    final prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(id: const Value(1), name: 'Jago'));
    gallery = FakeGallery();
    recognizer = FakeRecognizer();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        nowProvider.overrideWithValue(() => DateTime(2026, 12, 24, 9)),
        authControllerProvider.overrideWith(_SignedIn.new),
        pinControllerProvider.overrideWith(_HasPin.new),
        ...gallery.overrides(recognizer),
      ],
    );
    keepAlive = container.listen(paymentImportControllerProvider, (_, _) {});
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  PaymentImportController ctl() =>
      container.read(paymentImportControllerProvider.notifier);
  PaymentImportState st() => container.read(paymentImportControllerProvider);
  AutoLockController lock() =>
      container.read(autoLockControllerProvider.notifier);

  Future<void> scan(List<String> paths) async {
    gallery.next = paths;
    expect(await ctl().pick(), isTrue);
    await ctl().read(emptyCaptureSession);
  }

  test('dibatalkan: tidak ada gambar yang dibaca', () async {
    expect(await ctl().pick(), isFalse);
    expect(st().total, 0);
    expect(st().images, isNull);
  });

  test('sebagian terbaca; salinan bertahan sampai selesai', () async {
    await scan(['jago_android', 'photo', 'broken']);
    final images = st().images!;
    expect(images[0].result, isA<PaymentRead>());
    expect(images[0].accountId, 1);
    expect(images[1].result, isA<UnreadableImage>());
    expect(images[2].result, isA<UnreadableImage>());
    expect(st().lineCount, 1);
    expect(
      [for (final i in images) i.path],
      ['jago_android', 'photo', 'broken'],
    );
    expect(gallery.discarded, isEmpty);
    final lines = await ctl().compose();
    expect(lines.single.text, '- alfamart mangkan 3.500 Jago');
    expect(lines.single.date, DateTime(2026, 12, 19));
    expect(gallery.discarded, isEmpty);
    ctl().finish(ctl().scanId);
    await pumpEventQueue();
    expect(gallery.discarded, ['jago_android', 'photo', 'broken']);
  });

  test('gambar yang dikeluarkan ikut terhapus di akhir', () async {
    await scan(['jago_android', 'photo']);
    ctl().remove(1);
    ctl().cancel();
    await pumpEventQueue();
    expect(gallery.discarded, ['jago_android', 'photo']);
  });

  test('controller dibuang menghapus salinan', () async {
    await scan(['jago_android', 'photo']);
    keepAlive.close();
    await container.pump();
    await pumpEventQueue();
    expect(gallery.discarded, ['jago_android', 'photo']);
  });

  test(
    'scan baru menghapus salinan lama; sheet lama tidak mengganggunya',
    () async {
      await scan(['jago_android']);
      final old = ctl().scanId;
      gallery.next = ['jago_ios'];
      expect(await ctl().pick(), isTrue);
      expect(gallery.discarded, ['jago_android']);
      ctl().finish(old);
    await pumpEventQueue();
      expect(gallery.discarded, ['jago_android']);
      await ctl().read(emptyCaptureSession);
      expect(st().images!.single.path, 'jago_ios');
    },
  );

  test('Total only, rekening, dan mengeluarkan hasil', () async {
    await scan(['alfamart_android', 'jago_ios']);
    expect(st().lineCount, 3);
    ctl().setTotalOnly(0, true);
    ctl().setAccount(0, 1);
    expect(st().lineCount, 2);
    expect(
      [for (final l in await ctl().compose()) l.text],
      ['- alfamart 21.700 Jago', '- alfamart mangkan 3.500 Jago'],
    );
    ctl().setTotalOnly(0, false);
    expect(st().lineCount, 3);
    ctl().remove(1);
    expect(st().lineCount, 2);
  });

  test('penanda dobel hilang saat gambar kembarannya dikeluarkan', () async {
    await scan(['jago_android', 'jago_ios']);
    expect(st().duplicateIds, {0, 1});
    ctl().remove(0);
    expect(st().duplicateIds, isEmpty);
  });

  test('ditutup saat membaca: sisanya tidak dibaca tetapi dihapus', () async {
    gallery.next = ['jago_android', 'jago_ios', 'photo'];
    final gate = recognizer.gate = Completer<void>();
    await ctl().pick();
    final reading = ctl().read(emptyCaptureSession);
    expect((st().current, st().total), (1, 3));
    ctl().cancel();
    gate.complete();
    await reading;
    await pumpEventQueue();
    expect(recognizer.read, ['jago_android']);
    expect(gallery.discarded, ['jago_android', 'jago_ios', 'photo']);
    expect(st().images, isNull);
  });

  test('layar ditutup saat pemilih terbuka: salinan tetap dihapus', () async {
    gallery
      ..next = ['jago_android']
      ..gate = Completer<void>();
    final picking = ctl().pick();
    keepAlive.close();
    await container.pump();
    gallery.gate!.complete();
    expect(await picking, isFalse);
    expect(gallery.discarded, ['jago_android']);
  });

  test(
    'Immediately tidak mengunci selama memilih, lalu berlaku lagi',
    () async {
      for (final paths in [
        ['jago_android'],
        <String>[],
      ]) {
        gallery
          ..next = paths
          ..gate = Completer<void>();
        final picking = ctl().pick();
        lock().onPaused();
        // Android mengirim hasil sebelum aplikasi kembali `resumed`.
        gallery.gate!.complete();
        await picking;
        lock().onResumed();
        expect(container.read(authControllerProvider), isA<AuthSignedIn>());
      }
      lock().onPaused();
      expect(container.read(authControllerProvider), isA<AuthLocked>());
    },
  );

  test('galat pemilih diteruskan dan auto-lock berlaku lagi', () async {
    gallery.failure = const Failure(message: "Couldn't open the gallery");
    await expectLater(ctl().pick(), throwsA(isA<Failure>()));
    lock().onPaused();
    expect(container.read(authControllerProvider), isA<AuthLocked>());
  });

  group('riwayat', () {
    Future<void> addAccount(int id, String name) => db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(id: Value(id), name: name));
    Future<void> save(String date, double amount, {String type = 'expense'}) =>
        db.into(db.transactions).insert(
          TransactionsCompanion.insert(
            transactionDate: date,
            transactionType: type,
            amount: amount,
          ),
        );
    List<HistoryItem> items([int image = 0]) => st().history[image]!;
    int selected([int image = 0]) =>
        items(image).where((i) => i.selected).length;
    Future<List<String>> texts() async => [
      for (final l in await ctl().compose()) l.text,
    ];
    const topUp = 9;
    const unsigned = 10;

    test('centang dan jenis awal', () async {
      await addAccount(2, 'GoPay');
      await scan(['jago_history_android']);
      expect(st().images!.single.accountId, 1);
      expect(items(), hasLength(11));
      expect(selected(), 10);
      expect(items()[unsigned].selected, isFalse);
      expect(items()[unsigned].kind, ImportKind.income);
      expect(items()[3].kind, ImportKind.income);
      expect(items()[topUp].kind, ImportKind.transfer);
      expect(items().where((i) => i.kind == ImportKind.expense), hasLength(8));
    });

    test('melepas centang, memilih semua, dan mengosongkan', () async {
      await scan(['jago_history_android']);
      ctl().setSelected(0, 0, false);
      expect((selected(), st().lineCount), (9, 9));
      ctl().setAllSelected(0, true);
      expect(st().lineCount, 11);
      ctl().setAllSelected(0, false);
      expect((st().lineCount, st().canAdd), (0, false));
      expect(await texts(), isEmpty);
    });

    test('satu rekening: Top up tetap pengeluaran', () async {
      await scan(['jago_history_android']);
      expect(items()[topUp].kind, ImportKind.expense);
      expect(st().canAdd, isTrue);
    });

    test('transfer tanpa rekening lawan menahan penambahan', () async {
      await addAccount(2, 'GoPay');
      await scan(['jago_history_android']);
      expect(items()[topUp].needsAccount, isTrue);
      expect(st().canAdd, isFalse);

      ctl().setSelected(0, topUp, false);
      expect(st().canAdd, isTrue);

      ctl()
        ..setSelected(0, topUp, true)
        ..setOtherAccount(0, topUp, 2);
      expect(st().canAdd, isTrue);

      // Rekening gambar menjadi sama dengan lawannya: lawannya dikosongkan.
      ctl().setAccount(0, 2);
      expect(items()[topUp].otherAccountId, isNull);
      expect(st().canAdd, isFalse);
    });

    test('arah transfer mengikuti tanda atau label Pemasukan', () async {
      await addAccount(2, 'GoPay');
      await scan(['jago_history_android']);
      ctl().setAllSelected(0, false);
      for (final (row, text) in [
        (topUp, 'Jago > GoPay 300.000'),
        (3, 'GoPay > Jago 45.000'),
        (unsigned, 'GoPay > Jago 175.000'),
      ]) {
        ctl()
          ..setSelected(0, row, true)
          ..setKind(0, row, ImportKind.transfer)
          ..setOtherAccount(0, row, 2);
        expect(await texts(), [text]);
        ctl().setSelected(0, row, false);
      }
    });

    test('susunan baris: terlama dulu, juga dalam satu hari', () async {
      await scan(['jago_history_android']);
      final lines = await ctl().compose();
      expect(lines.map((l) => l.date.day), [
        20, 20, 20, 20, 21, 22, 22, 22, 24, 24, //
      ]);
      expect(lines.map((l) => l.text).take(2), [
        '- fulan contoh saputra 300.000 Jago',
        '- orang karangn 125.000 Jago',
      ]);
      expect(lines[6].text, '+ johnny sampel contoha 45.000 Jago');
      expect(lines.last.text, '- penjahit rumah keliling 7.500 Jago');
    });

    test('sudah tercatat: tidak tercentang, tetapi dapat dicentang', () async {
      await save('2026-12-21', 27000);
      await save('2026-12-22', 45000);
      await scan(['jago_history_android']);
      expect(items()[5].mark, HistoryMark.recorded);
      expect(items()[5].selected, isFalse);
      expect(items()[3].mark, isNull); // arahnya berbeda
      ctl().setSelected(0, 5, true);
      expect(items()[5].selected, isTrue);
      expect(await texts(), contains('- toko rotiku ab - kota 27.000 Jago'));
    });

    test('tumpang tindih: ditandai, pulih bila gambar pertama keluar', () async {
      final lines = loadOcrFixture('jago_history_android');
      recognizer.extra['atas'] = [
        for (final l in lines)
          if (l.centerY < 0.56) l,
      ];
      recognizer.extra['bawah'] = [
        for (final l in lines)
          if (l.centerY > 0.35) l,
      ];
      await scan(['atas', 'bawah']);
      expect(items(), hasLength(5));
      expect(items(1), hasLength(9));
      expect(
        items(1).take(3).map((i) => i.mark).toSet(),
        {HistoryMark.otherImage},
      );
      expect(selected(), 5);
      expect(selected(1), 5);

      ctl().setSelected(1, 0, false);
      ctl().remove(0);
      expect(items(1).every((i) => i.mark == null), isTrue);
      expect(items(1)[0].selected, isFalse); // pilihan pengguna bertahan
      expect(selected(1), 7);
    });

    test('bukti pembayaran yang sama tidak ditandai', () async {
      recognizer.extra['bukti'] = [
        piece('Transaksi Berhasil', 0.3, 0.2),
        piece('Rp27.000', 0.35, 0.3, height: 0.03),
        piece('21 Des 2026', 0.3, 0.4),
      ];
      await scan(['bukti', 'jago_history_android']);
      expect(st().duplicateIds, isEmpty);
      expect(items(1)[5].mark, HistoryMark.otherImage);
    });
  });
}
