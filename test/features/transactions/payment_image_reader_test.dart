import 'package:coinsole/features/transactions/application/services/payment_image_reader.dart';
import 'package:coinsole/features/transactions/application/services/receipt_rows.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:flutter_test/flutter_test.dart';

import 'payment_image_fixtures.dart';

void main() {
  final today = DateTime(2026, 12, 24);
  ImageReadResult read(List<RecognizedLine> lines) =>
      readPaymentImage(lines, today: today);

  List<(String, double)> itemsOf(ImageReadResult r) => [
    for (final i in (r as ReceiptRead).items) (i.description, i.amount),
  ];

  /// Struk minimal: baris item berupa daftar (teks, posisi kiri).
  List<RecognizedLine> receipt(
    List<List<(String, double)>> items, {
    bool totalRow = true,
    String total = '21,700',
  }) {
    return [
      piece('Alfamart', 0.39, 0.15),
      for (final (i, row) in items.indexed)
        for (final (text, left) in row) piece(text, left, 0.30 + i * 0.02),
      if (totalRow) ...[
        piece('Total Item', 0.08, 0.60),
        piece('2', 0.67, 0.60),
        piece(total, 0.85, 0.60),
      ],
      piece('QRIS CPM BCA', 0.08, 0.62),
      piece(total, 0.85, 0.62),
      piece('PPN', 0.08, 0.66),
      piece('DPP: 19,549', 0.62, 0.66),
      piece('PPN: 2,150', 0.80, 0.66),
      piece('Tgl. 23-12-2026 19:07:55 V.2026.11.0', 0.32, 0.70),
      piece('29-Feb-2028', 0.43, 0.75),
    ];
  }

  group('baris visual', () {
    for (final os in ['android', 'ios']) {
      test('$os: nama dan kedua harga di baris yang sama', () {
        final rows = groupRows(loadOcrFixture('alfamart_$os'));
        final first = rows.singleWhere((r) => r.text.startsWith('SEDAAP'));
        final second = rows.singleWhere((r) => r.text.startsWith('TEBS'));
        expect(first.text, endsWith('15,500 15,500'));
        expect(second.text, endsWith('6,200 6,200'));
        expect(
          rows.singleWhere((r) => r.text.startsWith('Total Item')).text,
          'Total Item 2 21,700',
        );
      });
    }

    test('Rp dan angkanya yang terpisah digabung', () {
      final rows = groupRows([
        piece('Rp', 0.30, 0.402, height: 0.015),
        piece('25.000', 0.36, 0.40, height: 0.03),
      ]);
      expect(rows.single.pieces.single.text, 'Rp25.000');
    });
  });

  group('Alfamart', () {
    for (final os in ['android', 'ios']) {
      test('fixture $os: dua item, total, dan tanggal', () {
        final result = read(loadOcrFixture('alfamart_$os')) as ReceiptRead;
        expect(itemsOf(result), [
          ('sedaap aymbwg5s', 15500.0),
          ('tebs cool 330ml', 6200.0),
        ]);
        expect(result.total, 21700);
        expect(result.date, DateTime(2026, 12, 23));
      });
    }

    test('jumlah lebih dari satu', () {
      final r = read(
        receipt([
          [('INDOMIE GORENG', .08), ('3', .57), ('3,100', .69), ('9,300', .85)],
        ]),
      );
      expect(itemsOf(r), [('indomie goreng x3', 9300.0)]);
    });

    test('kolom jumlah tidak terbaca: dihitung dari harga', () {
      final r = read(
        receipt([
          [('INDOMIE GORENG', .08), ('3,100', .69), ('9,300', .85)],
        ]),
      );
      expect(itemsOf(r), [('indomie goreng x3', 9300.0)]);
    });

    test('jumlah tidak dapat dipastikan: tanpa xN', () {
      final r = read(
        receipt([
          [('INDOMIE GORENG', .08), ('3,100', .69), ('8,000', .85)],
        ]),
      );
      expect(itemsOf(r), [('indomie goreng', 8000.0)]);
    });

    test('potongan yang tergabung tetap terbaca', () {
      final r = read(
        receipt([
          [('INDOMIE GORENG 3 3,100 9,300', .08)],
          [('AQUA 600 1 3,000', .08), ('3,000', .85)],
        ]),
      );
      expect(itemsOf(r), [
        ('indomie goreng x3', 9300.0),
        ('aqua 600', 3000.0),
      ]);
    });

    test('angka di akhir nama bukan jumlah', () {
      final r = read(
        receipt([
          [('AQUA 600', .08), ('3,000', .69), ('3,000', .85)],
          [('SUSU STAGE 1', .08), ('5,000', .69), ('5,000', .85)],
        ]),
      );
      expect(itemsOf(r), [('aqua 600', 3000.0), ('susu stage 1', 5000.0)]);
    });

    test('angka satu yang terbaca huruf tidak masuk ke nama', () {
      final r = read(
        receipt([
          [('TEBS', .08), ('l', .57), ('6,200', .69), ('6,200', .85)],
        ]),
      );
      expect(itemsOf(r), [('tebs', 6200.0)]);
    });

    test('item berharga nol dan potongan harga tidak menjadi item', () {
      final r = read(
        receipt([
          [('TEBS', .08), ('1', .57), ('6,200', .69), ('6,200', .85)],
          [('KANTONG', .08), ('1', .57), ('0', .69), ('0', .85)],
          [('DISKON', .08), ('-500', .69), ('-500', .85)],
        ]),
      );
      expect(itemsOf(r), [('tebs', 6200.0)]);
    });

    test('tanpa baris Total Item: total kosong, item tetap terbaca', () {
      final r =
          read(
                receipt([
                  [('TEBS', .08), ('6,200', .69), ('6,200', .85)],
                ], totalRow: false),
              )
              as ReceiptRead;
      expect(itemsOf(r), [('tebs', 6200.0)]);
      expect(r.total, isNull);
    });

    test('nominal total hilang: jumlah item tidak dianggap total', () {
      final lines = receipt([
        [('TEBS', .08), ('6,200', .69), ('6,200', .85)],
      ])..removeWhere((l) => l.text == '21,700');
      expect((read(lines) as ReceiptRead).total, isNull);
    });

    test('tanpa Tgl. tanggal kosong walau ada tanggal lain', () {
      final lines = [
        ...receipt([
          [('TEBS', .08), ('6,200', .69), ('6,200', .85)],
        ]).where((l) => !l.text.startsWith('Tgl')),
        piece('Poin 01-12-2026', 0.4, 0.8),
      ];
      expect((read(lines) as ReceiptRead).date, isNull);
    });
  });

  group('Jago', () {
    for (final os in ['android', 'ios']) {
      for (final notified in [true, false]) {
        test('fixture $os, notifikasi: $notified', () {
          final lines = loadOcrFixture('jago_$os');
          final r = read([
            for (final l in lines)
              if (notified || l.top > 0.2) l,
          ]);
          r as PaymentRead;
          expect(r.source, SourceApp.jago);
          expect(r.merchant, 'alfamart mangkan');
          expect(r.amount, 3500);
          expect(r.date, DateTime(2026, 12, 19));
        });
      }
    }

    test('notifikasi berjudul sama tidak menggeser hasil', () {
      final r =
          read([
                piece('Pembayaran Berhasil Rp 99.000 ke TOKO LAIN', 0.18, 0.09),
                ...loadOcrFixture('jago_android'),
              ])
              as PaymentRead;
      expect((r.merchant, r.amount), ('alfamart mangkan', 3500.0));
    });
  });

  group('app lain', () {
    test('merchant tidak terbaca', () {
      final r =
          read([
                piece('Transaksi Berhasil', 0.3, 0.2),
                piece('Rp25.000', 0.35, 0.3, height: 0.03),
                piece('19 Des 2026 17:36', 0.3, 0.4),
              ])
              as PaymentRead;
      expect(r.source, SourceApp.other);
      expect(r.merchant, isNull);
      expect(r.amount, 25000);
      expect(r.date, DateTime(2026, 12, 19));
    });

    test('saldo dan biaya admin: total berlabel yang dipakai', () {
      final r =
          read([
                piece('Transfer Berhasil', 0.3, 0.10),
                piece('Sisa Saldo', 0.1, 0.20),
                piece('Rp900.000', 0.7, 0.20, height: 0.03),
                piece('Nominal', 0.1, 0.30),
                piece('Rp50.000', 0.7, 0.30),
                piece('Biaya Admin', 0.1, 0.35),
                piece('Rp2.500', 0.7, 0.35),
                piece('Total', 0.1, 0.40),
                piece('Rp52.500', 0.7, 0.40),
              ])
              as PaymentRead;
      expect(r.amount, 52500);
    });

    test('tanpa total: tulisan terbesar, label di atas nilai', () {
      final r =
          read([
                piece('Pembayaran sukses', 0.3, 0.10),
                piece('Rp50.000', 0.3, 0.20, height: 0.03),
                piece('Saldo', 0.1, 0.40),
                piece('Cashback', 0.6, 0.40),
                piece('Rp900.000', 0.1, 0.42, height: 0.04),
                piece('Rp1.000', 0.6, 0.42, height: 0.04),
              ])
              as PaymentRead;
      expect(r.amount, 50000);
    });

    test('merchant di sebelah, di bawah, dan setelah titik dua', () {
      PaymentRead withMerchant(List<RecognizedLine> extra) =>
          read([
                piece('Transaksi Berhasil', 0.3, 0.1),
                piece('Rp25.000', 0.35, 0.2, height: 0.03),
                ...extra,
              ])
              as PaymentRead;
      expect(
        withMerchant([
          piece('Nama Merchant', 0.1, 0.4),
          piece('WARUNG BU SRI', 0.6, 0.4),
        ]).merchant,
        'warung bu sri',
      );
      expect(
        withMerchant([
          piece('Penerima', 0.1, 0.4),
          piece('BUDI SANTOSO', 0.1, 0.42),
        ]).merchant,
        'budi santoso',
      );
      expect(
        withMerchant([piece('Dibayar ke: KOPI TUKU', 0.1, 0.4)]).merchant,
        'kopi tuku',
      );
      expect(
        withMerchant([
          piece('Merchant ID', 0.1, 0.4),
          piece('ID1022334', 0.6, 0.4),
          piece('Tujuan Transaksi', 0.1, 0.45),
          piece('Belanja', 0.6, 0.45),
        ]).merchant,
        isNull,
      );
    });
  });

  group('tidak dapat dipakai', () {
    test('foto biasa dan gambar tanpa teks', () {
      expect(read([]), isA<UnreadableImage>());
      expect(
        read([piece('PANTAI KUTA', 0.3, 0.4)]),
        isA<UnreadableImage>(),
      );
      expect(
        read([piece('Promo Rp25.000', 0.3, 0.4)]),
        isA<UnreadableImage>(),
      );
    });

    for (final status in [
      'Transaksi sedang diproses',
      'Pembayaran Gagal',
      'Transaksi dibatalkan',
      'Menunggu Pembayaran',
      'Pending',
      'Payment failed',
      'Pembayaran tidak berhasil',
      'Transaksi belum berhasil',
      'Transaksi berhasil dibatalkan',
      'Pembatalan Berhasil',
      'Pembatalan transaksi berhasil',
      'Payment unsuccessful',
    ]) {
      test('"$status" bukan pembayaran selesai', () {
        expect(
          read([
            piece(status, 0.3, 0.2),
            piece('Rp25.000', 0.35, 0.3, height: 0.03),
          ]),
          isA<IncompletePayment>(),
        );
      });
    }

    for (final status in ['Pembayaran berhasil diproses', 'Payment Success']) {
      test('"$status" adalah pembayaran selesai', () {
        expect(
          read([
            piece(status, 0.3, 0.2),
            piece('Rp25.000', 0.35, 0.3, height: 0.03),
          ]),
          isA<PaymentRead>(),
        );
      });
    }

    test('kata tertunda pada status berhasil diabaikan', () {
      expect(
        read([
          piece('Transaksi Berhasil', 0.3, 0.2),
          piece('Rp25.000', 0.35, 0.3, height: 0.03),
          piece('Dana diproses maksimal 1 hari', 0.2, 0.5),
        ]),
        isA<PaymentRead>(),
      );
    });
  });
}
