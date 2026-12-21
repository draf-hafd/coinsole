import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/features/categories/data/datasources/category_dao.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';

class CategoryRepository {
  CategoryRepository(this._dao);

  final CategoryDao _dao;

  Future<List<CategoryModel>> getAll() => _dao.getAll();

  Future<CategoryModel> create({
    required String name,
    required String color,
    required String type,
  }) => _dao.create(name: name, color: color, type: type);

  Future<CategoryModel> update({
    required int id,
    required String name,
    required String color,
    required String type,
  }) => _dao.update(id: id, name: name, color: color, type: type);

  Future<bool> isUsed(int id) => _dao.isUsed(id);

  Future<void> setArchived(int id, {required bool archived}) =>
      _dao.setArchived(id, archived: archived);

  Future<void> delete(int id) => _dao.delete(id);
}

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(ref.watch(categoryDaoProvider)),
);
