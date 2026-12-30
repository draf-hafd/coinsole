import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/features/transactions/application/services/history_matcher.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';

void main() {
  final today = DateTime(2026, 12, 26);
  const out = HistoryFlow.outgoing;
  const incoming = HistoryFlow.incoming;
  const unknown = HistoryFlow.unknown;
  const recorded = HistoryMark.recorded;
  const other = HistoryMark.otherImage;

  HistoryRow row(
    double amount, {
    int day = 24,
    HistoryFlow flow = out,
    String name = 'warung',
    String label = 'Belanja',
  }) => HistoryRow(
    description: name,
    amount: amount,
    date: DateTime(2026, 12, day),
    flow: flow,
    label: label,
  );
  RecordedKey key(double amount, String type, {int day = 24}) =>
      (date: '2026-12-$day', type: type, amount: amount);
  List<List<HistoryMark?>> marks(
    List<List<HistoryRow>> images, {
    Map<RecordedKey, int> saved = const {},
    List<ImageReadResult> before = const [],
  }) => markHistoryRows(
    [...before, for (final rows in images) HistoryRead(rows: rows)],
    recorded: saved,
    today: today,
  );

  group('jenis awal', () {
    ImportKind kind(HistoryRow r, {bool canTransfer = true}) =>
        defaultKind(r, canTransfer: canTransfer);

    test('mengikuti tanda', () {
      expect(kind(row(1)), ImportKind.expense);
      expect(kind(row(1, flow: incoming)), ImportKind.income);
    });

    test('Top up keluar menjadi transfer bila ada rekening lain', () {
      for (final label in ['Top up', 'TOPUP']) {
        expect(kind(row(1, label: label)), ImportKind.transfer);
        expect(
          kind(row(1, label: label), canTransfer: false),
          ImportKind.expense,
        );
      }
      expect(kind(row(1, label: 'Top up', flow: incoming)), ImportKind.income);
      expect(kind(row(1, label: 'Top up', flow: unknown)), ImportKind.expense);
    });

    test('tanpa tanda mengikuti label Pemasukan', () {
      expect(
        kind(row(1, flow: unknown, label: 'Pemasukan')),
        ImportKind.income,
      );
      expect(kind(row(1, flow: unknown)), ImportKind.expense);
    });
  });

  group('sudah tercatat', () {
    test('tanggal, nominal, dan arah harus sama', () {
      final rows = [
        [row(25000, day: 21), row(25000, day: 22), row(26000, day: 21)],
      ];
      expect(marks(rows, saved: {key(25000, 'expense', day: 21): 1}), [
        [recorded, null, null],
      ]);
      expect(
        marks([
          [row(14000)],
        ], saved: {key(14000, 'income'): 1}),
        [
          [null],
        ],
      );
      expect(
        marks([
          [row(14000, flow: incoming)],
        ], saved: {key(14000, 'expense'): 1}),
        [
          [null],
        ],
      );
    });

    test('satu catatan menandai satu dari dua pembelian yang sama', () {
      final twins = [
        [row(8000), row(8000)],
      ];
      expect(marks(twins, saved: {key(8000, 'expense'): 1}), [
        [recorded, null],
      ]);
      expect(marks(twins, saved: {key(8000, 'expense'): 2}), [
        [recorded, recorded],
      ]);
      expect(marks(twins), [
        [null, null],
      ]);
    });

    test('transfer cocok dengan kedua arah, tetapi hanya sekali', () {
      expect(
        marks([
          [row(9000), row(9000, flow: incoming)],
        ], saved: {key(9000, 'transfer'): 1}),
        [
          [recorded, null],
        ],
      );
      expect(
        marks([
          [row(9000), row(9000, flow: incoming)],
        ], saved: {key(9000, 'transfer'): 1, key(9000, 'expense'): 1}),
        [
          [recorded, recorded],
        ],
      );
    });

    test('tanpa tanda memakai sisa dari yang bertanda', () {
      final rows = [
        [row(9000, flow: unknown), row(9000)],
      ];
      expect(marks(rows, saved: {key(9000, 'expense'): 1}), [
        [null, recorded],
      ]);
      expect(marks(rows, saved: {key(9000, 'income'): 1}), [
        [recorded, null],
      ]);
    });
  });

  group('gambar lain', () {
    test('kemunculan berikutnya yang ditandai', () {
      expect(
        marks([
          [row(1), row(2), row(3)],
          [row(2), row(3), row(4)],
        ]),
        [
          [null, null, null],
          [other, other, null],
        ],
      );
    });

    test('kembar di satu gambar adalah transaksi berbeda', () {
      expect(
        marks([
          [row(8000)],
          [row(8000), row(8000)],
        ]),
        [
          [null],
          [other, null],
        ],
      );
      expect(
        marks([
          [row(8000), row(8000)],
          [row(8000)],
          [row(8000), row(8000)],
        ]),
        [
          [null, null],
          [other],
          [other, other],
        ],
      );
    });

    test('keterangan atau arah berbeda bukan transaksi yang sama', () {
      expect(
        marks([
          [row(8000)],
          [row(8000, name: 'toko'), row(8000, flow: incoming)],
        ]),
        [
          [null],
          [null, null],
        ],
      );
    });

    test('yang tercatat tetap satu walau tampil di dua gambar', () {
      expect(
        marks([
          [row(8000)],
          [row(8000), row(8000)],
        ], saved: {key(8000, 'expense'): 1}),
        [
          [recorded],
          [other, null],
        ],
      );
    });
  });

  test('bukti pembayaran menandai baris riwayatnya, sekali', () {
    final payment = PaymentRead(
      source: SourceApp.jago,
      amount: 3500,
      date: DateTime(2026, 12, 19),
    );
    expect(
      marks(
        [
          [
            row(3500, day: 19, flow: incoming),
            row(3500, day: 19),
            row(3500, day: 19),
            row(3500, day: 20),
          ],
        ],
        before: [payment],
      ),
      [
        isEmpty,
        [null, other, null, null],
      ],
    );
  });
}
