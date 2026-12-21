import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_error_view.dart';
import 'package:coinsole/features/chart/domain/models/chart_data.dart';
import 'package:coinsole/features/chart/presentation/screens/widgets/chart_breakdown_card.dart';
import 'package:coinsole/features/chart/presentation/screens/widgets/chart_card.dart';
import 'package:coinsole/features/chart/presentation/screens/widgets/chart_header.dart';
import 'package:coinsole/features/chart/presentation/screens/widgets/chart_hero.dart';
import 'package:coinsole/features/chart/presentation/states/chart_state.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ChartScreen extends ConsumerWidget {
  const ChartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chartAsync = ref.watch(chartProvider);

    return SafeArea(
      bottom: false,
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ChartHeader(),
            Expanded(child: _body(context, chartAsync, ref)),
          ],
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AsyncValue<ChartData> chartAsync,
    WidgetRef ref,
  ) {
    if (chartAsync.hasError && !chartAsync.hasValue) {
      return AppErrorView(
        failure: asFailure(chartAsync.error),
        onRetry: () => ref.invalidate(chartProvider),
        fill: true,
      );
    }
    final data = chartAsync.valueOrNull;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        chartMargin,
        4,
        chartMargin,
        AppSpacing.bottomInset(context),
      ),
      child: data == null
          ? const _ChartLoading()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ChartHero(data: data),
                const SizedBox(height: 16),
                if (!data.hasActivity)
                  const _CardMessage('No data for this range.')
                else ...[
                  ChartCard(data: data),
                  const SizedBox(height: 16),
                  const ChartBreakdownCard(),
                ],
              ],
            ),
    );
  }
}

class _ChartLoading extends StatelessWidget {
  const _ChartLoading();

  @override
  Widget build(BuildContext context) {
    return const Skeletonizer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SkeletonHero(),
          SizedBox(height: 16),
          _SkeletonCard(height: 220),
          SizedBox(height: 16),
          _SkeletonCard(height: 160),
        ],
      ),
    );
  }
}

class _SkeletonHero extends StatelessWidget {
  const _SkeletonHero();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text('NET CASHFLOW · PERIOD', style: AppTextStyles.meta),
        const SizedBox(height: 8),
        Text('+Rp 0.000.000', style: AppTextStyles.net),
        const SizedBox(height: 14),
        Text('Income', style: AppTextStyles.bodyPrimary),
        const SizedBox(height: 8),
        Text('Expense', style: AppTextStyles.bodyPrimary),
      ],
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: SizedBox(
        height: height,
        child: const ColoredBox(color: AppColors.surfaceVariant),
      ),
    );
  }
}

class _CardMessage extends StatelessWidget {
  const _CardMessage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: AppTextStyles.bodySecondary.copyWith(
            color: AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
