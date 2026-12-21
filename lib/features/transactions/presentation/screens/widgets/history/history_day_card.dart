import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_receipt_dash.dart';
import 'package:coinsole/features/transactions/domain/models/day_totals.dart';

String historyDayTitle(String date, DateTime now) {
  final parsed = DateTime.tryParse(date);
  if (parsed == null) return date.toUpperCase();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(parsed.year, parsed.month, parsed.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) {
    return 'TODAY · ${DateFormat('d MMM').format(day).toUpperCase()}';
  }
  if (diff == 1) {
    return 'YESTERDAY · ${DateFormat('d MMM').format(day).toUpperCase()}';
  }
  return DateFormat('d MMM yyyy').format(day).toUpperCase();
}

String historySignedTotal(double net) {
  if (net.abs() < 0.5) return '0';
  final digits = CurrencyFormatter.input(net.abs());
  return '${net > 0 ? '+' : '-'}$digits';
}

String historyTotalText(DayTotals totals) => historySignedTotal(totals.net);

class HistoryDayCard extends StatelessWidget {
  const HistoryDayCard({
    super.key,
    required this.title,
    required this.rows,
    this.total,
    this.highlight = false,
  });

  final String title;
  final String? total;
  final bool highlight;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizing.radiusCard),
        child: AppCard(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s12,
            AppSpacing.s16,
            AppSpacing.s8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        key: const ValueKey('history-day-title'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.meta.copyWith(
                          color: highlight
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (total != null) ...[
                      const SizedBox(width: AppSpacing.s8),
                      Text(
                        total!,
                        key: const ValueKey('history-day-total'),
                        maxLines: 1,
                        style: AppTextStyles.bodySecondary.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const AppReceiptDash(),
              const SizedBox(height: AppSpacing.s10),
              ...rows,
            ],
          ),
        ),
      ),
    );
  }
}
