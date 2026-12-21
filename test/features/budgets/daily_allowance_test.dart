import 'package:coinsole/features/budgets/domain/models/daily_allowance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DailyAllowance.usedPercent', () {
    test('basis normal → spent / basis', () {
      const a = DailyAllowance(
        mode: AllowanceMode.current,
        basis: 10000000,
        spent: 6700000,
      );
      expect(a.usedPercent, closeTo(0.67, 1e-9));
    });

    test('melebihi 100% tidak dipotong', () {
      const a = DailyAllowance(
        mode: AllowanceMode.current,
        basis: 1000,
        spent: 1120,
      );
      expect(a.usedPercent, closeTo(1.12, 1e-9));
    });

    test('mode past tetap menghitung', () {
      const a = DailyAllowance(
        mode: AllowanceMode.past,
        basis: 1000,
        spent: 500,
      );
      expect(a.usedPercent, closeTo(0.5, 1e-9));
    });

    test('basis 0 → null', () {
      const a = DailyAllowance(mode: AllowanceMode.current, spent: 100);
      expect(a.usedPercent, isNull);
    });

    for (final mode in [
      AllowanceMode.noPeriod,
      AllowanceMode.upcoming,
      AllowanceMode.allPeriods,
    ]) {
      test('mode $mode → null', () {
        final a = DailyAllowance(mode: mode, basis: 1000, spent: 500);
        expect(a.usedPercent, isNull);
      });
    }
  });
}
