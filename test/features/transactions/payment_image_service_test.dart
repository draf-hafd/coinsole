import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/categories/data/datasources/category_dao.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_parser.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_resolver.dart';
import 'package:coinsole/features/transactions/application/services/payment_image_service.dart';
import 'package:coinsole/features/transactions/application/services/transaction_service.dart';
import 'package:coinsole/features/transactions/data/datasources/transaction_dao.dart';
import 'package:coinsole/features/transactions/data/repositories/payment_image_repository.dart';
import 'package:coinsole/features/transactions/data/repositories/transaction_repository.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'payment_image_fakes.dart';

void main() {
  late FakeGallery gallery;
  late AppDatabase db;
  late TransactionDao dao;
  late PaymentImageService service;
  final today = DateTime(2026, 12, 24);
  const accounts = [
    AccountModel(id: 1, name: 'Jago', openingBalance: 0),
    AccountModel(id: 2, name: 'GoPay', openingBalance: 0),
  ];

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = TransactionDao(db);
    gallery = FakeGallery();
    service = PaymentImageService(
      PaymentImageRepository(FakeRecognizer(), gallery),
      TransactionService(TransactionRepository(dao)),
    );
    for (final (id, name) in [(1, 'Snack'), (2, 'Meal')]) {
      await db.into(db.categories).insert(
        CategoriesCompanion.insert(id: Value(id), name: name, type: 'expense'),
      );
    }
    for (final a in accounts) {
      await db.into(db.accounts).insert(
        AccountsCompanion.insert(id: Value(a.id), name: a.name),
      );
    }
  });
  tearDown(() => db.close());

  Future<void> save(
    String date,
    double amount, {
    String type = 'expense',
    String? description,
    int? categoryId,
  }) => dao.create(
    TransactionModel(
      id: 0,
      transactionDate: date,
      transactionType: type,
      amount: amount,
      description: description,
      categoryId: categoryId,
      accountId: 1,
      toAccountId: type == 'transfer' ? 2 : null,
    ),
  );

  ResolvedSession session(List<String> lines) => const LineEntryResolver()
      .resolve(
        [
          for (final l in lines)
            const LineEntryParser().parse(
              l,
              today: today,
              accounts: buildAccountAliases([
                for (final a in accounts) (id: a.id, name: a.name),
              ]),
            ),
        ],
        ResolveContext(
          today: today,
          accounts: const [],
          categories: const [],
          autoDefaults: false,
        ),
      );

  Future<Set<int>> duplicates(
    List<ImageReadResult> results, {
    List<String> lines = const [],
  }) async => findDuplicates(
    results,
    recorded: await service.recordedAmounts(
      results,
      session: session(lines),
      today: today,
    ),
    today: today,
  );

  final jago = PaymentRead(
    source: SourceApp.jago,
    amount: 3500,
    merchant: 'alfamart mangkan',
    date: DateTime(2026, 12, 19),
  );
  final receipt = ReceiptRead(
    items: const [
      ImportedItem(description: 'sedaap aymbwg5s', amount: 15500),
      ImportedItem(description: 'tebs cool 330ml', amount: 6200),
    ],
    total: 21700,
    date: DateTime(2026, 12, 23),
  );

  test('gambar yang gagal dibaca menjadi UnreadableImage', () async {
    expect(await service.read('broken', today: today), isA<UnreadableImage>());
    expect(
      await service.read('jago_android', today: today),
      isA<PaymentRead>(),
    );
    expect(gallery.discarded, isEmpty);
  });

  test('rekening awal hanya untuk Jago dengan tepat satu rekening', () {
    const jagoAccount = AccountModel(id: 1, name: 'Bank Jago');
    const pocket = AccountModel(id: 2, name: 'Jago Pocket');
    const bca = AccountModel(id: 3, name: 'BCA');
    expect(defaultAccountId(jago, const [jagoAccount, bca]), 1);
    expect(defaultAccountId(jago, const [jagoAccount, pocket]), isNull);
    expect(defaultAccountId(jago, const [bca]), isNull);
    expect(defaultAccountId(receipt, const [bca]), isNull);
    expect(
      defaultAccountId(
        const PaymentRead(source: SourceApp.other, amount: 1),
        const [jagoAccount],
      ),
      isNull,
    );
  });

  test('peringatan hasil baca', () {
    expect(readWarnings(jago), isEmpty);
    expect(readWarnings(receipt), isEmpty);
    expect(
      readWarnings(
        ReceiptRead(
          items: const [
            ImportedItem(description: 'a', amount: 18500),
            ImportedItem(description: 'b', amount: 6200),
          ],
          total: 21700,
          date: today,
        ),
      ),
      ['Items 24.700 ≠ total 21.700'],
    );
    expect(
      readWarnings(
        const ReceiptRead(items: [ImportedItem(description: 'a', amount: 1)]),
      ),
      ['Total not found', 'Date not found, using today'],
    );
    expect(
      readWarnings(PaymentRead(source: SourceApp.other, amount: 1, date: today)),
      ['Merchant not found'],
    );
    expect(readWarnings(const UnreadableImage()), isEmpty);
  });

  test('amountsByDate: pengeluaran dan transfer pada tanggal diminta', () async {
    await save('2026-12-19', 3500);
    await save('2026-12-19', 3500);
    await save('2026-12-19', 9000, type: 'transfer');
    await save('2026-12-19', 7000, type: 'income');
    await save('2026-12-20', 1000);
    expect(await dao.amountsByDate({'2026-12-19', '2026-12-21'}), {
      '2026-12-19': {3500.0, 9000.0},
    });
    expect(await dao.amountsByDate({}), isEmpty);
  });

  test('countsByDate: hitungan per tanggal, jenis, dan nominal', () async {
    await save('2026-12-19', 3500);
    await save('2026-12-19', 3500);
    await save('2026-12-19', 3500, type: 'income');
    await save('2026-12-19', 9000, type: 'transfer');
    await save('2026-12-19', 500, type: 'adjustment');
    await save('2026-12-20', 1000);
    expect(await dao.countsByDate({'2026-12-19', '2026-12-21'}), {
      (date: '2026-12-19', type: 'expense', amount: 3500.0): 2,
      (date: '2026-12-19', type: 'income', amount: 3500.0): 1,
      (date: '2026-12-19', type: 'transfer', amount: 9000.0): 1,
    });
    expect(await dao.countsByDate({}), isEmpty);
  });

  test('recordedCounts menjumlahkan yang tersimpan dan isi sesi', () async {
    HistoryRow row(int day) => HistoryRow(
      description: 'a',
      amount: 1,
      date: DateTime(2026, 12, day),
      flow: HistoryFlow.outgoing,
    );
    await save('2026-12-19', 3500);
    await save('2026-12-18', 3500);
    expect(
      await service.recordedCounts(
        [HistoryRead(rows: [row(19), row(20)]), jago],
        session: session([
          'kopi 3.500',
          '19/12/2026',
          'kopi 3.500',
          '+ gaji 3.500',
          'jago > gopay 3.500',
          'ramen',
        ]),
      ),
      {
        (date: '2026-12-19', type: 'expense', amount: 3500.0): 2,
        (date: '2026-12-19', type: 'income', amount: 3500.0): 1,
        (date: '2026-12-19', type: 'transfer', amount: 3500.0): 1,
      },
    );
  });

  group('kemungkinan dobel', () {
    test('belum pernah dicatat', () async {
      expect(await duplicates([jago, receipt]), isEmpty);
    });

    test('sudah tersimpan sebagai pengeluaran atau transfer', () async {
      await save('2026-12-19', 3500);
      expect(await duplicates([jago, receipt]), {0});
      await save('2026-12-23', 21700, type: 'transfer');
      expect(await duplicates([jago, receipt]), {0, 1});
    });

    test('tanggal lain atau pemasukan bukan dobel', () async {
      await save('2026-12-18', 3500);
      await save('2026-12-19', 3500, type: 'income');
      expect(await duplicates([jago]), isEmpty);
    });

    test('item struk ikut dibandingkan', () async {
      await save('2026-12-23', 6200);
      expect(await duplicates([receipt]), {0});
    });

    test('sudah ada di sesi pada tanggal yang sama', () async {
      expect(await duplicates([jago], lines: ['kopi 3.500']), isEmpty);
      expect(
        await duplicates([jago], lines: ['19/12/2026', 'kopi 3.500']),
        {0},
      );
      expect(
        await duplicates([jago], lines: ['19/12/2026', 'jago > gopay 3.500']),
        {0},
      );
      expect(
        await duplicates([jago], lines: ['19/12/2026', '+ gaji 3.500']),
        isEmpty,
      );
    });

    test('struk dan bukti bayar yang sama', () async {
      final payment = PaymentRead(
        source: SourceApp.other,
        amount: 21700,
        date: DateTime(2026, 12, 23),
      );
      expect(await duplicates([receipt, payment, jago]), {0, 1});
    });

    test('dua item sama dalam satu struk bukan dobel', () async {
      final r = ReceiptRead(
        items: const [
          ImportedItem(description: 'a', amount: 1000),
          ImportedItem(description: 'b', amount: 1000),
        ],
        date: DateTime(2026, 12, 23),
      );
      expect(await duplicates([r]), isEmpty);
    });

    test('tanpa tanggal dibandingkan dengan hari ini', () async {
      await save('2026-12-24', 5000);
      const r = PaymentRead(source: SourceApp.other, amount: 5000);
      expect(await duplicates([r]), {0});
    });
  });

  group('teks baris dan saran kategori', () {
    Future<List<String>> compose(ImageReadResult r, {int? accountId = 1}) async =>
        [
          for (final line in await service.compose(
            [
              for (final e in r.entries())
                ImportEntry(
                  date: r.date ?? today,
                  description: e.description,
                  amount: e.amount,
                  accountId: accountId,
                ),
            ],
            accounts: accounts,
            categories: await CategoryDao(db).getAll(),
          ))
            line.text,
        ];

    Future<String> line(ImportEntry entry) async => (await service.compose(
      [entry],
      accounts: accounts,
      categories: await CategoryDao(db).getAll(),
    )).single.text;

    test('pemasukan memakai kategori pemasukan dari riwayat', () async {
      await db.into(db.categories).insert(
        CategoriesCompanion.insert(
          id: const Value(3),
          name: 'Salary',
          type: 'income',
        ),
      );
      final entry = ImportEntry(
        date: today,
        description: 'budi santoso',
        amount: 14000,
        accountId: 1,
        kind: ImportKind.income,
      );
      await save('2026-12-01', 1, description: 'budi santoso', categoryId: 1);
      expect(await line(entry), '+ budi santoso 14.000 Jago');
      await save(
        '2026-12-01',
        1,
        type: 'income',
        description: 'budi santoso',
        categoryId: 3,
      );
      expect(await line(entry), '+ budi santoso 14.000 Jago Salary');
    });

    test('transfer mengikuti arah terhadap rekening gambar', () async {
      ImportEntry transfer(HistoryFlow flow) => ImportEntry(
        date: today,
        description: 'top up',
        amount: 200000,
        accountId: 1,
        otherAccountId: 2,
        kind: ImportKind.transfer,
        flow: flow,
      );
      expect(await line(transfer(HistoryFlow.outgoing)), 'Jago > GoPay 200.000');
      expect(await line(transfer(HistoryFlow.incoming)), 'GoPay > Jago 200.000');
    });

    test('tanpa riwayat', () async {
      expect(await compose(receipt), [
        '- sedaap aymbwg5s 15.500 Jago',
        '- tebs cool 330ml 6.200 Jago',
      ]);
      expect(await compose(jago, accountId: null), [
        '- alfamart mangkan 3.500',
      ]);
    });

    test('pernah dicatat', () async {
      await save('2026-12-01', 1, description: 'TEBS COOL 330ML', categoryId: 1);
      expect(await compose(receipt), [
        '- sedaap aymbwg5s 15.500 Jago',
        '- tebs cool 330ml 6.200 Jago Snack',
      ]);
    });

    test('xN: keterangan lengkap didahulukan, lalu tanpa xN', () async {
      const r = ReceiptRead(
        items: [ImportedItem(description: 'indomie x3', amount: 9300)],
      );
      await save('2026-12-01', 1, description: 'indomie', categoryId: 1);
      expect(await compose(r), ['- indomie x3 9.300 Jago Snack']);
      await save('2026-12-02', 1, description: 'indomie x3', categoryId: 2);
      expect(await compose(r), ['- indomie x3 9.300 Jago Meal']);
    });

    test('kategori arsip tidak disarankan', () async {
      await save('2026-12-01', 1, description: 'tebs cool 330ml', categoryId: 1);
      await (db.update(db.categories)..where((c) => c.id.equals(1))).write(
        const CategoriesCompanion(isArchived: Value(true)),
      );
      expect((await compose(receipt)).last, '- tebs cool 330ml 6.200 Jago');
    });

    test('Total only menjadi satu pengeluaran alfamart', () {
      final e = receipt.entries(totalOnly: true).single;
      expect((e.description, e.amount), ('alfamart', 21700.0));
      const noTotal = ReceiptRead(
        items: [ImportedItem(description: 'a', amount: 1000)],
      );
      expect(noTotal.entries(totalOnly: true).single.description, 'a');
    });
  });
}
