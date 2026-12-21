import 'package:coinsole/features/categories/domain/models/category_model.dart';

enum CategoryFilter { all, expense, income }

/// Hitungan kategori untuk label filter: `All` mencakup semua jenis (termasuk
/// `both`), sedangkan `Expense` dan `Income` menghitung jenis masing-masing.
({int all, int expense, int income}) categoryCounts(List<CategoryModel> list) {
  var expense = 0;
  var income = 0;
  for (final c in list) {
    if (c.type == 'expense') {
      expense++;
    } else if (c.type == 'income') {
      income++;
    }
  }
  return (all: list.length, expense: expense, income: income);
}

typedef CategoryGroup = ({
  String type,
  String label,
  List<CategoryModel> items,
});

/// Daftar grup kategori `(type, label, items)` yang tampak untuk [filter],
/// berurutan `expense`, `income`, `both`, dengan grup kosong dibuang.
/// Kartu `BOTH` hanya tampil pada tab [CategoryFilter.all].
List<CategoryGroup> visibleGroups(
  List<CategoryModel> list,
  CategoryFilter filter,
) {
  const definitions = [
    ('expense', 'EXPENSE'),
    ('income', 'INCOME'),
    ('both', 'BOTH'),
  ];

  final result = <CategoryGroup>[];
  for (final (type, prefix) in definitions) {
    if (filter == CategoryFilter.expense && type != 'expense') continue;
    if (filter == CategoryFilter.income && type != 'income') continue;
    final items = list.where((c) => c.type == type).toList();
    if (items.isEmpty) continue;
    result.add((
      type: type,
      label: '$prefix · ${items.length}',
      items: items,
    ));
  }
  return result;
}
