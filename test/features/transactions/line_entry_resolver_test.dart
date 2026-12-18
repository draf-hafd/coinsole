import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_parser.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_resolver.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';

void main() {
  const parser = LineEntryParser();
  const resolver = LineEntryResolver();
  final today = DateTime(2026, 12, 18);
  final accounts = buildAccountAliases([
    (id: 1, name: 'GoPay'),
    (id: 2, name: 'BCA'),
    (id: 3, name: 'Bank Jago'),
    (id: 4, name: 'DANA'),
    (id: 5, name: 'Cash'),
  ]);
  const categories = [
    CategoryModel(id: 10, name: 'Coffee', type: 'expense'),
    CategoryModel(id: 11, name: 'Meal', type: 'expense'),
    CategoryModel(id: 12, name: 'Salary', type: 'income'),
    CategoryModel(id: 13, name: 'Misc', type: 'both'),
    CategoryModel(id: 14, name: 'Admin Fee', type: 'expense'),
  ];

  List<ParsedLine> parse(List<String> lines) => [
    for (final l in lines) parser.parse(l, today: today, accounts: accounts),
  ];

  ResolvedSession run(
    List<String> lines, {
    Map<String, int> suggestions = const {},
    Map<int, int> userCategory = const {},
    Map<int, int> userAccount = const {},
    int? lastAccountId,
    DateTime? startDate,
    List<AccountAlias>? accountList,
    List<CategoryModel> cats = categories,
  }) => resolver.resolve(
    parse(lines),
    ResolveContext(
      today: today,
      startDate: startDate,
      accounts: accountList ?? accounts,
      categories: cats,
      lastAccountId: lastAccountId,
      suggestedCategoryIds: suggestions,
      userCategoryByLine: userCategory,
      userAccountByLine: userAccount,
    ),
  );

  final kopi = {suggestionKey('kopi', 'expense'): 10};

  group('tanggal blok', () {
    test('dua blok', () {
      final s = run(['kopi 18', '11/06', 'gaji 5jt', '12/06', 'ramen 67']);
      expect(s.lines[0].date, DateTime(2026, 12, 18));
      expect(s.lines[2].date, DateTime(2026, 6, 11));
      expect(s.lines[4].date, DateTime(2026, 6, 12));
    });

    test('tanggal awal sesi', () {
      final s = run(['kopi 18'], startDate: DateTime(2026, 12, 5));
      expect(s.lines[0].date, DateTime(2026, 12, 5));
    });

    test('judul tidak valid mempertahankan tanggal valid terakhir', () {
      final s = run(['11/06', 'kopi 18', '31/06', 'ramen 67']);
      expect(s.lines[1].date, DateTime(2026, 6, 11));
      expect(s.lines[3].date, DateTime(2026, 6, 11));
      expect(s.lines[2].issue, LineIssue.invalidDate);
    });

    test('judul tidak valid pertama memakai tanggal awal', () {
      final s = run(['45', 'kopi 18']);
      expect(s.lines[1].date, DateTime(2026, 12, 18));
    });
  });

  group('rekening bawaan', () {
    test('mengikuti baris sebelumnya', () {
      final s = run(['kopi 18 gopay', 'ramen 67']);
      expect(s.lines[1].accountId, 1);
    });

    test('dari riwayat', () {
      final s = run(['kopi 18'], lastAccountId: 4);
      expect(s.lines[0].accountId, 4);
    });

    test('rekening terbaru tidak aktif memakai rekening aktif pertama', () {
      final s = run(['kopi 18'], lastAccountId: 99);
      expect(s.lines[0].accountId, 1);
    });

    test('tanpa riwayat memakai rekening aktif pertama', () {
      final s = run(['kopi 18']);
      expect(s.lines[0].accountId, 1);
    });

    test('tanpa rekening aktif', () {
      final s = run(['kopi 18'], accountList: const []);
      expect(s.lines[0].issue, LineIssue.needAccount);
    });

    test('pilihan pengguna menimpa rekening', () {
      final s = run(['kopi 18 gopay'], userAccount: {0: 2});
      expect(s.lines[0].accountId, 2);
    });

    test('rekening pilihan pengguna diwarisi baris berikutnya', () {
      final s = run(['kopi 18', 'ramen 67'], userAccount: {0: 3});
      expect(s.lines[1].accountId, 3);
    });

    test('transfer tidak mengubah rekening bawaan', () {
      final s = run(['kopi 18 gopay', 'bca > dana 100', 'ramen 67']);
      expect(s.lines[2].accountId, 1);
    });
  });

  group('saran kategori', () {
    test('nama dikenal', () {
      final s = run(['kopi 18'], suggestions: kopi);
      expect(s.lines[0].categoryId, 10);
      expect(s.lines[0].categorySuggested, isTrue);
      expect(s.lines[0].issue, isNull);
    });

    test('huruf besar dan spasi ganda', () {
      final s = run(
        ['  Kopi   Susu 18'],
        suggestions: {suggestionKey('kopi susu', 'expense'): 10},
      );
      expect(s.lines[0].categoryId, 10);
    });

    test('jenis berbeda tidak disarankan', () {
      final s = run(['+ kopi 18'], suggestions: kopi);
      expect(s.lines[0].issue, LineIssue.needCategory);
    });

    test('kategori tidak cocok jenisnya lagi', () {
      final s = run(
        ['kopi 18'],
        suggestions: kopi,
        cats: const [CategoryModel(id: 10, name: 'Coffee', type: 'income')],
      );
      expect(s.lines[0].issue, LineIssue.needCategory);
      expect(s.lines[0].categoryId, isNull);
    });

    test('kategori both cocok untuk dua jenis', () {
      final s = run(
        ['kopi 18', '+ kopi 18'],
        suggestions: {
          suggestionKey('kopi', 'expense'): 13,
          suggestionKey('kopi', 'income'): 13,
        },
      );
      expect(s.lines[0].issue, isNull);
      expect(s.lines[1].issue, isNull);
    });

    test('kategori sistem Admin Fee tidak disarankan', () {
      final s = run(
        ['kopi 18'],
        suggestions: {suggestionKey('kopi', 'expense'): 14},
      );
      expect(s.lines[0].issue, LineIssue.needCategory);
    });

    test('kategori yang sudah tidak ada diabaikan', () {
      final s = run(
        ['kopi 18'],
        suggestions: {suggestionKey('kopi', 'expense'): 99},
      );
      expect(s.lines[0].issue, LineIssue.needCategory);
    });

    test('pilihan pengguna menimpa saran', () {
      final s = run(['kopi 18'], suggestions: kopi, userCategory: {0: 11});
      expect(s.lines[0].categoryId, 11);
      expect(s.lines[0].categorySuggested, isFalse);
    });

    test('pilihan pengguna menyelesaikan perlu kategori', () {
      final s = run(['nasi uduk 25'], userCategory: {0: 11});
      expect(s.lines[0].issue, isNull);
      expect(s.lines[0].categoryId, 11);
    });

    test('suggestionRequests unik dan hanya entri', () {
      final reqs = LineEntryResolver.suggestionRequests(
        parse(['Kopi 18', 'kopi 20', '+ kopi 5', 'bca > dana 100', '11', '']),
      );
      expect(reqs, [
        (key: 'kopi', type: 'expense'),
        (key: 'kopi', type: 'income'),
      ]);
    });
  });

  group('status dan hitungan', () {
    test('hitungan sesi dari spek', () {
      final s = run(
        [
          'kopi 18 gopay',
          '+ gaji 5jt bca',
          'bca > jago 500',
          'nasi uduk 25 cash',
          'ramen dana',
        ],
        suggestions: {...kopi, suggestionKey('gaji', 'income'): 12},
      );
      expect(s.readyCount, 3);
      expect(s.fixCount, 2);
      expect(s.lines[2].issue, isNull);
      expect(s.lines[3].issue, LineIssue.needCategory);
      expect(s.lines[4].issue, LineIssue.noPrice);
    });

    test('baris kosong dan judul tanggal tidak dihitung', () {
      final s = run(['', '11/06', '31/06', 'kopi 18'], suggestions: kopi);
      expect(s.readyCount, 1);
      expect(s.fixCount, 0);
    });

    test('transfer tidak butuh kategori', () {
      final s = run(['bca > jago 500']);
      expect(s.lines[0].issue, isNull);
      expect(s.lines[0].categoryId, isNull);
      expect(s.lines[0].isReady, isTrue);
    });

    test('banyak masalah melaporkan yang pertama', () {
      final s = run(['ramen']);
      expect(s.lines[0].issue, LineIssue.noPrice);
    });

    test('masalah transfer', () {
      final s = run(['bca 100', 'bca > bca 100']);
      expect(s.lines[0].issue, LineIssue.needDestination);
      expect(s.lines[1].issue, LineIssue.sameAccount);
      expect(s.fixCount, 2);
    });
  });

  group('net', () {
    test('campuran', () {
      final s = run(
        ['kopi 18', '+ gaji 5jt bca', 'bca > jago 500', 'nasi uduk 25'],
        suggestions: {...kopi, suggestionKey('gaji', 'income'): 12},
      );
      expect(s.net, 4957000);
    });

    test('transfer dengan biaya admin', () {
      final s = run(['bca > gopay 100 adm 2,5']);
      expect(s.net, -2500);
    });

    test('transfer tanpa biaya admin', () {
      final s = run(['bca > gopay 100']);
      expect(s.net, 0);
    });

    test('baris bermasalah selain kategori tidak dihitung', () {
      final s = run(
        ['ramen', 'bca 100 adm 5', 'kopi 18'],
        accountList: const [],
        suggestions: kopi,
      );
      expect(s.net, 0);
    });

    test('perlu rekening tidak dihitung', () {
      final s = run(['kopi 18'], accountList: const [], suggestions: kopi);
      expect(s.net, 0);
    });
  });

  group('entriesToSave', () {
    test('hanya baris siap dengan tanggal blok', () {
      final s = run([
        '11/06',
        'kopi 18 gopay',
        'nasi 25',
        'bca > jago 500 adm 2,5',
      ], suggestions: kopi);
      final e = s.entriesToSave;
      expect(e, hasLength(2));
      expect(e[0].date, '2026-06-11');
      expect(e[0].type, 'expense');
      expect(e[0].amount, 18000);
      expect(e[0].accountId, 1);
      expect(e[0].categoryId, 10);
      expect(e[0].description, 'kopi');
      expect(e[1].isTransfer, isTrue);
      expect(e[1].toAccountId, 3);
      expect(e[1].fee, 2500);
      expect(s.pendingLines.map((l) => l.index), [2]);
    });
  });
}
