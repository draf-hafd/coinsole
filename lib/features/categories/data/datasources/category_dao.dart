import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';

class CategoryDao {
  CategoryDao(this._db);

  final AppDatabase _db;

  Future<List<CategoryModel>> getAll() async {
    final rows = await _db.select(_db.categories).get();
    return rows.map(_toModel).toList();
  }

  Future<CategoryModel> create({
    required String name,
    required String color,
    required String type,
  }) async {
    final id = await _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            name: name,
            color: Value(color),
            type: type,
          ),
        );
    return CategoryModel(id: id, name: name, color: color, type: type);
  }

  Future<CategoryModel> update({
    required int id,
    required String name,
    required String color,
    required String type,
  }) async {
    await (_db.update(_db.categories)..where((t) => t.id.equals(id))).write(
      CategoriesCompanion(
        name: Value(name),
        color: Value(color),
        type: Value(type),
      ),
    );
    return CategoryModel(id: id, name: name, color: color, type: type);
  }

  /// Dipakai = ada transaksi berkategori [id].
  Future<bool> isUsed(int id) async {
    final row = await (_db.select(_db.transactions)
          ..where((t) => t.categoryId.equals(id))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  Future<void> setArchived(int id, {required bool archived}) async {
    await (_db.update(_db.categories)..where((t) => t.id.equals(id))).write(
      CategoriesCompanion(isArchived: Value(archived)),
    );
  }

  Future<void> delete(int id) async {
    await _db.transaction(() async {
      await (_db.delete(_db.budgets)..where((b) => b.categoryId.equals(id)))
          .go();
      await (_db.delete(_db.categories)..where((t) => t.id.equals(id))).go();
    });
  }

  CategoryModel _toModel(Category row) => CategoryModel(
        id: row.id,
        name: row.name,
        color: row.color,
        type: row.type,
        isArchived: row.isArchived,
      );
}

final categoryDaoProvider = Provider<CategoryDao>(
  (ref) => CategoryDao(ref.watch(appDatabaseProvider)),
);
