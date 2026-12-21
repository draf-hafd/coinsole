import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/features/backup/application/auto_backup_coordinator.dart';
import 'package:coinsole/features/budgets/presentation/states/budget_state.dart';
import 'package:coinsole/features/categories/application/services/category_service.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';

/// Glue between the category form and the service: creates a category, then
/// invalidates [categoriesProvider] so every consumer refetches. Throws
/// [Failure] on error for the caller (the form) to surface.
class CategoryController {
  CategoryController(this._ref);

  final Ref _ref;

  Future<void> create({
    required String name,
    required String color,
    required String type,
  }) async {
    await _ref
        .read(categoryServiceProvider)
        .create(name: name, color: color, type: type);
    _ref.invalidate(categoriesProvider);
    unawaited(_ref.read(autoBackupCoordinatorProvider).markDirty());
  }

  Future<void> update({
    required int id,
    required String name,
    required String color,
    required String type,
  }) async {
    await _ref
        .read(categoryServiceProvider)
        .update(id: id, name: name, color: color, type: type);
    _ref.invalidate(categoriesProvider);
    unawaited(_ref.read(autoBackupCoordinatorProvider).markDirty());
  }

  Future<bool> isUsed(int id) => _ref.read(categoryServiceProvider).isUsed(id);

  Future<CategoryRemoval> remove(int id) async {
    final result = await _ref.read(categoryServiceProvider).remove(id);
    _afterArchiveChange();
    return result;
  }

  Future<void> restore(int id) async {
    await _ref.read(categoryServiceProvider).restore(id);
    _afterArchiveChange();
  }

  void _afterArchiveChange() {
    _ref.invalidate(categoriesProvider);
    _ref.read(budgetsRevisionProvider.notifier).state++;
    unawaited(_ref.read(autoBackupCoordinatorProvider).markDirty());
  }
}

final categoryControllerProvider = Provider<CategoryController>(
  (ref) => CategoryController(ref),
);
