import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/features/transactions/application/services/spend_heatmap.dart';

void main() {
  group('heatmapWindow', () {
    test(
      'ends in the week of a Thursday and starts on a Monday 15 weeks back',
      () {
        final w = heatmapWindow(DateTime(2026, 12, 17));
        expect(w.start, DateTime(2026, 8, 31));
        expect(w.start.weekday, DateTime.monday);
        expect(w.weeks, 16);
        expect(heatmapDateOf(w.start, 15, 3), DateTime(2026, 12, 17));
      },
    );

    test('Monday today puts today in the last column, first row', () {
      final w = heatmapWindow(DateTime(2026, 12, 14));
      expect(heatmapDateOf(w.start, 15, 0), DateTime(2026, 12, 14));
    });

    test('Sunday today puts today in the last row of the last column', () {
      final w = heatmapWindow(DateTime(2026, 12, 20));
      expect(heatmapDateOf(w.start, 15, 6), DateTime(2026, 12, 20));
    });

    test('crosses a year boundary', () {
      final w = heatmapWindow(DateTime(2027, 1, 5));
      expect(w.start, DateTime(2026, 9, 21));
      expect(w.start.weekday, DateTime.monday);
      expect(heatmapDateOf(w.start, 15, 1), DateTime(2027, 1, 5));
    });

    test('ignores the time of day', () {
      expect(
        heatmapWindow(DateTime(2026, 12, 17, 23, 59)).start,
        heatmapWindow(DateTime(2026, 12, 17)).start,
      );
    });
  });

  group('heatmapLevel', () {
    test('zero spend is level 0', () {
      expect(heatmapLevel(0, 100000), 0);
    });

    test('splits at 50%, 100% and 200% of the average', () {
      expect(heatmapLevel(40000, 100000), 1);
      expect(heatmapLevel(80000, 100000), 2);
      expect(heatmapLevel(150000, 100000), 3);
      expect(heatmapLevel(250000, 100000), 4);
    });

    test('boundaries land in the upper bucket, except exactly 200%', () {
      expect(heatmapLevel(50000, 100000), 2);
      expect(heatmapLevel(100000, 100000), 3);
      expect(heatmapLevel(200000, 100000), 3);
      expect(heatmapLevel(200001, 100000), 4);
    });

    test('a zero average makes everything level 0', () {
      expect(heatmapLevel(500000, 0), 0);
    });
  });

  group('heatmapAverage', () {
    test('divides the window total by the number of spend days', () {
      final avg = heatmapAverage(
        {'2026-12-14': 100000, '2026-12-17': 200000},
        DateTime(2026, 12, 14),
        DateTime(2026, 12, 20),
      );
      expect(avg, 150000);
    });

    test('days without spending do not dilute the average', () {
      final daily = {
        for (var i = 0; i < 28; i++)
          heatmapDateKey(DateTime(2026, 9, 1 + i * 4)): 600000.0,
      };
      final window = heatmapWindow(DateTime(2026, 12, 20));
      final avg = heatmapAverage(daily, window.start, DateTime(2026, 12, 20));
      expect(avg, 600000);
      expect(heatmapLevel(600000, avg), 3);
    });

    test('ignores days outside the window and zero amounts', () {
      final avg = heatmapAverage(
        {
          '2026-12-01': 999999,
          '2026-12-14': 100000,
          '2026-12-15': 0,
          '2026-12-30': 5,
        },
        DateTime(2026, 12, 14),
        DateTime(2026, 12, 20),
      );
      expect(avg, 100000);
    });

    test('is zero without spending', () {
      expect(
        heatmapAverage(const {}, DateTime(2026, 8, 31), DateTime(2026, 12, 17)),
        0,
      );
    });
  });

  group('heatmapMultiple', () {
    test('rounds to one decimal', () {
      expect(heatmapMultiple(477000, 368000), 1.3);
      expect(heatmapMultiple(100000, 100000), 1.0);
    });

    test('is null without an average', () {
      expect(heatmapMultiple(477000, 0), isNull);
    });
  });

  group('heatmapCellAt', () {
    test('maps taps to columns and rows by pitch', () {
      ({int col, int row})? hit(double x, double y) =>
          heatmapCellAt(x, y, cell: 14, gap: 4, left: 20, top: 24);
      expect(hit(20, 24), (col: 0, row: 0));
      expect(hit(37.9, 41.9), (col: 0, row: 0));
      expect(hit(38, 24), (col: 1, row: 0));
      expect(hit(20 + 18 * 15 + 17, 24 + 18 * 6 + 17), (col: 15, row: 6));
    });

    test('the gap between squares belongs to the nearer pitch cell', () {
      final hit = heatmapCellAt(
        20 + 15,
        24 + 15,
        cell: 14,
        gap: 4,
        left: 20,
        top: 24,
      );
      expect(hit, (col: 0, row: 0));
    });

    test('taps outside the grid are ignored', () {
      ({int col, int row})? hit(double x, double y) =>
          heatmapCellAt(x, y, cell: 14, gap: 4, left: 20, top: 24);
      expect(hit(19, 30), isNull);
      expect(hit(30, 23), isNull);
      expect(hit(20 + 18 * 16, 30), isNull);
      expect(hit(30, 24 + 18 * 7), isNull);
    });
  });

  group('heatmapMonthLabels', () {
    test('labels the column that holds the first of each month', () {
      final labels = heatmapMonthLabels(DateTime(2026, 8, 31));
      expect(labels, {0: 'Sep', 4: 'Oct', 8: 'Nov', 13: 'Dec'});
    });

    test('drops the first label when the next month starts in column 1', () {
      final labels = heatmapMonthLabels(DateTime(2026, 8, 24));
      expect(labels.containsKey(0), isFalse);
      expect(labels[1], 'Sep');
    });

    test('crosses the year', () {
      final labels = heatmapMonthLabels(DateTime(2026, 9, 21));
      expect(labels.values, containsAllInOrder(['Oct', 'Nov', 'Dec', 'Jan']));
    });
  });
}
