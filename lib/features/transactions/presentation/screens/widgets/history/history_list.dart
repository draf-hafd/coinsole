import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/widgets/app_error_view.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/transactions/domain/models/day_totals.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_actions.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_day_card.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_header.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_heatmap_card.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_skeleton.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_swipe_row.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';
import 'package:pixelarticons/pixel.dart';

class HistoryList extends ConsumerWidget {
  const HistoryList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(transactionsControllerProvider);
    final periodsLoading = ref.watch(
      salaryPeriodProvider.select((a) => !a.hasValue && !a.hasError),
    );
    if (periodsLoading) return const HistorySkeleton();
    return switch (async) {
      AsyncValue(:final value?) => _content(context, ref, value),
      AsyncValue(:final error?) => AppErrorView(
        failure: asFailure(error),
        onRetry: () => ref.invalidate(transactionsControllerProvider),
        fill: true,
      ),
      _ => const HistorySkeleton(),
    };
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    List<TransactionModel> transactions,
  ) {
    if (transactions.isEmpty) {
      return RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: () => ref.refresh(transactionsControllerProvider.future),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bottom = MediaQuery.paddingOf(context).bottom;
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(bottom: bottom),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(0, constraints.maxHeight - bottom),
                ),
                child: Center(
                  child: HistoryEmptyView(message: _emptyMessage(ref)),
                ),
              ),
            );
          },
        ),
      );
    }

    final notifier = ref.read(transactionsControllerProvider.notifier);
    final query = ref.watch(transactionSearchProvider).trim();
    final type = ref.watch(historyTypeFilterProvider);
    final searching = query.isNotEmpty || type != HistoryTypeFilter.all;

    final children = searching
        ? <Widget>[_searchCard(context, ref, transactions, query)]
        : _dayCards(context, ref, transactions);

    if (notifier.hasMore) {
      children.add(
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.section),
          child: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 300) {
          notifier.loadMore();
        }
        return false;
      },
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: () => ref.refresh(transactionsControllerProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            historyMargin,
            0,
            historyMargin,
            AppSpacing.bottomInset(context),
          ),
          children: children,
        ),
      ),
    );
  }

  List<Widget> _dayCards(
    BuildContext context,
    WidgetRef ref,
    List<TransactionModel> transactions,
  ) {
    final groups = <MapEntry<String, List<TransactionModel>>>[];
    for (final tx in transactions) {
      if (groups.isEmpty || groups.last.key != tx.transactionDate) {
        groups.add(MapEntry(tx.transactionDate, [tx]));
      } else {
        groups.last.value.add(tx);
      }
    }
    final fullTotals = ref
        .watch(dayTotalsProvider(dayTotalsKey(groups.map((g) => g.key))))
        .valueOrNull;
    final now = DateTime.now();

    final children = <Widget>[];
    for (var g = 0; g < groups.length; g++) {
      if (g > 0) children.add(const SizedBox(height: AppSpacing.s12));
      final group = groups[g];
      final totals = fullTotals?[group.key] ?? DayTotals.of(group.value);
      children.add(
        HistoryDayCard(
          title: historyDayTitle(group.key, now),
          total: historyTotalText(totals),
          highlight: g == 0,
          rows: [for (final tx in group.value) _row(context, ref, tx, false)],
        ),
      );
    }
    return children;
  }

  Widget _searchCard(
    BuildContext context,
    WidgetRef ref,
    List<TransactionModel> transactions,
    String query,
  ) {
    return HistoryDayCard(
      title: query.isEmpty ? 'SEARCH RESULTS' : 'SEARCH RESULTS · "$query"',
      rows: [for (final tx in transactions) _row(context, ref, tx, true)],
    );
  }

  Widget _row(
    BuildContext context,
    WidgetRef ref,
    TransactionModel tx,
    bool showDate,
  ) {
    return HistorySwipeRow(
      transaction: tx,
      showDate: showDate,
      confirmDelete: () => confirmHistoryDelete(context, tx),
      onDelete: () => deleteHistoryTransaction(context, ref, tx),
      onTap: () => openHistoryTransaction(context, ref, tx),
    );
  }
}

String _emptyMessage(WidgetRef ref) {
  final range = ref.read(rangeFilterProvider);
  final query = ref.read(transactionSearchProvider).trim();
  final type = ref.read(historyTypeFilterProvider);
  final searching = query.isNotEmpty || type != HistoryTypeFilter.all;
  if (!searching && historyActiveDay(range) != null) return 'No-spend day';
  return 'No transactions in this range';
}

class HistoryEmptyView extends StatelessWidget {
  const HistoryEmptyView({
    super.key,
    this.message = 'No transactions in this range',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Pixel.reciept, size: 64, color: AppColors.textMuted),
        const SizedBox(height: AppSpacing.section),
        Text(message, style: const TextStyle(color: AppColors.textMuted)),
      ],
    );
  }
}
