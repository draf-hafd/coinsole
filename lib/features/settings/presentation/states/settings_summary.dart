import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/salary_period/domain/active_period.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';

/// Sublabel `Salary Periods`. `--` bila data belum ada (null).
String periodsSummary(List<SalaryPeriodModel>? periods, DateTime today) {
  if (periods == null) return '--';
  if (periods.isEmpty) return 'No periods yet';
  final active = activePeriodFor(periods, today);
  if (active != null) {
    return '${active.name} active · ${periods.length} total';
  }
  return 'No active period · ${periods.length} total';
}

/// Sublabel `Categories`: `N expense · N income` kategori aktif. `--` bila data
/// null.
String categoriesSummary(List<CategoryModel>? categories) {
  if (categories == null) return '--';
  final active = categories.where((c) => !c.isArchived);
  final expense = active.where((c) => c.type == 'expense').length;
  final income = active.where((c) => c.type == 'income').length;
  return '$expense expense · $income income';
}

/// Sublabel `Accounts` dan warna (hex) rekening aktif untuk kotak warna.
({String label, List<String?> colors}) accountsSummary(
  List<AccountModel>? accounts,
) {
  if (accounts == null) return (label: '--', colors: const []);
  final active = accounts.where((a) => !a.isArchived).toList();
  final archived = accounts.length - active.length;
  final label = archived == 0
      ? '${active.length} active'
      : '${active.length} active · $archived archived';
  return (label: label, colors: [for (final a in active) a.color]);
}
