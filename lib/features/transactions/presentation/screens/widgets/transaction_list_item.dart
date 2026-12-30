import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/transaction_display.dart';

class TransactionListItem extends StatelessWidget {
  const TransactionListItem({
    super.key,
    required this.transaction,
    this.onTap,
    this.perspectiveAccountId,
  });

  final TransactionModel transaction;
  final VoidCallback? onTap;
  final int? perspectiveAccountId;

  bool get _neutral => transaction.isTransfer || transaction.isAdjustment;

  String get _title => transactionTitle(transaction);

  String? get _subtitle => transactionSubtitle(transaction);

  String get _amountText => transactionAmountText(
    transaction,
    perspectiveAccountId: perspectiveAccountId,
  );

  @override
  Widget build(BuildContext context) {
    final barColor = _neutral
        ? AppColors.textMuted
        : AppColors.fromHex(transaction.categoryColor);
    final amountColor = _neutral
        ? AppColors.textPrimary
        : (transaction.isIncome ? AppColors.income : AppColors.expense);
    final subtitle = _subtitle;

    return AppPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: barColor),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyNormal.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        subtitle.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.overlineSm.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _amountText,
                    style: AppTextStyles.bodyNormal.copyWith(
                      fontWeight: FontWeight.w900,
                      color: amountColor,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    _formatDate(transaction.transactionDate),
                    style: AppTextStyles.overlineSm.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String date) {
    final parsed = DateTime.tryParse(date);
    if (parsed == null) return date;
    return DateFormat('d MMM').format(parsed).toUpperCase();
  }
}
