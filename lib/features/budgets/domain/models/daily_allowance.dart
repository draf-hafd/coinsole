import 'dart:math';

enum AllowanceMode { current, past, upcoming, noPeriod, allPeriods }

class DailyAllowance {
  final AllowanceMode mode;
  final double basis;
  final double income;
  final double spent;
  final double remaining;
  final int daysLeft;
  final int totalDays;
  final int dayIndex;
  final double? perDay;
  final double savingsTarget;
  final double savedNet;

  const DailyAllowance({
    required this.mode,
    this.basis = 0,
    this.income = 0,
    this.spent = 0,
    this.remaining = 0,
    this.daysLeft = 0,
    this.totalDays = 0,
    this.dayIndex = 0,
    this.perDay,
    this.savingsTarget = 0,
    this.savedNet = 0,
  });

  double get savings => [savingsTarget, savedNet, 0.0].reduce(max);

  bool get isOver => remaining < 0;

  /// Ada periode tetapi belum ada uangnya (gaji dan pemasukan nol), sehingga
  /// angka per hari, sisa, dan peringatan minus tidak bermakna.
  bool get hasNoMoney =>
      mode != AllowanceMode.noPeriod &&
      mode != AllowanceMode.allPeriods &&
      basis <= 0;

  double get elapsed => totalDays <= 0 ? 0 : dayIndex / totalDays;

  /// Persen pengeluaran terhadap basis (0.67 = 67%); tidak dipotong di 1.0.
  /// Null bila basis nol atau mode tanpa angka bermakna.
  double? get usedPercent {
    if (mode == AllowanceMode.noPeriod ||
        mode == AllowanceMode.upcoming ||
        mode == AllowanceMode.allPeriods ||
        basis <= 0) {
      return null;
    }
    return spent / basis;
  }
}
