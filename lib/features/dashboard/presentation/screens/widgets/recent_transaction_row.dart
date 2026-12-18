import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/transaction_display.dart';

/// Baris dua lapis kartu RECENT: `judul · dd/MM` + `kategori · rekening`,
/// nominal bertanda tanpa `Rp` di kanan.
class RecentTransactionRow extends StatelessWidget {
  const RecentTransactionRow({super.key, required this.transaction});

  final TransactionModel transaction;

  String get _date {
    final parsed = DateTime.tryParse(transaction.transactionDate);
    return parsed == null
        ? transaction.transactionDate
        : DateFormat('dd/MM').format(parsed);
  }

  Color get _amountColor {
    if (transaction.isTransfer || transaction.isAdjustment) {
      return AppColors.textSecondary;
    }
    return transaction.isIncome ? AppColors.income : AppColors.textPrimary;
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = transactionSubtitle(transaction);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${transactionTitle(transaction)} · $_date',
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
            transactionAmountText(transaction),
            style: AppTextStyles.bodyStrong.copyWith(color: _amountColor),
          ),
        ],
      ),
    );
  }
}
