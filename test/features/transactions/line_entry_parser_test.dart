import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_parser.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';

void main() {
  const parser = LineEntryParser();
  final today = DateTime(2026, 12, 18);
  final accounts = buildAccountAliases([
    (id: 1, name: 'GoPay'),
    (id: 2, name: 'BCA'),
    (id: 3, name: 'Bank Jago'),
    (id: 4, name: 'DANA'),
    (id: 5, name: 'Cash'),
  ]);

  ParsedLine p(String line, {List<AccountAlias>? acc}) =>
      parser.parse(line, today: today, accounts: acc ?? accounts);

  EntryLine entry(String line, {List<AccountAlias>? acc}) =>
      p(line, acc: acc) as EntryLine;

  TransferLine transfer(String line) => p(line) as TransferLine;

  group('parseAmount', () {
    final cases = <String, double?>{
      '18': 18000,
      '150': 150000,
      '2,5': 2500,
      '18k': 18000,
      '5jt': 5000000,
      '1,5jt': 1500000,
      '1.5jt': 1500000,
      '18.500': 18500,
      '1.500.000': 1500000,
      '1500': 1500,
      '0': null,
      '0k': null,
      'abc': null,
      '': null,
      '1.5.3': null,
      '1234567890123': null,
      '999999999999': 999999999999,
    };
    cases.forEach((input, expected) {
      test('"$input" -> $expected', () => expect(parseAmount(input), expected));
    });
  });

  group('jenis baris', () {
    test('kosong', () {
      expect(p(''), isA<BlankLine>());
      expect(p('   '), isA<BlankLine>());
    });

    test('angka tunggal adalah judul tanggal', () {
      final d = p('18') as DateLine;
      expect(d.date, DateTime(2026, 12, 18));
    });

    test('entri biasa', () {
      final e = entry('kopi 18 gopay');
      expect(e.isIncome, isFalse);
      expect(e.description, 'kopi');
      expect(e.amount, 18000);
      expect(e.accountId, 1);
    });
  });

  group('tanggal', () {
    test('format D, D/M, D/M/YY, D/M/YYYY', () {
      expect((p('11') as DateLine).date, DateTime(2026, 12, 11));
      expect((p('11/06') as DateLine).date, DateTime(2026, 6, 11));
      expect((p('11/01/27') as DateLine).date, DateTime(2027, 1, 11));
      expect((p('11/01/2027') as DateLine).date, DateTime(2027, 1, 11));
      expect((p('11/06/26') as DateLine).date, DateTime(2026, 6, 11));
      expect((p('11/06/2026') as DateLine).date, DateTime(2026, 6, 11));
    });

    test('tidak valid', () {
      for (final s in ['31/06', '45', '0', '29/02/2027', '10/13']) {
        final d = p(s) as DateLine;
        expect(d.date, isNull, reason: s);
        expect(d.issues, [LineIssue.invalidDate], reason: s);
      }
    });

    test('29 Februari tahun kabisat valid', () {
      expect((p('29/02/2028') as DateLine).date, DateTime(2028, 2, 29));
    });
  });

  group('penanda jenis', () {
    test('pemasukan dengan spasi', () {
      final e = entry('+ gaji 5jt bca');
      expect(e.isIncome, isTrue);
      expect(e.description, 'gaji');
      expect(e.amount, 5000000);
      expect(e.accountId, 2);
    });

    test('pengeluaran eksplisit', () {
      final e = entry('- kopi 18 gopay');
      expect(e.isIncome, isFalse);
      expect(e.description, 'kopi');
    });

    test('penanda menempel', () {
      final e = entry('+gaji 5jt');
      expect(e.isIncome, isTrue);
      expect(e.description, 'gaji');
      expect(e.amount, 5000000);
    });

    test('penanda menempel pengeluaran', () {
      final e = entry('-kopi 18');
      expect(e.isIncome, isFalse);
      expect(e.description, 'kopi');
    });
  });

  group('nominal di baris', () {
    test('banyak angka memakai yang paling kanan', () {
      final e = entry('kopi 2 gelas 18 gopay');
      expect(e.amount, 18000);
      expect(e.description, 'kopi 2 gelas');
      expect(e.accountId, 1);
    });

    test('tanpa harga', () {
      for (final s in ['ramen', 'ramen 0', 'ramen 0k']) {
        final e = entry(s);
        expect(e.amount, isNull, reason: s);
        expect(e.issues, [LineIssue.noPrice], reason: s);
      }
      expect(entry('ramen 0').description, 'ramen');
    });

    test('pemisah ribuan dan seribu ke atas', () {
      expect(entry('bensin 18.500').amount, 18500);
      expect(entry('cicilan 1.500.000').amount, 1500000);
      expect(entry('parkir 1500').amount, 1500);
      expect(entry('kopi 18k').amount, 18000);
      expect(entry('kopi 1.5jt').amount, 1500000);
    });

    test('nominal di tengah sebelum rekening', () {
      final e = entry('kopi 18 gopay');
      expect(e.amount, 18000);
      final f = entry('kopi gopay 18');
      expect(f.amount, 18000);
      expect(f.accountId, 1);
      expect(f.description, 'kopi');
    });
  });

  group('rekening', () {
    test('nama rekening tanpa memperhatikan huruf besar', () {
      expect(entry('kopi 18 GOPAY').accountId, 1);
    });

    test('kata unik nama rekening', () {
      final e = entry('groceries 215 jago');
      expect(e.accountId, 3);
      expect(e.description, 'groceries');
    });

    test('nama rekening multi kata', () {
      final e = entry('groceries 215 bank jago');
      expect(e.accountId, 3);
      expect(e.description, 'groceries');
    });

    test('kata ambigu tidak dikenali', () {
      final acc = buildAccountAliases([
        (id: 3, name: 'Bank Jago'),
        (id: 2, name: 'Bank BCA'),
      ]);
      final e = entry('makan 20 bank', acc: acc);
      expect(e.accountId, isNull);
      expect(e.description, 'makan bank');
    });

    test('tanpa rekening', () {
      final e = entry('kopi 18');
      expect(e.accountId, isNull);
      expect(e.description, 'kopi');
    });

    test('kata pertama tidak dianggap rekening pada entri bertanda', () {
      final e = entry('- cash 50 gopay');
      expect(e.isIncome, isFalse);
      expect(e.description, 'cash');
      expect(e.accountId, 1);
      expect(e.amount, 50000);
    });

    test('rekening paling kanan yang menang', () {
      final e = entry('- dana 50 gopay bca');
      expect(e.accountId, 2);
      expect(e.description, 'dana gopay');
    });

    test('tanpa rekening aktif', () {
      final e = entry('kopi 18 gopay', acc: const []);
      expect(e.accountId, isNull);
      expect(e.description, 'kopi gopay');
    });
  });

  group('transfer', () {
    test('lengkap', () {
      final t = transfer('bca > gopay 100');
      expect(t.fromAccountId, 2);
      expect(t.toAccountId, 1);
      expect(t.amount, 100000);
      expect(t.fee, 0);
      expect(t.issues, isEmpty);
    });

    test('dengan biaya admin', () {
      final t = transfer('bca > gopay 100 adm 2,5');
      expect(t.amount, 100000);
      expect(t.fee, 2500);
      expect(t.issues, isEmpty);
    });

    test('tanda lebih besar menempel', () {
      final t = transfer('bca>gopay 100');
      expect(t.fromAccountId, 2);
      expect(t.toAccountId, 1);
      expect(t.amount, 100000);
    });

    test('tujuan multi kata', () {
      final t = transfer('bca > bank jago 500');
      expect(t.toAccountId, 3);
      expect(t.amount, 500000);
    });

    test('tanpa tujuan', () {
      final t = transfer('bca 100');
      expect(t.toAccountId, isNull);
      expect(t.issues, [LineIssue.needDestination]);
    });

    test('tanda lebih besar tanpa tujuan dikenali', () {
      final t = transfer('bca > warung 100');
      expect(t.toAccountId, isNull);
      expect(t.issues, [LineIssue.needDestination]);
    });

    test('rekening sama', () {
      final t = transfer('bca > bca 100');
      expect(t.issues, [LineIssue.sameAccount]);
    });

    test('tanpa harga', () {
      final t = transfer('bca > gopay');
      expect(t.issues, [LineIssue.noPrice]);
    });

    test('tanpa harga dan tanpa tujuan terurut', () {
      final t = transfer('bca');
      expect(t.issues, [LineIssue.noPrice, LineIssue.needDestination]);
    });

    test('dipaksa pengeluaran', () {
      expect(p('- cash 50 gopay'), isA<EntryLine>());
      expect(p('+ bca 50'), isA<EntryLine>());
    });

    test('adm di entri biasa menjadi bagian deskripsi', () {
      final e = entry('biaya adm 2,5 bca');
      expect(e.description, 'biaya adm');
      expect(e.amount, 2500);
      expect(e.accountId, 2);
    });

    test('biaya admin di tengah', () {
      final t = transfer('bca > gopay adm 2,5 100');
      expect(t.amount, 100000);
      expect(t.fee, 2500);
    });
  });
}
