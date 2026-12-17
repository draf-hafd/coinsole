import 'package:coinsole/core/database/default_categories.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';

/// Apakah [c] adalah kategori sistem (`Admin Fee` berjenis `expense`).
bool isSystemCategory(CategoryModel c) =>
    c.isExpense && c.name == adminFeeCategoryName;
