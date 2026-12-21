import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/domain/system_category.dart';
import 'package:coinsole/features/categories/presentation/states/category_view.dart';
import 'package:flutter_test/flutter_test.dart';

CategoryModel _c(int id, String name, String type) =>
    CategoryModel(id: id, name: name, type: type);

void main() {
  group('isSystemCategory', () {
    test('Admin Fee expense terdeteksi sistem, jenis/nama lain tidak', () {
      expect(isSystemCategory(_c(1, 'Admin Fee', 'expense')), isTrue);
      expect(isSystemCategory(_c(2, 'Admin Fee', 'income')), isFalse);
      expect(isSystemCategory(_c(3, 'Admin Fee', 'both')), isFalse);
      expect(isSystemCategory(_c(4, 'Coffee', 'expense')), isFalse);
    });
  });

  group('categoryCounts & visibleGroups', () {
    final sample = [
      _c(1, 'Salary', 'income'),
      _c(2, 'Bonus', 'both'),
      _c(3, 'Housing', 'expense'),
      _c(4, 'Meal', 'expense'),
    ];

    test('hitungan All mencakup both', () {
      final counts = categoryCounts(sample);
      expect(counts.all, 4);
      expect(counts.expense, 2);
      expect(counts.income, 1);
    });

    test('urutan grup pada All: expense, income, both', () {
      final groups = visibleGroups(sample, CategoryFilter.all);
      expect(groups.map((g) => g.type).toList(), ['expense', 'income', 'both']);
      expect(
        groups.map((g) => g.label).toList(),
        ['EXPENSE · 2', 'INCOME · 1', 'BOTH · 1'],
      );
    });

    test('filter Expense hanya mengembalikan grup expense', () {
      final groups = visibleGroups(sample, CategoryFilter.expense);
      expect(groups.length, 1);
      expect(groups.single.type, 'expense');
      expect(groups.single.label, 'EXPENSE · 2');
    });

    test('filter Income hanya mengembalikan grup income', () {
      final groups = visibleGroups(sample, CategoryFilter.income);
      expect(groups.length, 1);
      expect(groups.single.type, 'income');
      expect(groups.single.label, 'INCOME · 1');
    });

    test('grup kosong dibuang', () {
      final onlyExpense = [_c(1, 'Housing', 'expense')];
      expect(
        visibleGroups(onlyExpense, CategoryFilter.all)
            .map((g) => g.type)
            .toList(),
        ['expense'],
      );
      expect(visibleGroups(onlyExpense, CategoryFilter.income), isEmpty);
      expect(visibleGroups(const [], CategoryFilter.all), isEmpty);
    });
  });
}
