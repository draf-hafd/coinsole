import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_view.dart';
import 'package:flutter_test/flutter_test.dart';

SalaryPeriodModel _p(int id, String name, String start, String end) =>
    SalaryPeriodModel(id: id, name: name, startDate: start, endDate: end);

void main() {
  final today = DateTime(2026, 12, 17);

  group('groupPeriods', () {
    test('periode aktif dikeluarkan dari grup tahun', () {
      final active = _p(1, 'December 2026', '2026-11-25', '2026-12-24');
      final nov = _p(2, 'November 2026', '2026-10-25', '2026-11-24');
      final result = groupPeriods([active, nov], today);

      expect(result.active, active);
      expect(result.groups.length, 1);
      expect(result.groups.single.periods, [nov]);
    });

    test('tahun diambil dari endDate, grup urut menurun, isi urut startDate menurun',
        () {
      final crossYear = _p(1, 'January 2026', '2025-12-25', '2026-01-24');
      final oct26 = _p(2, 'October 2026', '2026-09-25', '2026-10-24');
      final nov26 = _p(3, 'November 2026', '2026-10-25', '2026-11-24');
      final dec25 = _p(4, 'December 2025', '2025-11-25', '2025-12-24');

      final result = groupPeriods([dec25, crossYear, oct26, nov26], today);
      expect(result.active, isNull);
      expect(result.groups.map((g) => g.year).toList(), ['2026', '2025']);
      expect(
        result.groups.first.periods.map((p) => p.name).toList(),
        ['November 2026', 'October 2026', 'January 2026'],
      );
      expect(
        result.groups.last.periods.map((p) => p.name).toList(),
        ['December 2025'],
      );
    });

    test('allPast bernilai true bila semua endDate < today, false bila ada yang mendatang',
        () {
      final past = _p(1, 'Nov 2026', '2026-10-25', '2026-11-24');
      final future = _p(2, 'Jan 2027', '2026-12-25', '2027-01-24');
      final futureSameYear = _p(3, 'Late Dec', '2026-12-25', '2026-12-31');

      final r1 = groupPeriods([past, future], today);
      expect(r1.groups.firstWhere((g) => g.year == '2026').allPast, isTrue);
      expect(r1.groups.firstWhere((g) => g.year == '2027').allPast, isFalse);

      final r2 = groupPeriods([past, futureSameYear], today);
      expect(r2.groups.single.allPast, isFalse);
    });
  });

  group('defaultExpandedYear', () {
    test('memilih tahun berjalan bila ada, atau grup terbaru bila tidak ada', () {
      const g27 = PeriodYearGroup(year: '2027', periods: [], allPast: false);
      const g26 = PeriodYearGroup(year: '2026', periods: [], allPast: true);
      const g25 = PeriodYearGroup(year: '2025', periods: [], allPast: true);

      expect(defaultExpandedYear([g27, g26, g25], DateTime(2026, 12, 17)), '2026');
      expect(defaultExpandedYear([g26, g25], DateTime(2027, 1, 5)), '2026');
      expect(defaultExpandedYear(const [], DateTime(2026, 12, 17)), '');
    });
  });

  group('periodRangeLabel', () {
    test('menghasilkan 25 Nov – 24 Dec (en dash), termasuk lintas tahun', () {
      final dec = _p(1, 'December 2026', '2026-11-25', '2026-12-24');
      final jan = _p(2, 'January 2027', '2026-12-25', '2027-01-24');

      expect(periodRangeLabel(dec), '25 Nov \u2013 24 Dec');
      expect(periodRangeLabel(jan), '25 Dec \u2013 24 Jan');
    });
  });
}
