import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/features/chart/domain/models/account_expense.dart';
import 'package:coinsole/features/chart/domain/models/category_expense.dart';
import 'package:coinsole/features/chart/domain/models/chart_data.dart';

enum _Bucket { daily, weekly, monthly }

typedef _ChartRange = ({DateTime start, DateTime end, _Bucket bucket});

class ChartDao {
  ChartDao(this._db);

  final AppDatabase _db;

  static final _day = DateFormat('yyyy-MM-dd');
  static final _weekday = DateFormat('EEE', 'en_US');
  static final _dayCaption = DateFormat('EEE, d MMM', 'en_US');
  static final _dayMonth = DateFormat('d MMM', 'en_US');
  static final _monthShort = DateFormat('MMM', 'en_US');
  static final _monthYear = DateFormat('MMM yyyy', 'en_US');

  Future<ChartData> getChart({
    String? filter,
    int? salaryPeriodId,
    DateTime? today,
  }) async {
    final range = await _range(
      filter: filter,
      salaryPeriodId: salaryPeriodId,
      today: today,
    );
    return switch (range.bucket) {
      _Bucket.monthly => _monthly(range.start.year),
      _Bucket.weekly => _weekly(range.start, range.end),
      _Bucket.daily => _daily(range.start, range.end),
    };
  }

  Future<List<AccountExpense>> getExpenseByAccount({
    String? filter,
    int? salaryPeriodId,
    DateTime? today,
  }) async {
    final range = await _range(
      filter: filter,
      salaryPeriodId: salaryPeriodId,
      today: today,
    );
    final rows = await _rowsBetween(
      _day.format(range.start),
      _day.format(range.end),
    );
    final accounts = await _db.select(_db.accounts).get();
    final byId = {for (final a in accounts) a.id: a};

    final totals = <int?, double>{};
    for (final r in rows) {
      if (r.transactionType != 'expense') continue;
      totals[r.accountId] = (totals[r.accountId] ?? 0) + r.amount;
    }
    final grand = totals.values.fold<double>(0, (sum, v) => sum + v);

    return [
      for (final e in totals.entries)
        AccountExpense(
          accountId: e.key,
          name: e.key == null ? 'No account' : (byId[e.key]?.name ?? 'Unknown'),
          colorHex: byId[e.key]?.color,
          total: e.value,
          percentage: grand == 0 ? 0 : e.value / grand * 100,
        ),
    ];
  }

  Future<List<CategoryExpense>> getExpenseByCategory({
    String? filter,
    int? salaryPeriodId,
    DateTime? today,
  }) async {
    final range = await _range(
      filter: filter,
      salaryPeriodId: salaryPeriodId,
      today: today,
    );
    final rows = await _rowsBetween(
      _day.format(range.start),
      _day.format(range.end),
    );
    final categories = await _db.select(_db.categories).get();
    final byId = {for (final c in categories) c.id: c};

    final totals = <int?, double>{};
    for (final r in rows) {
      if (r.transactionType != 'expense') continue;
      totals[r.categoryId] = (totals[r.categoryId] ?? 0) + r.amount;
    }
    final grand = totals.values.fold<double>(0, (sum, v) => sum + v);

    return [
      for (final e in totals.entries)
        CategoryExpense(
          categoryId: e.key,
          name: e.key == null
              ? 'No category'
              : (byId[e.key]?.name ?? 'Unknown'),
          colorHex: byId[e.key]?.color,
          total: e.value,
          percentage: grand == 0 ? 0 : e.value / grand * 100,
        ),
    ];
  }

  Future<_ChartRange> _range({
    String? filter,
    int? salaryPeriodId,
    DateTime? today,
  }) async {
    final now = today ?? DateTime.now();
    final anchor = DateTime(now.year, now.month, now.day);

    if (salaryPeriodId != null) {
      final p = await (_db.select(
        _db.salaryPeriods,
      )..where((r) => r.id.equals(salaryPeriodId))).getSingleOrNull();
      if (p != null) {
        return (
          start: DateTime.parse(p.startDate),
          end: DateTime.parse(p.endDate),
          bucket: _Bucket.weekly,
        );
      }
    }

    switch (filter ?? 'month') {
      case 'week':
        final start = _shift(anchor, 1 - anchor.weekday);
        return (start: start, end: _shift(start, 6), bucket: _Bucket.daily);
      case 'year':
        return (
          start: DateTime(anchor.year, 1, 1),
          end: DateTime(anchor.year, 12, 31),
          bucket: _Bucket.monthly,
        );
      case 'month':
      default:
        return (
          start: DateTime(anchor.year, anchor.month, 1),
          end: DateTime(anchor.year, anchor.month + 1, 0),
          bucket: _Bucket.weekly,
        );
    }
  }

  Future<ChartData> _daily(DateTime start, DateTime end) async {
    final days = <DateTime>[];
    for (var d = start; !d.isAfter(end); d = _shift(d, 1)) {
      days.add(d);
    }
    return _bucketed(
      ranges: [for (final d in days) (start: d, end: d)],
      labels: [for (final d in days) _weekday.format(d)],
      captions: [for (final d in days) _dayCaption.format(d)],
    );
  }

  Future<ChartData> _weekly(DateTime start, DateTime end) async {
    final ranges = <ChartBucketRange>[];
    for (var s = start; !s.isAfter(end); s = _shift(s, 7)) {
      final e = _shift(s, 6);
      ranges.add((start: s, end: e.isAfter(end) ? end : e));
    }
    return _bucketed(
      ranges: ranges,
      labels: [for (var i = 0; i < ranges.length; i++) 'W${i + 1}'],
      captions: [for (final r in ranges) _rangeCaption(r.start, r.end)],
    );
  }

  Future<ChartData> _monthly(int year) async {
    final months = [for (var m = 1; m <= 12; m++) DateTime(year, m)];
    return _bucketed(
      ranges: [
        for (final m in months)
          (start: m, end: DateTime(m.year, m.month + 1, 0)),
      ],
      labels: [for (final m in months) _monthShort.format(m)],
      captions: [for (final m in months) _monthYear.format(m)],
    );
  }

  Future<ChartData> _bucketed({
    required List<ChartBucketRange> ranges,
    required List<String> labels,
    required List<String> captions,
  }) async {
    final rows = await _rowsBetween(
      _day.format(ranges.first.start),
      _day.format(ranges.last.end),
    );
    final income = List<double>.filled(ranges.length, 0);
    final expense = List<double>.filled(ranges.length, 0);
    final starts = [for (final r in ranges) _day.format(r.start)];
    final ends = [for (final r in ranges) _day.format(r.end)];
    for (final r in rows) {
      final isIncome = r.transactionType == 'income';
      if (!isIncome && r.transactionType != 'expense') continue;
      for (var i = 0; i < ranges.length; i++) {
        if (r.transactionDate.compareTo(starts[i]) < 0 ||
            r.transactionDate.compareTo(ends[i]) > 0) {
          continue;
        }
        (isIncome ? income : expense)[i] += r.amount;
        break;
      }
    }
    return ChartData(
      labels: labels,
      captions: captions,
      ranges: ranges,
      income: income,
      expense: expense,
    );
  }

  static DateTime _shift(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  static String _rangeCaption(DateTime start, DateTime end) {
    if (start == end) return _dayMonth.format(start);
    if (start.month == end.month && start.year == end.year) {
      return '${start.day}\u2013${_dayMonth.format(end)}';
    }
    return '${_dayMonth.format(start)}\u2013${_dayMonth.format(end)}';
  }

  Future<List<Transaction>> _rowsBetween(String start, String end) {
    return (_db.select(_db.transactions)
          ..where((t) => t.transactionDate.isBiggerOrEqualValue(start))
          ..where((t) => t.transactionDate.isSmallerOrEqualValue(end)))
        .get();
  }
}

final chartDaoProvider = Provider<ChartDao>(
  (ref) => ChartDao(ref.watch(appDatabaseProvider)),
);
