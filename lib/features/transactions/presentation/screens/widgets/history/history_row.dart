import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/transaction_display.dart';

String historyShortDate(String date) {
  final parsed = DateTime.tryParse(date);
  return parsed == null ? date : DateFormat('d MMM').format(parsed);
}

class HistoryRow extends StatelessWidget {
  const HistoryRow({
    super.key,
    required this.transaction,
    this.onTap,
    this.showDate = false,
  });

  final TransactionModel transaction;
  final VoidCallback? onTap;
  final bool showDate;

  bool get _neutral => transaction.isTransfer || transaction.isAdjustment;

  @override
  Widget build(BuildContext context) {
    final title = transactionTitle(transaction);
    final subtitle = transactionSubtitle(transaction);
    final dotColor = _neutral
        ? AppColors.textMuted
        : AppColors.fromHex(transaction.categoryColor);
    return AppPressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                key: const ValueKey('history-row-dot'),
                width: 6,
                height: 6,
                color: dotColor,
              ),
              const SizedBox(width: AppSpacing.s10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      showDate
                          ? '$title · ${historyShortDate(transaction.transactionDate)}'
                          : title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyPrimary,
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.meta,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Text(
                _amountText(transaction),
                maxLines: 1,
                style: AppTextStyles.bodyPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _amountText(TransactionModel tx) {
    final text = transactionAmountText(tx);
    return tx.isTransfer ? '→ $text' : text;
  }
}
