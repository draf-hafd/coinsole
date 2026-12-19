import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_day_card.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_header.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_row.dart';
import 'package:skeletonizer/skeletonizer.dart';

class HistorySkeleton extends StatelessWidget {
  const HistorySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    const placeholder = TransactionModel(
      id: 0,
      transactionDate: '2026-06-17',
      transactionType: 'expense',
      amount: 50000,
      categoryName: 'Category',
      description: 'Placeholder note',
    );

    return Skeletonizer(
      child: ListView(
        key: const ValueKey('history-skeleton'),
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          historyMargin,
          AppSpacing.s12,
          historyMargin,
          AppSpacing.bottomInset(context),
        ),
        children: [
          for (var g = 0; g < 2; g++) ...[
            if (g > 0) const SizedBox(height: AppSpacing.s12),
            HistoryDayCard(
              title: 'TODAY · 17 JUN',
              total: '-150.000',
              rows: [
                for (var i = 0; i < 3; i++)
                  const HistoryRow(transaction: placeholder),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
