import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/settings/presentation/states/settings_summary.dart';
import 'package:flutter_test/flutter_test.dart';

SalaryPeriodModel _p(int id, String name, String s, String e) =>
    SalaryPeriodModel(id: id, name: name, startDate: s, endDate: e);

CategoryModel _c(int id, String type) =>
    CategoryModel(id: id, name: 'c$id', type: type);

void main() {
  final today = DateTime(2026, 12, 17);

  group('periodsSummary', () {
    test('periode aktif', () {
      final periods = [
        for (var i = 0; i < 11; i++)
          _p(i, 'P$i', '2025-0${i % 9 + 1}-01', '2025-0${i % 9 + 1}-28'),
        _p(99, 'Dec 2026', '2026-12-01', '2026-12-31'),
      ];
      expect(periodsSummary(periods, today), 'Dec 2026 active · 12 total');
    });

    test('periode tumpang tindih memilih startDate paling akhir', () {
      final periods = [
        _p(1, 'Early Dec', '2026-12-01', '2026-12-31'),
        _p(2, 'Late Dec', '2026-12-10', '2027-01-09'),
      ];
      expect(periodsSummary(periods, today), 'Late Dec active · 2 total');
    });

    test('tanpa periode aktif', () {
      final periods = [
        _p(1, 'A', '2026-01-01', '2026-01-31'),
        _p(2, 'B', '2026-02-01', '2026-02-28'),
        _p(3, 'C', '2026-03-01', '2026-03-31'),
      ];
      expect(periodsSummary(periods, today), 'No active period · 3 total');
    });

    test('kosong', () {
      expect(periodsSummary([], today), 'No periods yet');
    });

    test('null (loading/error) menjadi --', () {
      expect(periodsSummary(null, today), '--');
    });
  });

  group('categoriesSummary', () {
    test('menghitung per jenis', () {
      final cats = [
        for (var i = 0; i < 9; i++) _c(i, 'expense'),
        for (var i = 9; i < 12; i++) _c(i, 'income'),
      ];
      expect(categoriesSummary(cats), '9 expense · 3 income');
    });

    test('arsip tidak dihitung', () {
      final cats = [
        for (var i = 0; i < 8; i++) _c(i, 'expense'),
        const CategoryModel(
          id: 8,
          name: 'old',
          type: 'expense',
          isArchived: true,
        ),
        for (var i = 9; i < 12; i++) _c(i, 'income'),
      ];
      expect(categoriesSummary(cats), '8 expense · 3 income');
    });

    test('null menjadi --', () {
      expect(categoriesSummary(null), '--');
    });
  });

  group('accountsSummary', () {
    test('dengan arsip', () {
      final accounts = [
        for (var i = 0; i < 5; i++)
          AccountModel(id: i, name: 'a$i', color: '#00000$i'),
        const AccountModel(id: 9, name: 'old', isArchived: true),
      ];
      final s = accountsSummary(accounts);
      expect(s.label, '5 active · 1 archived');
      expect(s.colors.length, 5);
    });

    test('tanpa arsip', () {
      final s = accountsSummary([
        const AccountModel(id: 1, name: 'a', color: '#FFFFFF'),
        const AccountModel(id: 2, name: 'b'),
      ]);
      expect(s.label, '2 active');
      expect(s.colors, ['#FFFFFF', null]);
    });

    test('null menjadi --', () {
      final s = accountsSummary(null);
      expect(s.label, '--');
      expect(s.colors, isEmpty);
    });
  });
}
