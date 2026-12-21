class CategoryExpense {
  final int? categoryId;
  final String name;
  final String? colorHex;
  final double total;
  final double percentage;

  const CategoryExpense({
    required this.categoryId,
    required this.name,
    required this.colorHex,
    required this.total,
    required this.percentage,
  });

  bool get hasCategory => categoryId != null;
}
