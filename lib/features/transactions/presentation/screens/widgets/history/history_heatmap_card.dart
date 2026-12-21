import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/transactions/application/services/spend_heatmap.dart';
import 'package:coinsole/features/transactions/domain/models/spend_heatmap.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_header.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_heatmap_painter.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';

DateTime? historyActiveDay(RangeFilter range) {
  if (range.isSalaryPeriod || range.unit != RangeUnit.day) return null;
  return DateTime(range.anchor.year, range.anchor.month, range.anchor.day);
}

String historyAverageLegend(double average) => average <= 0
    ? 'Avg 0/spend day'
    : 'Avg -${CurrencyFormatter.compactBare(average)}/spend day';

String historyDayLegend(double expense, double average) {
  final amount = expense <= 0
      ? '0'
      : '-${CurrencyFormatter.compactBare(expense)}';
  final multiple = heatmapMultiple(expense, average);
  if (multiple == null) return amount;
  return '$amount · ${multiple.toStringAsFixed(1)}× avg';
}

class HistoryHeatmapCard extends ConsumerWidget {
  const HistoryHeatmapCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heat = ref.watch(spendHeatmapProvider).valueOrNull;
    final range = ref.watch(rangeFilterProvider);
    final active = historyActiveDay(range);
    final dayKey = active == null ? null : heatmapDateKey(active);
    final dayAsync = dayKey == null
        ? null
        : ref.watch(dayTotalsProvider(dayKey));
    final dayExpense = dayAsync != null && dayAsync.hasValue
        ? dayAsync.value![dayKey]?.expense ?? 0.0
        : null;

    final legend = heat == null
        ? ''
        : active != null && dayExpense != null
        ? historyDayLegend(dayExpense, heat.average)
        : historyAverageLegend(heat.average);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        historyMargin,
        AppSpacing.s4,
        historyMargin,
        0,
      ),
      child: Semantics(
        label: heat == null
            ? 'Spend intensity, loading'
            : 'Spend intensity, ${historyAverageLegend(heat.average)}',
        child: AppCard(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s12,
            AppSpacing.s16,
            AppSpacing.s12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'SPEND INTENSITY',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.meta,
                    ),
                  ),
                  Text('16 weeks', style: AppTextStyles.meta),
                ],
              ),
              _Grid(heat: heat, active: active),
              const SizedBox(height: AppSpacing.s8),
              _Legend(text: legend, neutral: active != null),
            ],
          ),
        ),
      ),
    );
  }
}

class _Grid extends ConsumerWidget {
  const _Grid({required this.heat, required this.active});

  final SpendHeatmap? heat;
  final DateTime? active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final window = heatmapWindow(today);
    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = heatmapCellSize(constraints.maxWidth);
        final painter = HeatmapPainter(
          heat: heat,
          activeDate: active,
          cell: cell,
          start: window.start,
          today: today,
          labelStyle: DefaultTextStyle.of(
            context,
          ).style.merge(AppTextStyles.micro),
        );
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            final hit = heatmapCellAt(
              details.localPosition.dx,
              details.localPosition.dy,
              cell: cell,
              gap: heatmapGap,
              left: heatmapLabelWidth,
              top: heatmapMonthZone,
            );
            if (hit == null || !painter.isDrawn(hit.col, hit.row)) return;
            ref.read(rangeFilterProvider.notifier).state = RangeFilter(
              unit: RangeUnit.day,
              anchor: heatmapDateOf(window.start, hit.col, hit.row),
            );
          },
          child: CustomPaint(
            key: const ValueKey('history-heatmap-grid'),
            size: Size(
              constraints.maxWidth,
              heatmapMonthZone + heatmapGridHeight(cell),
            ),
            painter: painter,
          ),
        );
      },
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.text, required this.neutral});

  final String text;
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 14,
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              key: const ValueKey('history-heatmap-legend'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.meta.copyWith(
                color: neutral ? AppColors.textSecondary : AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Text('low', style: AppTextStyles.micro),
          const SizedBox(width: 6),
          for (var i = 0; i < heatmapLevelColors.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Container(
              key: ValueKey('history-heatmap-legend-$i'),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: heatmapLevelColors[i],
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
          const SizedBox(width: 6),
          Text('high', style: AppTextStyles.micro),
        ],
      ),
    );
  }
}
