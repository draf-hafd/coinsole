import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/core/widgets/app_receipt_dash.dart';
import 'package:coinsole/features/dashboard/presentation/screens/widgets/recent_transaction_row.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Kartu RECENT gaya struk di Home: judul + `History ›`, garis putus-putus,
/// lalu baris transaksi. Hanya tampil; `History ›` membuka tab History.
class RecentTransactionsCard extends StatelessWidget {
  const RecentTransactionsCard({
    super.key,
    required this.items,
    this.onHistory,
  });

  final List<TransactionModel> items;
  final VoidCallback? onHistory;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('RECENT', style: AppTextStyles.bodySecondary),
                AppPressable(
                  onTap: onHistory,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 44,
                      minWidth: 44,
                    ),
                    child: Align(
                      alignment: Alignment.centerRight,
                      widthFactor: 1,
                      child: Text('History ›', style: AppTextStyles.meta),
                    ),
                  ),
                ),
              ],
            ),
            const AppReceiptDash(),
            const SizedBox(height: AppSpacing.s6),
            for (final tx in items) RecentTransactionRow(transaction: tx),
          ],
        ),
      ),
    );
  }
}

/// Placeholder rows for the loading skeleton.
class RecentTransactionsCardSkeleton extends StatelessWidget {
  const RecentTransactionsCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: RecentTransactionsCard(
        items: List.generate(
          3,
          (i) => TransactionModel(
            id: i,
            transactionDate: '2026-06-29',
            transactionType: 'expense',
            amount: 50000,
            categoryName: 'Category',
            description: 'Placeholder',
          ),
        ),
      ),
    );
  }
}
