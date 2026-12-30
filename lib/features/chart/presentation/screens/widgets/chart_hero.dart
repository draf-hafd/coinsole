import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/core/widgets/app_receipt_dash.dart';
import 'package:coinsole/features/chart/application/services/chart_math.dart';
import 'package:coinsole/features/chart/domain/models/chart_data.dart';
import 'package:coinsole/features/chart/presentation/states/chart_state.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:pixelarticons/pixel.dart';

String chartRangeLabel(ChartFilter filter, ChartData data) {
  if (data.ranges.isEmpty) return '';
  final start = data.ranges.first.start;
  final end = data.ranges.last.end;
  if (!filter.isSalaryPeriod) {
    switch (filter.unit) {
      case ChartUnit.year:
        return '${start.year}';
      case ChartUnit.month:
        return DateFormat('MMM yyyy', 'en_US').format(start).toUpperCase();
      case ChartUnit.week:
        break;
    }
  }
  final fmt = DateFormat('d MMM', 'en_US');
  return '${fmt.format(start)} - ${fmt.format(end)}'.toUpperCase();
}

String chartSignedAmount(double value) {
  if (value.abs() < 0.5) return CurrencyFormatter.format(0);
  return '${value > 0 ? '+' : '-'}${CurrencyFormatter.format(value)}';
}

class ChartHero extends ConsumerWidget {
  const ChartHero({super.key, required this.data});

  final ChartData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(chartFilterProvider);
    final periods = filter.isSalaryPeriod
        ? ([...(ref.watch(salaryPeriodProvider).valueOrNull ?? const [])]
            ..sort((a, b) => a.startDate.compareTo(b.startDate)))
        : const <SalaryPeriodModel>[];
    final idx = filter.isSalaryPeriod
        ? periods.indexWhere((p) => p.id == filter.salaryPeriod!.id)
        : -1;
    void set(SalaryPeriodModel p) =>
        ref.read(chartFilterProvider.notifier).state = ChartFilter.period(p);

    final net = data.net;
    final save = chartSaveLabel(data.totalIncome, data.totalExpense);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 28),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'NET CASHFLOW · ',
                          key: const ValueKey('chart-hero-label'),
                          style: AppTextStyles.meta,
                        ),
                        if (filter.isSalaryPeriod)
                          _Arrow(
                            keyName: 'chart-prev-period',
                            label: 'Previous period',
                            icon: Pixel.chevronleft,
                            onTap: idx > 0 ? () => set(periods[idx - 1]) : null,
                          ),
                        Text(
                          chartRangeLabel(filter, data),
                          key: const ValueKey('chart-hero-range'),
                          style: AppTextStyles.meta,
                        ),
                        if (filter.isSalaryPeriod)
                          _Arrow(
                            keyName: 'chart-next-period',
                            label: 'Next period',
                            icon: Pixel.chevronright,
                            onTap: idx >= 0 && idx < periods.length - 1
                                ? () => set(periods[idx + 1])
                                : null,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (save != null) ...[
                const SizedBox(width: 8),
                Text(
                  save.text,
                  key: const ValueKey('chart-save-label'),
                  maxLines: 1,
                  style: AppTextStyles.meta.copyWith(
                    color: save.positive ? AppColors.income : AppColors.expense,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            chartSignedAmount(net),
            key: const ValueKey('chart-hero-net'),
            maxLines: 1,
            style: AppTextStyles.net.copyWith(
              color: net < -0.5 ? AppColors.expense : AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 14),
        const AppReceiptDash(),
        const SizedBox(height: 8),
        _LedgerRow(
          keyName: 'chart-ledger-income',
          label: 'Income',
          value: '+${CurrencyFormatter.format(data.totalIncome)}',
          color: AppColors.income,
        ),
        _LedgerRow(
          keyName: 'chart-ledger-expense',
          label: 'Expense',
          value: '-${CurrencyFormatter.format(data.totalExpense)}',
          color: AppColors.expense,
        ),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.keyName,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String keyName;
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: AppPressable(
        key: ValueKey(keyName),
        onTap: onTap,
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(
            icon,
            size: 12,
            color: onTap == null ? AppColors.border : AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({
    required this.keyName,
    required this.label,
    required this.value,
    required this.color,
  });

  final String keyName;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 23,
      child: Row(
        children: [
          Container(width: 6, height: 6, color: color),
          const SizedBox(width: 10),
          Text(
            label,
            style: AppTextStyles.bodyPrimary.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  value,
                  key: ValueKey(keyName),
                  maxLines: 1,
                  style: AppTextStyles.bodyPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
