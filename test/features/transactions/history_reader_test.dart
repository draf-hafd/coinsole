import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/features/transactions/application/services/payment_image_reader.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';

import 'payment_image_fixtures.dart';

void main() {
  final today = DateTime(2026, 12, 26);
  ImageReadResult read(List<RecognizedLine> lines) =>
      readPaymentImage(lines, today: today);
  HistoryRead history(List<RecognizedLine> lines) =>
      read(lines) as HistoryRead;

  const out = HistoryFlow.outgoing;
  final expected = [
    ('penjahit rumah keliling', 7500.0, 24, out, 'Belanja'),
    ('penjahit rumah keliling', 36000.0, 24, out, 'Belanja'),
    ('kedais jamur crisp abc', 9000.0, 22, out, 'Belanja'),
    ('johnny sampel contoha', 45000.0, 22, HistoryFlow.incoming, 'Uang masuk'),
    ('kedais tehh abc - xyz', 6500.0, 22, out, 'Belanja'),
    ('toko rotiku ab - kota', 27000.0, 21, out, 'Belanja'),
    ('hartanto santoso', 150000.0, 20, out, 'Uang keluar'),
    ('mie ayu pak contoh, pusat', 32000.0, 20, out, 'Belanja'),
    ('orang karangn', 125000.0, 20, out, 'Uang keluar'),
    ('fulan contoh saputra', 300000.0, 20, out, 'Top up'),
    (
      'pencairan dana buat mitra',
      175000.0,
      20,
      HistoryFlow.unknown,
      'Pemasukan',
    ),
  ];
  List<(String, double, int, HistoryFlow, String)> rowsOf(HistoryRead r) => [
    for (final row in r.rows)
      (row.description, row.amount, row.date.day, row.flow, row.label),
  ];

  List<RecognizedLine> tx(
    double top,
    String name,
    String amount, {
    String? date = '24 Des 2026',
    String label = 'Belanja',
  }) => [
    if (name.isNotEmpty) piece(name, 0.18, top),
    piece(amount, 0.78, top, right: 0.96),
    if (date != null) piece(date, 0.18, top + 0.02),
    if (date != null) piece(label, 0.85, top + 0.02, right: 0.96),
  ];
  final title = piece('Aktivitas Semua Kantong', 0.05, 0.05);

  for (final os in ['android', 'ios']) {
    group('keluaran $os', () {
      final lines = loadOcrFixture('jago_history_$os');

      test('sebelas transaksi beserta tanggal, arah, dan labelnya', () {
        final result = history(lines);
        expect(rowsOf(result), expected);
        expect(
          result.rows.map((r) => (r.date.year, r.date.month)).toSet(),
          {(2026, 12)},
        );
        expect(result.hasCutRows, isFalse);
        expect(result.entries(), isEmpty);
        expect(result.amounts, isEmpty);
      });

      test('tetap terbaca tanpa judul', () {
        final scrolled = [
          for (final l in lines)
            if (l.top > 0.2) l,
        ];
        expect(rowsOf(history(scrolled)), expected);
      });

      test('terpotong di bawah tidak dipinjami tanggal tetangga', () {
        final result = history([
          for (final l in lines)
            if (l.centerY < 0.97) l,
        ]);
        expect(rowsOf(result), expected.sublist(0, 10));
        expect(result.hasCutRows, isTrue);
      });

      test('terpotong di atas', () {
        // Baris pertama tinggal tanggal dan labelnya.
        final result = history([
          for (final l in lines)
            if (l.centerY > 0.238) l,
        ]);
        expect(rowsOf(result), expected.sublist(1));
        expect(result.hasCutRows, isTrue);
      });

      test('nama yang memuat kata status', () {
        for (final word in ['PENDING', 'BERHASIL', 'GAGAL', 'ALFAMART']) {
          final renamed = [
            for (final l in lines)
              l.text == 'HARTANTO SANTOSO'
                  ? RecognizedLine(
                      text: 'TOKO $word',
                      left: l.left,
                      top: l.top,
                      right: l.right,
                      bottom: l.bottom,
                    )
                  : l,
          ];
          expect(
            history(renamed).rows[6].description,
            'toko ${word.toLowerCase()}',
          );
        }
      });
    });
  }

  test('lencana ML Kit sejajar tanggal tidak mengganggu', () {
    final lines = loadOcrFixture('jago_history_android');
    final badges = [
      for (final l in lines)
        if (l.left > 0.11 && l.left < 0.14) l,
    ];
    final dates = [
      for (final l in lines)
        if (l.text.endsWith('Des 2026')) l,
    ];
    expect(badges, hasLength(2));
    for (final badge in badges) {
      expect(
        dates.any((d) => (d.centerY - badge.centerY).abs() < 0.002),
        isTrue,
      );
    }
    expect(rowsOf(history(lines)), expected);

    // Lencana yang terbaca sebagai angka tidak menjadi bagian tanggal.
    final result = history([
      title,
      ...tx(0.3, 'WARUNG SAYUR MAJU', '-Rp8.000', date: '4 Des 2026'),
      piece('2', 0.12, 0.32, right: 0.14),
    ]);
    expect(rowsOf(result), [
      ('warung sayur maju', 8000.0, 4, out, 'Belanja'),
    ]);
  });

  test('arah mengikuti tanda, juga bila terbaca terpisah', () {
    for (final (text, flow) in [
      ('-Rp8.000', out),
      ('−Rp8.000', out),
      ('–Rp8.000', out),
      ('- Rp 8.000', out),
      ('+Rp8.000', HistoryFlow.incoming),
      ('Rp8.000', HistoryFlow.unknown),
    ]) {
      final row = history([title, ...tx(0.3, 'WARUNG', text)]).rows.single;
      expect((row.amount, row.flow), (8000.0, flow), reason: text);
    }
    final split = history([
      title,
      piece('WARUNG', 0.18, 0.3),
      piece('-', 0.76, 0.3, right: 0.77),
      piece('Rp', 0.78, 0.3, right: 0.81),
      piece('8.000', 0.82, 0.3, right: 0.96),
      piece('24 Des 2026', 0.18, 0.32),
      piece('Belanja', 0.85, 0.32, right: 0.96),
    ]).rows.single;
    expect((split.description, split.amount, split.flow), (
      'warung',
      8000.0,
      out,
    ));
  });

  test('baris tanpa keterangan dianggap terpotong', () {
    final result = history([
      title,
      ...tx(0.3, '', '-Rp8.000'),
      ...tx(0.4, 'WARUNG', '-Rp9.000'),
    ]);
    expect(result.rows.single.amount, 9000);
    expect(result.hasCutRows, isTrue);
  });

  test('tanpa judul, satu baris atau label asing belum cukup', () {
    expect(read(tx(0.3, 'WARUNG', '-Rp8.000')), isA<UnreadableImage>());
    expect(
      read([
        ...tx(0.3, 'WARUNG', '-Rp8.000', label: 'Lunas'),
        ...tx(0.4, 'WARUNG', '-Rp9.000', label: 'Lunas'),
      ]),
      isA<UnreadableImage>(),
    );
    expect(
      read([
        ...tx(0.3, 'WARUNG', '-Rp8.000'),
        ...tx(0.4, 'WARUNG', '-Rp9.000', label: 'Top up'),
      ]),
      isA<HistoryRead>(),
    );
  });

  test('riwayat app lain berjudul Aktivitas tidak dianggap Jago', () {
    expect(
      read([
        title,
        ...tx(0.3, 'WARUNG', '-Rp8.000', label: 'Lunas'),
        ...tx(0.4, 'TOKO', '-Rp9.000', label: 'Selesai'),
      ]),
      isA<UnreadableImage>(),
    );
    // Satu label dikenal cukup; baris berlabel lain tetap dibaca.
    final result = history([
      title,
      ...tx(0.3, 'WARUNG', '-Rp8.000', label: 'Tagihan'),
      ...tx(0.4, 'TOKO', '-Rp9.000'),
    ]);
    expect(result.rows.map((r) => r.label), ['Tagihan', 'Belanja']);
  });

  test('judul tanpa transaksi lengkap bukan riwayat', () {
    expect(
      read([title, ...tx(0.3, 'WARUNG', '-Rp8.000', date: null)]),
      isA<UnreadableImage>(),
    );
  });

  test('bukti pembayaran dan struk tetap dibaca seperti semula', () {
    for (final os in ['android', 'ios']) {
      expect(read(loadOcrFixture('jago_$os')), isA<PaymentRead>());
      expect(read(loadOcrFixture('alfamart_$os')), isA<ReceiptRead>());
    }
  });
}
