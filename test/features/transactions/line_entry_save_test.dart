import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/features/backup/application/auto_backup_coordinator.dart';
import 'package:coinsole/features/categories/data/datasources/category_dao.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_parser.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_resolver.dart';
import 'package:coinsole/features/transactions/application/services/transaction_service.dart';
import 'package:coinsole/features/transactions/data/datasources/transaction_dao.dart';
import 'package:coinsole/features/transactions/data/repositories/transaction_repository.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_filter.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';

class _BackupSpy implements AutoBackupCoordinator {
  int dirty = 0;

  @override
  Future<void> markDirty() async => dirty++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late AppDatabase db;
  late TransactionDao dao;
  late TransactionService service;

  const coffee = 1;
  const meal = 2;
  const salary = 3;
  const bca = 1;
  const gopay = 2;
  const jago = 3;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = TransactionDao(db);
    service = TransactionService(TransactionRepository(dao));
    Future<void> cat(int id, String name, String type) => db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(id: Value(id), name: name, type: type),
        );
    await cat(coffee, 'Coffee', 'expense');
    await cat(meal, 'Meal', 'expense');
    await cat(salary, 'Salary', 'income');
    for (final (id, name) in [(bca, 'BCA'), (gopay, 'GoPay'), (jago, 'Jago')]) {
      await db
          .into(db.accounts)
          .insert(AccountsCompanion.insert(id: Value(id), name: name));
    }
  });
  tearDown(() => db.close());

  Future<TransactionModel> add(
    String description, {
    int? categoryId = coffee,
    String type = 'expense',
    int accountId = bca,
  }) => dao.create(
    TransactionModel(
      id: 0,
      transactionDate: '2026-07-01',
      transactionType: type,
      amount: 10000,
      categoryId: categoryId,
      description: description,
      accountId: accountId,
    ),
  );

  Future<List<TransactionModel>> all() =>
      dao.getAll(const TransactionFilter(limit: 100));

  group('suggestCategoryIds', () {
    test('huruf besar/kecil dan spasi tepi tidak berpengaruh', () async {
      await add('  Kopi ');
      final r = await dao.suggestCategoryIds([(key: 'kopi', type: 'expense')]);
      expect(r, {'kopi|expense': coffee});
    });

    test('jenis harus sama', () async {
      await add('kopi');
      final r = await dao.suggestCategoryIds([(key: 'kopi', type: 'income')]);
      expect(r, isEmpty);
    });

    test('id terbesar menang', () async {
      await add('kopi', categoryId: coffee);
      await add('kopi', categoryId: meal);
      final r = await dao.suggestCategoryIds([(key: 'kopi', type: 'expense')]);
      expect(r['kopi|expense'], meal);
    });

    test(
      'kategori arsip dilewati, jatuh ke transaksi aktif sebelumnya',
      () async {
        await add('kopi', categoryId: meal);
        await add('kopi', categoryId: coffee);
        await CategoryDao(db).setArchived(coffee, archived: true);
        final r = await dao.suggestCategoryIds([
          (key: 'kopi', type: 'expense'),
        ]);
        expect(r, {'kopi|expense': meal});
      },
    );

    test('biaya admin tertaut tidak ikut', () async {
      final t = await dao.createTransfer(
        TransactionModel(
          id: 0,
          transactionDate: '2026-07-01',
          transactionType: 'transfer',
          amount: 100000,
          accountId: bca,
          toAccountId: gopay,
          description: 'kopi',
        ),
        fee: 2500,
      );
      expect(t.feeAmount, 2500);
      await db.customStatement(
        "UPDATE transactions SET description = 'kopi' WHERE linked_transaction_id IS NOT NULL",
      );
      final r = await dao.suggestCategoryIds([(key: 'kopi', type: 'expense')]);
      expect(r, isEmpty);
    });

    test('tanpa kategori tidak ikut', () async {
      await add('kopi', categoryId: null);
      final r = await dao.suggestCategoryIds([(key: 'kopi', type: 'expense')]);
      expect(r, isEmpty);
    });

    test('beberapa pasangan sekaligus', () async {
      await add('kopi');
      await add('gaji', categoryId: salary, type: 'income');
      final r = await dao.suggestCategoryIds([
        (key: 'kopi', type: 'expense'),
        (key: 'gaji', type: 'income'),
        (key: 'ramen', type: 'expense'),
      ]);
      expect(r, {'kopi|expense': coffee, 'gaji|income': salary});
    });

    test('kategori yang dihapus tidak lagi disarankan oleh resolver', () async {
      await add('kopi');
      await CategoryDao(db).delete(coffee);
      final suggestions = await dao.suggestCategoryIds([
        (key: 'kopi', type: 'expense'),
      ]);
      const parser = LineEntryParser();
      final session = const LineEntryResolver().resolve(
        [parser.parse('kopi 18k', today: DateTime(2026, 7, 1), accounts: [])],
        ResolveContext(
          today: DateTime(2026, 7, 1),
          accounts: buildAccountAliases([(id: bca, name: 'BCA')]),
          categories: await CategoryDao(db).getAll(),
          suggestedCategoryIds: suggestions,
        ),
      );
      expect(session.lines.single.issue, LineIssue.needCategory);
    });

    test('service meneruskan dan mengabaikan daftar kosong', () async {
      await add('kopi');
      expect(await service.suggestCategoryIds(const []), isEmpty);
      expect(
        await service.suggestCategoryIds([(key: 'kopi', type: 'expense')]),
        {'kopi|expense': coffee},
      );
    });
  });

  group('latestNonTransferAccountId', () {
    test('kosong', () async {
      expect(await dao.latestNonTransferAccountId(), isNull);
    });

    test('transaksi non-transfer terbaru', () async {
      await add('a', accountId: bca);
      await add('b', accountId: gopay);
      await dao.createTransfer(
        TransactionModel(
          id: 0,
          transactionDate: '2026-07-02',
          transactionType: 'transfer',
          amount: 1000,
          accountId: jago,
          toAccountId: bca,
        ),
        fee: 500,
      );
      expect(await service.latestNonTransferAccountId(), gopay);
    });
  });

  group('createBatch / saveEntries', () {
    EntryToSave expense(String desc, {double amount = 18000}) => EntryToSave(
      date: '2026-06-11',
      type: 'expense',
      amount: amount,
      accountId: gopay,
      categoryId: coffee,
      description: desc,
    );

    const income = EntryToSave(
      date: '2026-06-12',
      type: 'income',
      amount: 5000000,
      accountId: bca,
      categoryId: salary,
      description: 'gaji',
    );

    EntryToSave transfer({double fee = 0}) => EntryToSave(
      date: '2026-06-12',
      type: 'transfer',
      amount: 500000,
      accountId: bca,
      toAccountId: jago,
      fee: fee,
    );

    test('semua baris tersimpan dengan tanggal masing-masing', () async {
      final saved = await service.saveEntries([
        expense('kopi'),
        income,
        transfer(),
      ]);
      expect(saved, hasLength(3));
      final rows = await all();
      expect(rows, hasLength(3));
      expect(rows.map((r) => r.transactionDate).toSet(), {
        '2026-06-11',
        '2026-06-12',
      });
      expect(rows.where((r) => r.isIncome).single.categoryId, salary);
    });

    test('transfer dengan biaya admin tertaut', () async {
      await service.saveEntries([transfer(fee: 2500)]);
      final rows = await all();
      expect(rows, hasLength(2));
      final t = rows.singleWhere((r) => r.isTransfer);
      final fee = rows.singleWhere((r) => r.isAdminFee);
      expect(fee.linkedTransactionId, t.id);
      expect(fee.amount, 2500);
      expect(fee.categoryName, 'Admin Fee');
      expect(fee.accountId, bca);
    });

    test('transfer tanpa biaya admin', () async {
      await service.saveEntries([transfer()]);
      final rows = await all();
      expect(rows, hasLength(1));
      expect(rows.single.isTransfer, isTrue);
    });

    test('nol baris tidak menyimpan apa pun', () async {
      expect(await service.saveEntries(const []), isEmpty);
      expect(await all(), isEmpty);
    });

    test('gagal di tengah membatalkan semuanya', () async {
      await db.customStatement(
        'CREATE TRIGGER boom BEFORE INSERT ON transactions '
        "WHEN NEW.amount = 666 BEGIN SELECT RAISE(ABORT, 'boom'); END",
      );
      await expectLater(
        service.saveEntries([
          expense('kopi'),
          expense('gagal', amount: 666),
          expense('ramen'),
        ]),
        throwsA(isA<Failure>()),
      );
      expect(await all(), isEmpty);
    });

    test('validasi transfer menolak seluruh batch', () async {
      const bad = EntryToSave(
        date: '2026-06-12',
        type: 'transfer',
        amount: 1000,
        accountId: bca,
        toAccountId: bca,
      );
      await expectLater(
        service.saveEntries([expense('kopi'), bad]),
        throwsA(isA<Failure>()),
      );
      expect(await all(), isEmpty);
    });

    test('ingatan kategori setelah simpan', () async {
      await service.saveEntries([
        const EntryToSave(
          date: '2026-06-11',
          type: 'expense',
          amount: 25000,
          accountId: bca,
          categoryId: meal,
          description: 'Nasi Uduk',
        ),
      ]);
      final r = await service.suggestCategoryIds([
        (key: 'nasi uduk', type: 'expense'),
      ]);
      expect(r['nasi uduk|expense'], meal);
    });
  });

  group('controller.saveEntries', () {
    late ProviderContainer container;
    late _BackupSpy spy;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      spy = _BackupSpy();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          autoBackupCoordinatorProvider.overrideWithValue(spy),
        ],
      );
      container.listen(transactionsControllerProvider, (_, _) {});
      await container.read(transactionsControllerProvider.future);
    });

    tearDown(() => container.dispose());

    ResolvedSession session(List<String> lines) {
      const parser = LineEntryParser();
      final accounts = buildAccountAliases([
        (id: bca, name: 'BCA'),
        (id: gopay, name: 'GoPay'),
        (id: jago, name: 'Jago'),
      ]);
      final today = DateTime(2026, 7, 1);
      return const LineEntryResolver().resolve(
        [
          for (final l in lines)
            parser.parse(l, today: today, accounts: accounts),
        ],
        ResolveContext(
          today: today,
          accounts: accounts,
          categories: const [],
          suggestedCategoryIds: const {},
          userCategoryByLine: {
            for (var i = 0; i < lines.length; i++) i: coffee,
          },
        ),
      );
    }

    test('lima baris: markDirty sekali dan daftar dimuat ulang', () async {
      final result = await container
          .read(transactionsControllerProvider.notifier)
          .saveEntries(
            session(['a 1 bca', 'b 2', 'c 3', 'bca > jago 100k', 'd 4']),
          );
      expect(result.saved, 5);
      expect(result.remaining, isEmpty);
      expect(result.isFailure, isFalse);
      expect(spy.dirty, 1);
      expect(await all(), hasLength(5));
      expect(container.read(transactionsRevisionProvider), 1);
    });

    test('sebagian siap: sisanya dilaporkan', () async {
      final result = await container
          .read(transactionsControllerProvider.notifier)
          .saveEntries(session(['kopi 18k', 'ramen', 'bca 100k']));
      expect(result.saved, 1);
      expect(result.remaining.map((l) => l.issue), [
        LineIssue.noPrice,
        LineIssue.needDestination,
      ]);
      expect(spy.dirty, 1);
    });

    test('tidak ada baris siap: tidak menyimpan dan tidak menandai', () async {
      final result = await container
          .read(transactionsControllerProvider.notifier)
          .saveEntries(session(['ramen']));
      expect(result.saved, 0);
      expect(result.remaining, hasLength(1));
      expect(spy.dirty, 0);
      expect(await all(), isEmpty);
    });

    test('gagal: melaporkan kegagalan, tidak menandai', () async {
      await db.customStatement(
        'CREATE TRIGGER boom BEFORE INSERT ON transactions '
        "WHEN NEW.amount = 666000 BEGIN SELECT RAISE(ABORT, 'boom'); END",
      );
      final result = await container
          .read(transactionsControllerProvider.notifier)
          .saveEntries(session(['kopi 18k', 'gagal 666k', 'ramen 5']));
      expect(result.saved, 0);
      expect(result.isFailure, isTrue);
      expect(result.remaining, hasLength(3));
      expect(spy.dirty, 0);
      expect(await all(), isEmpty);
    });
  });
}
