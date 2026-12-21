import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/features/categories/application/services/category_service.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';

/// All categories, including archived ones — history, charts and budget
/// progress still need their names and colors.
final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) {
  return ref.watch(categoryServiceProvider).list();
});

/// Categories that can still be picked for new data.
final activeCategoriesProvider =
    FutureProvider<List<CategoryModel>>((ref) async {
  final all = await ref.watch(categoriesProvider.future);
  return all.where((c) => !c.isArchived).toList();
});

/// Only active expense categories — convenience for filtered pickers.
final expenseCategoriesProvider =
    FutureProvider<List<CategoryModel>>((ref) async {
  final active = await ref.watch(activeCategoriesProvider.future);
  return active.where((c) => c.isExpense).toList();
});

/// Only active income categories.
final incomeCategoriesProvider =
    FutureProvider<List<CategoryModel>>((ref) async {
  final active = await ref.watch(activeCategoriesProvider.future);
  return active.where((c) => c.isIncome).toList();
});
