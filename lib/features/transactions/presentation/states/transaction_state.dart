import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/utils/today_provider.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/transactions/application/services/spend_heatmap.dart';
import 'package:coinsole/features/transactions/application/services/transaction_service.dart';
import 'package:coinsole/features/transactions/domain/models/day_totals.dart';
import 'package:coinsole/features/transactions/domain/models/spend_heatmap.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_filter.dart';

enum RangeUnit { day, week, month, year, all }

class RangeFilter {
  const RangeFilter({
    required this.unit,
    required this.anchor,
    this.salaryPeriod,
  });

  final RangeUnit unit;
  final DateTime anchor;

  final SalaryPeriodModel? salaryPeriod;

  bool get isSalaryPeriod => salaryPeriod != null;

  factory RangeFilter.now(RangeUnit unit) {
    final now = DateTime.now();
    return RangeFilter(
      unit: unit,
      anchor: DateTime(now.year, now.month, now.day),
    );
  }

  factory RangeFilter.period(SalaryPeriodModel period) => RangeFilter(
    unit: RangeUnit.all,
    anchor: DateTime(2000),
    salaryPeriod: period,
  );

  TransactionFilter toFilter({required int page, required int limit}) {
    if (salaryPeriod != null) {
      return TransactionFilter(
        salaryPeriodId: salaryPeriod!.id,
        page: page,
        limit: limit,
      );
    }
    if (unit == RangeUnit.all) {
      return TransactionFilter(page: page, limit: limit);
    }
    final (start, end) = bounds;
    return TransactionFilter(
      filter: 'custom',
      startDate: _fmt(start),
      endDate: _fmt(end),
      page: page,
      limit: limit,
    );
  }

  (DateTime, DateTime) get bounds {
    final a = DateTime(anchor.year, anchor.month, anchor.day);
    switch (unit) {
      case RangeUnit.day:
        return (a, a);
      case RangeUnit.week:
        final start = a.subtract(Duration(days: a.weekday - 1));
        return (start, start.add(const Duration(days: 6)));
      case RangeUnit.month:
        return (DateTime(a.year, a.month, 1), DateTime(a.year, a.month + 1, 0));
      case RangeUnit.year:
        return (DateTime(a.year, 1, 1), DateTime(a.year, 12, 31));
      case RangeUnit.all:
        return (a, a);
    }
  }

  RangeFilter shifted(int delta) {
    switch (unit) {
      case RangeUnit.day:
        return RangeFilter(
          unit: unit,
          anchor: DateTime(anchor.year, anchor.month, anchor.day + delta),
        );
      case RangeUnit.week:
        return RangeFilter(
          unit: unit,
          anchor: DateTime(anchor.year, anchor.month, anchor.day + 7 * delta),
        );
      case RangeUnit.month:
        return RangeFilter(
          unit: unit,
          anchor: DateTime(anchor.year, anchor.month + delta, 1),
        );
      case RangeUnit.year:
        return RangeFilter(
          unit: unit,
          anchor: DateTime(anchor.year + delta, 1, 1),
        );
      case RangeUnit.all:
        return this;
    }
  }

  static final DateTime entryDateMin = DateTime(2020);
  static final DateTime entryDateMax = DateTime(2100);

  DateTime get defaultEntryDate => entryDateFor(_todayFloor());

  DateTime entryDateFor(DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    final range = _entryBounds;
    if (range == null) return _clampToWindow(day);

    final (start, end) = range;
    if (day.isBefore(start)) return _clampToWindow(start);
    if (day.isAfter(end)) return _clampToWindow(end);
    return _clampToWindow(day);
  }

  (DateTime, DateTime)? get _entryBounds {
    final period = salaryPeriod;
    if (period != null) {
      final start = DateTime.tryParse(period.startDate);
      final end = DateTime.tryParse(period.endDate);
      if (start == null || end == null) return null;
      return (
        DateTime(start.year, start.month, start.day),
        DateTime(end.year, end.month, end.day),
      );
    }
    if (unit == RangeUnit.all) return null;
    return bounds;
  }

  static DateTime _clampToWindow(DateTime date) {
    if (date.isBefore(entryDateMin)) return entryDateMin;
    if (date.isAfter(entryDateMax)) return entryDateMax;
    return date;
  }

  static DateTime _todayFloor() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  String get label {
    if (salaryPeriod != null) return salaryPeriod!.name;
    final (start, end) = bounds;
    switch (unit) {
      case RangeUnit.day:
        return DateFormat('d MMM yyyy').format(start);
      case RangeUnit.week:
        return '${DateFormat('d MMM').format(start)} – '
            '${DateFormat('d MMM').format(end)}';
      case RangeUnit.month:
        return DateFormat('MMM yyyy').format(start);
      case RangeUnit.year:
        return DateFormat('yyyy').format(start);
      case RangeUnit.all:
        return 'All time';
    }
  }

  static String _fmt(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  @override
  bool operator ==(Object other) =>
      other is RangeFilter &&
      other.unit == unit &&
      other.anchor == anchor &&
      other.salaryPeriod?.id == salaryPeriod?.id;

  @override
  int get hashCode => Object.hash(unit, anchor, salaryPeriod?.id);
}

RangeFilter _dayRange(DateTime day) =>
    RangeFilter(unit: RangeUnit.day, anchor: day);

/// Bawaan: `Day` hari ini. Ikut pindah saat hari berganti selama rentangnya
/// masih hari ini yang lama.
final rangeFilterProvider = StateProvider<RangeFilter>((ref) {
  ref.listen(todayProvider, (previous, next) {
    if (previous == null || ref.controller.state != _dayRange(previous)) return;
    ref.controller.state = _dayRange(next);
  });
  return _dayRange(ref.read(todayProvider));
});

/// Hari yang dibuka sebelum pencarian memperluas rentangnya; null bila
/// pencarian tidak dimulai dari `Day` atau rentangnya diganti selama mencari.
final historySearchDayProvider = StateProvider<DateTime?>((ref) {
  ref.listen(rangeFilterProvider, (_, _) => ref.controller.state = null);
  ref.listen(todayProvider, (previous, next) {
    if (previous != null && ref.controller.state == previous) {
      ref.controller.state = next;
    }
  });
  return null;
});

enum HistoryTypeFilter { all, expense, income, transfer }

final historySearchOpenProvider = StateProvider<bool>((ref) => false);

final historyTypeFilterProvider = StateProvider<HistoryTypeFilter>(
  (ref) => HistoryTypeFilter.all,
);

final rangeTotalsProvider = FutureProvider.autoDispose<DayTotals>((ref) {
  final range = ref.watch(rangeFilterProvider);
  ref.watch(transactionsRevisionProvider);
  return ref
      .watch(transactionServiceProvider)
      .totals(range.toFilter(page: 1, limit: 1));
});

String dayTotalsKey(Iterable<String> dates) =>
    (dates.toSet().toList()..sort()).join(',');

final dayTotalsProvider = FutureProvider.autoDispose
    .family<Map<String, DayTotals>, String>((ref, key) {
      ref.watch(transactionsRevisionProvider);
      return ref
          .watch(transactionServiceProvider)
          .dayTotals(key.isEmpty ? const [] : key.split(','));
    });

/// Free-text search query. Empty string means "no search" (normal pagination).
/// When non-empty, the controller loads every transaction in the active range
/// and filters locally by description / category name.
final transactionSearchProvider = StateProvider<String>((ref) => '');

/// Bumped after every successful create / edit / delete. Read models shown
/// outside the Transactions tab (dashboard, chart) watch it so a save made
/// from the navbar's + button on any tab shows up there right away.
final transactionsRevisionProvider = StateProvider<int>((ref) => 0);

final spendHeatmapProvider = FutureProvider.autoDispose<SpendHeatmap>((
  ref,
) async {
  final today = ref.watch(todayProvider);
  ref.watch(transactionsRevisionProvider);
  final window = heatmapWindow(today);
  final daily = await ref
      .watch(transactionServiceProvider)
      .dailyExpense(heatmapDateKey(window.start), heatmapDateKey(today));
  return SpendHeatmap(
    start: window.start,
    today: today,
    daily: daily,
    average: heatmapAverage(daily, window.start, today),
  );
});
