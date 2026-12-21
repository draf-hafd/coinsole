import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/features/categories/data/repositories/category_repository.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';

enum CategoryRemoval { deleted, archived }

/// Business logic for categories.
class CategoryService {
  CategoryService(this._repo);

  final CategoryRepository _repo;

  Future<List<CategoryModel>> list() => _repo.getAll();

  Future<bool> isUsed(int id) => _repo.isUsed(id);

  Future<CategoryModel> create({
    required String name,
    required String color,
    required String type,
  }) async {
    _rejectArchivedName(await _repo.getAll(), name);
    return _repo.create(name: name, color: color, type: type);
  }

  Future<CategoryModel> update({
    required int id,
    required String name,
    required String color,
    required String type,
  }) async {
    final all = await _repo.getAll();
    final current = all.where((c) => c.id == id).firstOrNull;
    // Hanya ganti nama yang dicek; mengubah warna atau jenis tetap boleh.
    if (current == null || _normalized(current.name) != _normalized(name)) {
      _rejectArchivedName(all, name);
    }
    return _repo.update(id: id, name: name, color: color, type: type);
  }

  /// Arsip bila sudah dipakai transaksi, selain itu hapus permanen.
  Future<CategoryRemoval> remove(int id) async {
    if (await _repo.isUsed(id)) {
      await _repo.setArchived(id, archived: true);
      return CategoryRemoval.archived;
    }
    await _repo.delete(id);
    return CategoryRemoval.deleted;
  }

  Future<void> restore(int id) => _repo.setArchived(id, archived: false);

  static String _normalized(String name) => name.trim().toLowerCase();

  void _rejectArchivedName(List<CategoryModel> all, String name) {
    for (final c in all) {
      if (c.isArchived && _normalized(c.name) == _normalized(name)) {
        throw Failure(message: '"${c.name}" is archived. Restore it instead.');
      }
    }
  }
}

final categoryServiceProvider = Provider<CategoryService>(
  (ref) => CategoryService(ref.watch(categoryRepositoryProvider)),
);
