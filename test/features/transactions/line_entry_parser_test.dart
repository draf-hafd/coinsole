import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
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
      '200': 200,
      '18': 18,
      '150': 150,
      '2,5': 2.5,
      '2,5k': 2500,
      '1': 1,
      '0,5': null,
      '0.5': null,
      '18k': 18000,
      '150k': 150000,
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

  group('nominal tanpa akhiran dibaca apa adanya', () {
    test('angka kecil bukan ribuan', () {
      expect(entry('kopi 200').amount, 200);
      expect(entry('kopi 18').amount, 18);
      expect(entry('kopi 2,5').amount, 2.5);
    });

    test('akhiran k dan jt mengalikan', () {
      expect(entry('kopi 18k').amount, 18000);
      expect(entry('kopi 2,5k').amount, 2500);
      expect(entry('gaji 5jt').amount, 5000000);
    });

    test('di bawah 1 berarti tanpa harga', () {
      final e = entry('kopi 0,5');
      expect(e.amount, isNull);
      expect(e.issues, [LineIssue.noPrice]);
    });

    test('biaya admin transfer memakai aturan yang sama', () {
      expect(transfer('bca > gopay 100k adm 2,5k').fee, 2500);
      expect(transfer('bca > gopay 100k adm 2,5').fee, 2.5);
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
      final e = entry('kopi 18k gopay');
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
      final e = entry('- kopi 18k gopay');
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
      final e = entry('-kopi 18k');
      expect(e.isIncome, isFalse);
      expect(e.description, 'kopi');
    });
  });

  group('nominal di baris', () {
    test('banyak angka memakai yang paling kanan', () {
      final e = entry('kopi 2 gelas 18k gopay');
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
      final e = entry('kopi 18k gopay');
      expect(e.amount, 18000);
      final f = entry('kopi gopay 18k');
      expect(f.amount, 18000);
      expect(f.accountId, 1);
      expect(f.description, 'kopi');
    });
  });

  group('rekening', () {
    test('nama rekening tanpa memperhatikan huruf besar', () {
      expect(entry('kopi 18k GOPAY').accountId, 1);
    });

    test('kata unik nama rekening', () {
      final e = entry('groceries 215k jago');
      expect(e.accountId, 3);
      expect(e.description, 'groceries');
    });

    test('nama rekening multi kata', () {
      final e = entry('groceries 215k bank jago');
      expect(e.accountId, 3);
      expect(e.description, 'groceries');
    });

    test('kata ambigu tidak dikenali', () {
      final acc = buildAccountAliases([
        (id: 3, name: 'Bank Jago'),
        (id: 2, name: 'Bank BCA'),
      ]);
      final e = entry('makan 20k bank', acc: acc);
      expect(e.accountId, isNull);
      expect(e.description, 'makan bank');
    });

    test('tanpa rekening', () {
      final e = entry('kopi 18k');
      expect(e.accountId, isNull);
      expect(e.description, 'kopi');
    });

    test('kata pertama tidak dianggap rekening pada entri bertanda', () {
      final e = entry('- cash 50k gopay');
      expect(e.isIncome, isFalse);
      expect(e.description, 'cash');
      expect(e.accountId, 1);
      expect(e.amount, 50000);
    });

    test('rekening paling kanan yang menang', () {
      final e = entry('- dana 50k gopay bca');
      expect(e.accountId, 2);
      expect(e.description, 'dana gopay');
    });

    test('tanpa rekening aktif', () {
      final e = entry('kopi 18k gopay', acc: const []);
      expect(e.accountId, isNull);
      expect(e.description, 'kopi gopay');
    });
  });

  group('transfer', () {
    test('lengkap', () {
      final t = transfer('bca > gopay 100k');
      expect(t.fromAccountId, 2);
      expect(t.toAccountId, 1);
      expect(t.amount, 100000);
      expect(t.fee, 0);
      expect(t.issues, isEmpty);
    });

    test('dengan biaya admin', () {
      final t = transfer('bca > gopay 100k adm 2,5k');
      expect(t.amount, 100000);
      expect(t.fee, 2500);
      expect(t.issues, isEmpty);
    });

    test('tanda lebih besar menempel', () {
      final t = transfer('bca>gopay 100k');
      expect(t.fromAccountId, 2);
      expect(t.toAccountId, 1);
      expect(t.amount, 100000);
    });

    test('tujuan multi kata', () {
      final t = transfer('bca > bank jago 500k');
      expect(t.toAccountId, 3);
      expect(t.amount, 500000);
    });

    test('tanpa tujuan', () {
      final t = transfer('bca 100k');
      expect(t.toAccountId, isNull);
      expect(t.issues, [LineIssue.needDestination]);
    });

    test('tanda lebih besar tanpa tujuan dikenali', () {
      final t = transfer('bca > warung 100k');
      expect(t.toAccountId, isNull);
      expect(t.issues, [LineIssue.needDestination]);
    });

    test('rekening sama', () {
      final t = transfer('bca > bca 100k');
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
      expect(p('- cash 50k gopay'), isA<EntryLine>());
      expect(p('+ bca 50k'), isA<EntryLine>());
    });

    test('adm di entri biasa menjadi bagian deskripsi', () {
      final e = entry('biaya adm 2,5k bca');
      expect(e.description, 'biaya adm');
      expect(e.amount, 2500);
      expect(e.accountId, 2);
    });

    test('biaya admin di tengah', () {
      final t = transfer('bca > gopay adm 2,5k 100k');
      expect(t.amount, 100000);
      expect(t.fee, 2500);
    });
  });

  group('kategori dan sorotan', () {
    final cats = buildCategoryAliases(const [
      CategoryModel(id: 10, name: 'Coffee', type: 'expense'),
      CategoryModel(id: 11, name: 'Groceries', type: 'expense'),
      CategoryModel(id: 12, name: 'Food & Drink', type: 'expense'),
      CategoryModel(id: 13, name: 'Transport', type: 'expense'),
      CategoryModel(id: 14, name: 'Salary', type: 'income'),
      CategoryModel(id: 15, name: 'Misc', type: 'both'),
      CategoryModel(id: 16, name: 'Admin Fee', type: 'expense'),
      CategoryModel(id: 17, name: 'Other Income', type: 'income'),
    ]);

    EntryLine e(String line) =>
        parser.parse(line, today: today, accounts: accounts, categories: cats)
            as EntryLine;

    String slice(String line, LineHighlight h) =>
        line.substring(h.start, h.end);

    test('kategori di akhir dibuang dari deskripsi', () {
      final x = e('belanja 120k groceries');
      expect(x.categoryId, 11);
      expect(x.description, 'belanja');
      expect(x.amount, 120000);
    });

    test('bersama rekening', () {
      const line = 'kopi 18k gopay coffee';
      final x = e(line);
      expect(x.accountId, 1);
      expect(x.categoryId, 10);
      expect(x.description, 'kopi');
      expect(x.highlights.map((h) => slice(line, h)), ['gopay', 'coffee']);
      expect(x.highlights.map((h) => h.kind), [
        HighlightKind.account,
        HighlightKind.category,
      ]);
    });

    test('nama kategori beberapa kata', () {
      const line = 'makan siang 45k food & drink';
      final x = e(line);
      expect(x.categoryId, 12);
      expect(x.description, 'makan siang');
      expect(slice(line, x.highlights.single), 'food & drink');
    });

    test('huruf besar kecil tidak berpengaruh', () {
      expect(e('kopi 18k COFFEE').categoryId, 10);
    });

    test('kata pertama tidak dikenali sebagai kategori', () {
      final x = e('transport 20k');
      expect(x.categoryId, isNull);
      expect(x.description, 'transport');
      expect(x.highlights, isEmpty);
    });

    test('kata pertama berpenanda juga tidak dikenali', () {
      final x = e('- coffee 20k');
      expect(x.categoryId, isNull);
      expect(x.description, 'coffee');
    });

    test('jenis tidak cocok: salary pada pengeluaran tetap deskripsi', () {
      final x = e('bonus 1jt salary');
      expect(x.categoryId, isNull);
      expect(x.description, 'bonus salary');
    });

    test('pemasukan mengenali kategori income dan both', () {
      expect(e('+ gaji 5jt salary').categoryId, 14);
      expect(e('+ gaji 5jt misc').categoryId, 15);
      expect(e('gaji 5jt misc').categoryId, 15);
    });

    test('Admin Fee tidak pernah dikenali', () {
      final x = e('biaya 2k admin fee');
      expect(x.categoryId, isNull);
      expect(x.description, 'biaya admin fee');
    });

    test('tanpa daftar kategori perilaku lama', () {
      final x = entry('kopi 18k coffee');
      expect(x.categoryId, isNull);
      expect(x.description, 'kopi coffee');
    });

    test('paling kanan menang', () {
      final x = e('kopi 18k coffee groceries');
      expect(x.categoryId, 11);
      expect(x.description, 'kopi coffee');
    });

    test('kata rekening tidak dianggap kategori', () {
      final conflict = buildCategoryAliases(const [
        CategoryModel(id: 20, name: 'Cash', type: 'expense'),
      ]);
      final x =
          parser.parse(
                'beli 5k cash',
                today: today,
                accounts: accounts,
                categories: conflict,
              )
              as EntryLine;
      expect(x.accountId, 5);
      expect(x.categoryId, isNull);
    });

    test('kata unik dari nama kategori beberapa kata', () {
      final x = e('makan 20k drink');
      expect(x.categoryId, 12);
    });

    test('sorotan memakai rentang teks asli walau ada penanda', () {
      const line = '+ gaji 5jt  bca  salary';
      final x = e(line);
      expect(x.highlights.map((h) => slice(line, h)), ['bca', 'salary']);
      const tight = '+gaji 5jt bca';
      final y = e(tight);
      expect(slice(tight, y.highlights.single), 'bca');
    });

    test('sorotan transfer: asal dan tujuan', () {
      const line = 'bca > bank jago 500k';
      final t =
          parser.parse(line, today: today, accounts: accounts, categories: cats)
              as TransferLine;
      expect(t.highlights.map((h) => slice(line, h)), ['bca', 'bank jago']);
      expect(t.highlights.map((h) => h.id), [2, 3]);
    });

    test('sorotan transfer tanpa tujuan dan dengan tanda menempel', () {
      const a = 'bca 100k';
      final t1 = transfer(a);
      expect(t1.highlights.map((h) => slice(a, h)), ['bca']);
      const b = 'bca>gopay 100k';
      final t2 = transfer(b);
      expect(t2.highlights.map((h) => slice(b, h)), ['bca', 'gopay']);
    });

    test('kata setengah diketik belum disorot', () {
      const line = 'kopi 18k gop';
      final x = e(line);
      expect(x.highlights, isEmpty);
    });

    test('baris tanggal dan kosong tanpa sorotan', () {
      expect(p('11/06').highlights, isEmpty);
      expect(p('').highlights, isEmpty);
    });
  });
}
