import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';

String chartInspectTitle(String label, String caption) {
  if (caption.isEmpty) return label;
  return caption.contains(label) ? caption : '$label · $caption';
}

String chartInspectAmount(double value, String sign) =>
    value <= 0 ? '0' : '$sign${CurrencyFormatter.compactBare(value)}';

class ChartInspectStrip extends StatelessWidget {
  const ChartInspectStrip({
    super.key,
    required this.label,
    required this.caption,
    required this.income,
    required this.expense,
  });

  final String label;
  final String caption;
  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('chart-inspect-strip'),
      height: 23,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      color: AppColors.surfaceVariant,
      child: Row(
        children: [
          Expanded(
            child: Text(
              chartInspectTitle(label, caption),
              key: const ValueKey('chart-inspect-title'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.meta.copyWith(color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 8),
          Text.rich(
            key: const ValueKey('chart-inspect-values'),
            maxLines: 1,
            TextSpan(
              style: AppTextStyles.meta,
              children: [
                TextSpan(
                  text: chartInspectAmount(income, '+'),
                  style: const TextStyle(color: AppColors.income),
                ),
                const TextSpan(text: ' · '),
                TextSpan(
                  text: chartInspectAmount(expense, '-'),
                  style: const TextStyle(color: AppColors.expense),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
