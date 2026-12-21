import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_row.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/transaction_display.dart';

String historyReceiptAmount(TransactionModel tx) {
  final money = CurrencyFormatter.format(tx.amount.abs());
  if (tx.isTransfer) return money;
  if (tx.isAdjustment) return '${tx.amount < 0 ? '-' : '+'}$money';
  return '${tx.isIncome ? '+' : '-'}$money';
}

String historyReceiptSubtitle(TransactionModel tx) {
  return [
    ?transactionSubtitle(tx),
    historyShortDate(tx.transactionDate),
  ].join(' · ');
}

class HistoryDeletePreview extends StatelessWidget {
  const HistoryDeletePreview({super.key, required this.transaction});

  final TransactionModel transaction;

  @override
  Widget build(BuildContext context) {
    final neutral = transaction.isTransfer || transaction.isAdjustment;
    return Row(
      key: const ValueKey('history-delete-preview'),
      children: [
        Container(
          width: 6,
          height: 6,
          color: neutral
              ? AppColors.textMuted
              : AppColors.fromHex(transaction.categoryColor),
        ),
        const SizedBox(width: AppSpacing.s10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                transactionTitle(transaction),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyPrimary,
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                historyReceiptSubtitle(transaction),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.meta,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Text(
          historyReceiptAmount(transaction),
          maxLines: 1,
          style: AppTextStyles.bodyPrimary,
        ),
      ],
    );
  }
}
