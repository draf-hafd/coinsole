import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/utils/today_provider.dart';
import 'package:coinsole/features/dashboard/application/services/dashboard_service.dart';
import 'package:coinsole/features/dashboard/domain/models/category_summary.dart';
import 'package:coinsole/features/dashboard/domain/models/transaction_summary.dart';
import 'package:coinsole/features/salary_period/domain/active_period.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/transactions/application/services/transaction_service.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_filter.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';

sealed class PeriodSelection {
  const PeriodSelection();
}

class AutoPeriod extends PeriodSelection {
  const AutoPeriod();
}

class AllPeriods extends PeriodSelection {
  const AllPeriods();
}

class SpecificPeriod extends PeriodSelection {
  const SpecificPeriod(this.period);
  final SalaryPeriodModel period;
}

final selectedPeriodProvider = StateProvider<PeriodSelection>(
  (ref) => const AutoPeriod(),
);

final balanceHiddenProvider = StateProvider<bool>((ref) => true);

final effectivePeriodProvider = FutureProvider<SalaryPeriodModel?>((ref) async {
  final selection = ref.watch(selectedPeriodProvider);
  switch (selection) {
    case AllPeriods():
      return null;
    case SpecificPeriod(:final period):
      final periods = await ref.watch(salaryPeriodProvider.future);
      for (final p in periods) {
        if (p.id == period.id) return p;
      }
      return period;
    case AutoPeriod():
      final periods = await ref.watch(salaryPeriodProvider.future);
      return activePeriodFor(periods, ref.watch(todayProvider));
  }
});

/// Periode yang ditampilkan Home bila sudah lewat, selain itu null. Satu
/// sumber untuk saldo akhir periode beserta labelnya dan tautan `History ›`.
final endedPeriodProvider = Provider<SalaryPeriodModel?>((ref) {
  final period = ref.watch(effectivePeriodProvider).valueOrNull;
  if (period == null) return null;
  final end = DateTime.parse(period.endDate);
  return ref.watch(todayProvider).isAfter(end) ? period : null;
});

final dashboardSummaryProvider = FutureProvider<TransactionSummary>((
  ref,
) async {
  ref.watch(transactionsRevisionProvider);
  final period = await ref.watch(effectivePeriodProvider.future);
  return ref.watch(dashboardServiceProvider).summary(period?.id);
});

final expensesByCategoryProvider = FutureProvider<List<CategorySummary>>((
  ref,
) async {
  ref.watch(transactionsRevisionProvider);
  final period = await ref.watch(effectivePeriodProvider.future);
  return ref.watch(dashboardServiceProvider).expensesByCategory(period?.id);
});

/// The latest few transactions for the effective period (dashboard preview).
final recentTransactionsProvider = FutureProvider<List<TransactionModel>>((
  ref,
) async {
  ref.watch(transactionsRevisionProvider);
  final period = await ref.watch(effectivePeriodProvider.future);
  return ref
      .watch(transactionServiceProvider)
      .list(TransactionFilter(salaryPeriodId: period?.id, limit: 3));
});

