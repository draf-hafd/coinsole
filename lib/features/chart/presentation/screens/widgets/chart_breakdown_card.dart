import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_dither_bar.dart';
import 'package:coinsole/core/widgets/app_error_view.dart';
import 'package:coinsole/features/chart/presentation/screens/widgets/chart_toggle.dart';
import 'package:coinsole/features/chart/presentation/states/chart_state.dart';

class _Row {
  const _Row(this.name, this.color, this.total, this.percentage);

  final String name;
  final Color color;
  final double total;
  final double percentage;
}

String chartPercentText(double percentage) =>
    '${percentage.toStringAsFixed(1)}%';

class ChartBreakdownCard extends ConsumerWidget {
  const ChartBreakdownCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(chartBreakdownModeProvider);
    final accounts = ref.watch(expenseByAccountProvider);
    final categories = ref.watch(expenseByCategoryProvider);
    final active = mode == ChartBreakdownMode.account ? accounts : categories;

    if (active.hasError && !active.hasValue) {
      return AppErrorView(
        failure: asFailure(active.error),
        onRetry: () {
          ref.invalidate(expenseByAccountProvider);
          ref.invalidate(expenseByCategoryProvider);
        },
        compact: true,
      );
    }
    final accountRows = [
      for (final a in accounts.valueOrNull ?? const [])
        _Row(
          a.name,
          a.hasAccount ? AppColors.fromHex(a.colorHex) : AppColors.textMuted,
          a.total,
          a.percentage,
        ),
    ];
    final categoryRows = [
      for (final c in categories.valueOrNull ?? const [])
        _Row(
          c.name,
          c.hasCategory ? AppColors.fromHex(c.colorHex) : AppColors.textMuted,
          c.total,
          c.percentage,
        ),
    ];
    if (accountRows.isEmpty && categoryRows.isEmpty) {
      return const SizedBox.shrink();
    }
    final rows = mode == ChartBreakdownMode.account
        ? accountRows
        : categoryRows;

    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'EXPENSE BREAKDOWN',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.meta,
                  ),
                ),
                const SizedBox(width: 8),
                ChartToggle<ChartBreakdownMode>(
                  keyPrefix: 'chart-breakdown',
                  selected: mode,
                  options: const [
                    ChartToggleOption(ChartBreakdownMode.account, 'Account'),
                    ChartToggleOption(ChartBreakdownMode.category, 'Category'),
                  ],
                  onChanged: (m) =>
                      ref.read(chartBreakdownModeProvider.notifier).state = m,
                ),
              ],
            ),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  mode == ChartBreakdownMode.account
                      ? 'No expenses with an account.'
                      : 'No expenses in this range.',
                  key: const ValueKey('chart-breakdown-empty'),
                  style: AppTextStyles.bodySecondary.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            for (final row in rows) ...[
              const SizedBox(height: 16),
              ChartBreakdownRow(
                name: row.name,
                color: row.color,
                total: row.total,
                percentage: row.percentage,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ChartBreakdownRow extends StatelessWidget {
  const ChartBreakdownRow({
    super.key,
    required this.name,
    required this.color,
    required this.total,
    required this.percentage,
  });

  final String name;
  final Color color;
  final double total;
  final double percentage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              key: const ValueKey('chart-breakdown-swatch'),
              width: 8,
              height: 8,
              color: color,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Rp ${CurrencyFormatter.compactBare(total)}',
              maxLines: 1,
              style: AppTextStyles.bodyPrimary,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: AppDitherBar(
                fraction: (percentage / 100).clamp(0.0, 1.0),
                color: color,
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 40,
              child: Text(
                chartPercentText(percentage),
                maxLines: 1,
                textAlign: TextAlign.right,
                style: AppTextStyles.bodySecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
