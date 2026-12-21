import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/database/default_categories.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('seeds 10 expense and 2 income categories when empty', () async {
    await db.seedDefaultCategoriesIfEmpty();
    final rows = await db.select(db.categories).get();
    expect(rows.length, 12);
    expect(rows.where((c) => c.type == 'income').length, 2);
    expect(rows.where((c) => c.type == 'expense').length, 10);
    expect(rows.first.color, startsWith('#'));
    expect(rows.map((c) => c.name), [
      'Housing & Household',
      'Groceries',
      'Meals & Snacks',
      'Transport',
      'Selfcare & Health',
      'Shopping & Hobbies',
      'Digital & Subscriptions',
      'Family & Social',
      'Other',
      adminFeeCategoryName,
      'Salary',
      'Other Income',
    ]);
  });

  test('seed is idempotent', () async {
    await db.seedDefaultCategoriesIfEmpty();
    await db.seedDefaultCategoriesIfEmpty();
    final rows = await db.select(db.categories).get();
    expect(rows.length, 12);
  });

  test('adminFeeCategoryId returns the seeded Admin Fee category', () async {
    await db.seedDefaultCategoriesIfEmpty();
    final id = await db.adminFeeCategoryId();
    final row = await (db.select(db.categories)..where((c) => c.id.equals(id)))
        .getSingle();
    expect(row.name, adminFeeCategoryName);
    expect((await db.select(db.categories).get()).length, 12);
  });

  test('adminFeeCategoryId recreates the category when it was deleted',
      () async {
    await db.seedDefaultCategoriesIfEmpty();
    await (db.delete(db.categories)
          ..where((c) => c.name.equals(adminFeeCategoryName)))
        .go();
    final id = await db.adminFeeCategoryId();
    final row = await (db.select(db.categories)..where((c) => c.id.equals(id)))
        .getSingle();
    expect(row.name, adminFeeCategoryName);
    expect(row.type, 'expense');
    expect(row.color, adminFeeCategoryColor);
  });
}
