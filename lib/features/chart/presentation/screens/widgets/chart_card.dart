import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/features/chart/application/services/chart_math.dart';
import 'package:coinsole/features/chart/domain/models/chart_data.dart';
import 'package:coinsole/features/chart/presentation/screens/widgets/chart_inspect_strip.dart';
import 'package:coinsole/features/chart/presentation/screens/widgets/chart_plot.dart';
import 'package:coinsole/features/chart/presentation/screens/widgets/chart_toggle.dart';
import 'package:coinsole/features/chart/presentation/states/chart_state.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';

class ChartCard extends ConsumerWidget {
  const ChartCard({super.key, required this.data});

  final ChartData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(chartViewProvider);
    final count = data.labels.length;
    final today = ref.watch(todayProvider);
    final picked = ref.watch(chartSelectedBucketProvider);
    final selected = (picked ?? chartInitialBucket(data.ranges, today)).clamp(
      0,
      count - 1,
    );
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(child: _Legend()),
                ChartToggle<ChartView>(
                  keyPrefix: 'chart-view',
                  gold: true,
                  selected: view,
                  options: const [
                    ChartToggleOption(ChartView.line, 'Line'),
                    ChartToggleOption(ChartView.bar, 'Bar'),
                  ],
                  onChanged: (v) =>
                      ref.read(chartViewProvider.notifier).state = v,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ChartInspectStrip(
              label: data.labels[selected],
              caption: selected < data.captions.length
                  ? data.captions[selected]
                  : '',
              income: data.income[selected],
              expense: data.expense[selected],
            ),
            const SizedBox(height: 10),
            ChartPlot(
              data: data,
              view: view,
              selected: selected,
              onSelect: (i) =>
                  ref.read(chartSelectedBucketProvider.notifier).state = i,
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 7, height: 7, color: AppColors.income),
        const SizedBox(width: 6),
        Text('In', style: AppTextStyles.bodySecondary),
        const SizedBox(width: 12),
        Container(width: 7, height: 7, color: AppColors.expense),
        const SizedBox(width: 6),
        Text('Out', style: AppTextStyles.bodySecondary),
      ],
    );
  }
}
