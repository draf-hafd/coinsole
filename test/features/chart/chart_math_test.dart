import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/features/chart/application/services/chart_math.dart';
import 'package:coinsole/features/chart/domain/models/chart_data.dart';

void main() {
  group('chartSaveLabel', () {
    test('rounds the saved percentage', () {
      final l = chartSaveLabel(12500000, 4982000)!;
      expect(l.text, '60% saved');
      expect(l.positive, isTrue);
      expect(chartSaveLabel(170920000, 113504000)!.text, '34% saved');
    });

    test('is overspent when net is negative', () {
      final l = chartSaveLabel(1000000, 1200000)!;
      expect(l.text, 'overspent');
      expect(l.positive, isFalse);
    });

    test('is empty without income', () {
      expect(chartSaveLabel(0, 500), isNull);
    });

    test('zero net is 0% saved', () {
      expect(chartSaveLabel(1000, 1000)!.text, '0% saved');
    });
  });

  group('chartAxisTicks', () {
    test('rounds to a tidy multiple', () {
      expect(chartAxisTicks(27000000), [0, 10000000, 20000000, 30000000]);
      expect(chartAxisTicks(9000000), [0, 4000000, 8000000, 12000000]);
    });

    test('uses steps of 1, 2, 4, 5 or 10 times a power of ten', () {
      expect(chartAxisTicks(3000000), [0, 1000000, 2000000, 3000000]);
      expect(chartAxisTicks(5400000), [0, 2000000, 4000000, 6000000]);
      expect(chartAxisTicks(10000000), [0, 4000000, 8000000, 12000000]);
      expect(chartAxisTicks(14000000), [0, 5000000, 10000000, 15000000]);
      expect(chartAxisTicks(800), [0, 400, 800, 1200]);
    });

    test('top tick always covers the maximum', () {
      for (final v in [1.0, 250.0, 999999.0, 4980000.0, 123456789.0]) {
        expect(chartAxisTicks(v).last, greaterThanOrEqualTo(v));
      }
    });

    test('falls back for zero', () {
      expect(chartAxisTicks(0), [0, 100000, 200000, 300000]);
    });
  });

  group('chartLabelEvery', () {
    test('shows every label when they fit', () {
      expect(chartLabelEvery(7, 300, 30), 1);
    });

    test('thins when labels do not fit', () {
      expect(chartLabelEvery(12, 240, 32), 2);
      expect(chartLabelEvery(12, 150, 32), 3);
    });

    test('guards empty input', () {
      expect(chartLabelEvery(0, 300, 30), 1);
      expect(chartLabelEvery(5, 0, 30), 1);
    });
  });

  group('chartBucketAt', () {
    test('maps taps to equal slots', () {
      expect(chartBucketAt(50, 50, 300, 3), 0);
      expect(chartBucketAt(149.9, 50, 300, 3), 0);
      expect(chartBucketAt(150, 50, 300, 3), 1);
      expect(chartBucketAt(249.9, 50, 300, 3), 1);
      expect(chartBucketAt(250, 50, 300, 3), 2);
      expect(chartBucketAt(350, 50, 300, 3), 2);
    });

    test('ignores taps outside the plot', () {
      expect(chartBucketAt(49.9, 50, 300, 3), isNull);
      expect(chartBucketAt(350.1, 50, 300, 3), isNull);
    });

    test('guards empty plot', () {
      expect(chartBucketAt(10, 0, 100, 0), isNull);
      expect(chartBucketAt(10, 0, 0, 3), isNull);
    });
  });

  group('chartInitialBucket', () {
    final ranges = <ChartBucketRange>[
      (start: DateTime(2026, 11, 25), end: DateTime(2026, 12, 1)),
      (start: DateTime(2026, 12, 2), end: DateTime(2026, 12, 8)),
      (start: DateTime(2026, 12, 9), end: DateTime(2026, 12, 15)),
      (start: DateTime(2026, 12, 16), end: DateTime(2026, 12, 22)),
      (start: DateTime(2026, 12, 23), end: DateTime(2026, 12, 24)),
    ];

    test('picks the bucket containing today', () {
      expect(chartInitialBucket(ranges, DateTime(2026, 12, 18, 14)), 3);
      expect(chartInitialBucket(ranges, DateTime(2026, 12, 2)), 1);
      expect(chartInitialBucket(ranges, DateTime(2026, 12, 24)), 4);
    });

    test('falls back to the last bucket when today is outside', () {
      expect(chartInitialBucket(ranges, DateTime(2027, 1, 5)), 4);
      expect(chartInitialBucket(ranges, DateTime(2026, 10, 1)), 4);
    });

    test('is zero when empty', () {
      expect(chartInitialBucket(const [], DateTime(2026, 12, 18)), 0);
    });
  });
}
