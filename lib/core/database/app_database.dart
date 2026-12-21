import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'default_categories.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Categories,
    SalaryPeriods,
    Transactions,
    Accounts,
    Budgets,
    SavingsTargets,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Harus sebelum blok `from < 2`: adminFeeCategoryId() men-select
      // categories dan sudah mengharapkan kolom ini.
      if (from < 7) {
        await m.addColumn(categories, categories.isArchived);
      }
      if (from < 2) {
        await m.createTable(accounts);
        await m.addColumn(transactions, transactions.accountId);
        await m.addColumn(transactions, transactions.toAccountId);
        await m.addColumn(transactions, transactions.linkedTransactionId);
        final hasCategories = (await (select(
          categories,
        )..limit(1)).get()).isNotEmpty;
        if (hasCategories) {
          await adminFeeCategoryId();
        }
      }
      if (from == 2) {
        await m.addColumn(accounts, accounts.sortOrder);
      }
      if (from < 4) {
        await m.createTable(budgets);
      }
      if (from == 4) {
        await m.addColumn(budgets, budgets.pace);
      }
      if (from >= 2 && from < 6) {
        await m.addColumn(accounts, accounts.isSavings);
      }
      if (from < 6) {
        await m.createTable(savingsTargets);
      }
      if (from < 7) {
        await _purgeMissingCategories();
      }
    },
  );

  /// Kosongkan referensi ke kategori yang sudah tidak ada. ID kategori dipakai
  /// ulang, sehingga referensi yatim akan menempel ke kategori baru.
  Future<void> _purgeMissingCategories() async {
    await customUpdate(
      'UPDATE transactions SET category_id = NULL '
      'WHERE category_id NOT IN (SELECT id FROM categories)',
      updates: {transactions},
    );
    await customUpdate(
      'DELETE FROM budgets WHERE category_id NOT IN (SELECT id FROM categories)',
      updates: {budgets},
      updateKind: UpdateKind.delete,
    );
  }

  Future<void> seedDefaultCategoriesIfEmpty() async {
    final count = await customSelect(
      'SELECT COUNT(*) AS c FROM categories',
      readsFrom: {categories},
    ).getSingle();
    if (count.data['c'] as int > 0) return;

    await batch((b) {
      for (var i = 0; i < defaultCategories.length; i++) {
        final c = defaultCategories[i];
        b.insert(
          categories,
          CategoriesCompanion.insert(
            id: Value(i + 1),
            name: c.name,
            color: Value(c.color),
            type: c.type,
          ),
        );
      }
    });
  }

  /// Data awal untuk database kosong: kategori, rekening `Cash` dan `Bank`,
  /// serta periode bulan [today] tanpa gaji. Kategori kosong menandai data
  /// baru karena `Admin Fee` tidak bisa dihapus.
  Future<void> seedFirstRunData(DateTime today) async {
    await transaction(() async {
      final hasCategories = (await (select(
        categories,
      )..limit(1)).get()).isNotEmpty;
      if (hasCategories) return;

      await seedDefaultCategoriesIfEmpty();
      await batch((b) {
        b.insertAll(accounts, [
          AccountsCompanion.insert(
            name: 'Cash',
            color: const Value('#7D9B76'),
            sortOrder: const Value(0),
          ),
          AccountsCompanion.insert(
            name: 'Bank',
            color: const Value('#4A7C8C'),
            sortOrder: const Value(1),
          ),
        ]);
      });
      final date = DateFormat('yyyy-MM-dd', 'en_US');
      final first = DateTime(today.year, today.month);
      await into(salaryPeriods).insert(
        SalaryPeriodsCompanion.insert(
          name: DateFormat('MMM yyyy', 'en_US').format(first),
          startDate: date.format(first),
          endDate: date.format(DateTime(today.year, today.month + 1, 0)),
        ),
      );
    });
  }

  Future<int> adminFeeCategoryId() async {
    final existing =
        await (select(categories)
              ..where(
                (c) =>
                    c.name.equals(adminFeeCategoryName) &
                    c.type.equals('expense'),
              )
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) return existing.id;
    return into(categories).insert(
      CategoriesCompanion.insert(
        name: adminFeeCategoryName,
        color: const Value(adminFeeCategoryColor),
        type: 'expense',
      ),
    );
  }

  Future<void> replaceAll({
    required List<CategoriesCompanion> categories,
    required List<SalaryPeriodsCompanion> salaryPeriods,
    required List<TransactionsCompanion> transactions,
    List<AccountsCompanion> accounts = const [],
    List<BudgetsCompanion> budgets = const [],
    List<SavingsTargetsCompanion> savingsTargets = const [],
  }) async {
    await transaction(() async {
      await delete(this.savingsTargets).go();
      await delete(this.budgets).go();
      await delete(this.transactions).go();
      await delete(this.accounts).go();
      await delete(this.salaryPeriods).go();
      await delete(this.categories).go();
      await batch((b) {
        b.insertAll(
          this.categories,
          categories,
          mode: InsertMode.insertOrReplace,
        );
        b.insertAll(
          this.salaryPeriods,
          salaryPeriods,
          mode: InsertMode.insertOrReplace,
        );
        b.insertAll(this.accounts, accounts, mode: InsertMode.insertOrReplace);
        b.insertAll(
          this.transactions,
          transactions,
          mode: InsertMode.insertOrReplace,
        );
        b.insertAll(this.budgets, budgets, mode: InsertMode.insertOrReplace);
        b.insertAll(
          this.savingsTargets,
          savingsTargets,
          mode: InsertMode.insertOrReplace,
        );
      });
      await _purgeMissingCategories();
    });
  }

  Future<void> wipeAllData({DateTime? today}) async {
    await transaction(() async {
      await delete(savingsTargets).go();
      await delete(budgets).go();
      await delete(transactions).go();
      await delete(accounts).go();
      await delete(salaryPeriods).go();
      await delete(categories).go();
      await seedFirstRunData(today ?? DateTime.now());
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'coinsole.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
