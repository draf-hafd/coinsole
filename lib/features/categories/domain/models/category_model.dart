/// A spending/income category — pure domain entity. No JSON.
class CategoryModel {
  final int id;
  final String name;
  final String? color;
  final String type; // "income" | "expense"
  final bool isArchived;

  const CategoryModel({
    required this.id,
    required this.name,
    this.color,
    required this.type,
    this.isArchived = false,
  });

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';
}
