import 'package:coinsole/features/salary_period/domain/active_period.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:flutter_test/flutter_test.dart';

SalaryPeriodModel _p(int id, String name, String start, String end) =>
    SalaryPeriodModel(id: id, name: name, startDate: start, endDate: end);

void main() {
  group('periodCovers & activePeriodFor', () {
    final dec = _p(1, 'December 2026', '2026-11-25', '2026-12-24');

    test('hari ini di tengah rentang', () {
      final today = DateTime(2026, 12, 17);
      expect(periodCovers(dec, today), isTrue);
      expect(activePeriodFor([dec], today), dec);
    });

    test('hari ini tepat di tanggal mulai', () {
      final today = DateTime(2026, 11, 25);
      expect(periodCovers(dec, today), isTrue);
      expect(activePeriodFor([dec], today), dec);
    });

    test('hari ini tepat di tanggal akhir', () {
      final today = DateTime(2026, 12, 24);
      expect(periodCovers(dec, today), isTrue);
      expect(activePeriodFor([dec], today), dec);
    });

    test('hari ini di luar semua rentang', () {
      final before = DateTime(2026, 11, 24);
      final after = DateTime(2026, 12, 25);
      expect(periodCovers(dec, before), isFalse);
      expect(periodCovers(dec, after), isFalse);
      expect(activePeriodFor([dec], before), isNull);
      expect(activePeriodFor([dec], after), isNull);
    });

    test('periode tumpang tindih memilih startDate terbesar tanpa peduli urutan', () {
      final a = _p(1, 'A', '2026-12-01', '2026-12-31');
      final b = _p(2, 'B', '2026-12-10', '2027-01-09');
      final c = _p(3, 'C', '2026-12-05', '2026-12-20');
      final today = DateTime(2026, 12, 15);

      expect(activePeriodFor([a, b, c], today), b);
      expect(activePeriodFor([b, c, a], today), b);
      expect(activePeriodFor([c, a, b], today), b);
    });
  });

  group('periodLengthDays', () {
    test('25 Nov - 24 Dec = 30 hari inklusif', () {
      final dec = _p(1, 'December 2026', '2026-11-25', '2026-12-24');
      expect(periodLengthDays(dec), 30);
    });
  });
}
