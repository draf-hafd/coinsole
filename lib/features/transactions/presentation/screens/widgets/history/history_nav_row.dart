import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/transactions/application/services/spend_heatmap.dart';
import 'package:coinsole/features/transactions/domain/models/day_totals.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_header.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';
import 'package:pixelarticons/pixel.dart';

String historyRangeLabel(RangeFilter range) {
  final period = range.salaryPeriod;
  if (period == null) {
    if (range.unit == RangeUnit.day) {
      return DateFormat('EEE, d MMM yyyy').format(range.anchor);
    }
    return range.label;
  }
  final start = DateTime.tryParse(period.startDate);
  final end = DateTime.tryParse(period.endDate);
  if (start == null || end == null) return period.name;
  final fmt = DateFormat('d MMM');
  return '${fmt.format(start)} – ${fmt.format(end)}';
}

String historyNetText(double net) {
  if (net.abs() < 0.5) return '0';
  return '${net > 0 ? '+' : '-'}${CurrencyFormatter.compactBare(net)}';
}

String historyDayCountText(DayTotals totals) {
  final spent = totals.expense <= 0
      ? '0'
      : '-${CurrencyFormatter.input(totals.expense)}';
  return '${totals.count} tx · $spent';
}

class HistoryNavRow extends ConsumerWidget {
  const HistoryNavRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(rangeFilterProvider);
    final dayMode = range.unit == RangeUnit.day && !range.isSalaryPeriod;
    final totals = dayMode ? null : ref.watch(rangeTotalsProvider).valueOrNull;
    final dayKey = dayMode ? heatmapDateKey(range.anchor) : null;
    final dayAsync = dayKey == null
        ? null
        : ref.watch(dayTotalsProvider(dayKey));
    final dayTotals = dayAsync == null || !dayAsync.hasValue
        ? null
        : dayAsync.value![dayKey] ?? const DayTotals(income: 0, expense: 0);
    void set(RangeFilter r) => ref.read(rangeFilterProvider.notifier).state = r;

    VoidCallback? onPrev;
    VoidCallback? onNext;
    var showArrows = true;
    if (range.isSalaryPeriod) {
      final periods = _sortedPeriods(ref);
      final idx = periods.indexWhere((p) => p.id == range.salaryPeriod!.id);
      if (idx > 0) onPrev = () => set(RangeFilter.period(periods[idx - 1]));
      if (idx >= 0 && idx < periods.length - 1) {
        onNext = () => set(RangeFilter.period(periods[idx + 1]));
      }
    } else if (range.unit == RangeUnit.all) {
      showArrows = false;
    } else {
      onPrev = () => set(range.shifted(-1));
      onNext = () => set(range.shifted(1));
    }

    final net = totals?.net;
    final rightText = dayMode
        ? (dayTotals == null ? '' : historyDayCountText(dayTotals))
        : (net == null ? '' : historyNetText(net));
    return Padding(
      padding: const EdgeInsets.only(
        left: historyMargin - 14,
        right: historyMargin,
      ),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showArrows)
                    _Arrow(
                      key: const ValueKey('history-prev'),
                      icon: Pixel.chevronleft,
                      onTap: onPrev,
                    )
                  else
                    const SizedBox(width: 14, height: 44),
                  Flexible(
                    child: Text(
                      historyRangeLabel(range),
                      key: const ValueKey('history-range-label'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyPrimary,
                    ),
                  ),
                  if (showArrows)
                    _Arrow(
                      key: const ValueKey('history-next'),
                      icon: Pixel.chevronright,
                      onTap: onNext,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            rightText,
            key: const ValueKey('history-net'),
            maxLines: 1,
            style: AppTextStyles.bodySecondary,
          ),
        ],
      ),
    );
  }

  List<SalaryPeriodModel> _sortedPeriods(WidgetRef ref) {
    final list = ref.watch(salaryPeriodProvider).valueOrNull ?? const [];
    return [...list]..sort((a, b) => a.startDate.compareTo(b.startDate));
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Icon(
          icon,
          size: 16,
          color: onTap == null ? AppColors.textMuted : AppColors.textSecondary,
        ),
      ),
    );
  }
}
