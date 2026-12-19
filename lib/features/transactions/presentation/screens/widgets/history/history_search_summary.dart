import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/features/transactions/domain/models/day_totals.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_day_card.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_header.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_range_dropdown.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';

String historySummaryRangeName(RangeFilter range) {
  final choice = HistoryRangeChoice.of(range);
  return choice == HistoryRangeChoice.all ? 'All time' : choice.label;
}

class HistorySearchSummary extends ConsumerWidget {
  const HistorySearchSummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(rangeFilterProvider);
    final items = ref.watch(transactionsControllerProvider).valueOrNull;
    final count = items?.length;
    final total = items == null ? null : DayTotals.of(items).net;
    return Padding(
      padding: const EdgeInsets.fromLTRB(historyMargin, 14, historyMargin, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              count == null
                  ? ''
                  : '$count ${count == 1 ? 'match' : 'matches'} in '
                        '${historySummaryRangeName(range)}',
              key: const ValueKey('history-summary-count'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySecondary.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            total == null ? '' : historySignedTotal(total),
            key: const ValueKey('history-summary-total'),
            maxLines: 1,
            style: AppTextStyles.bodySecondary,
          ),
        ],
      ),
    );
  }
}
