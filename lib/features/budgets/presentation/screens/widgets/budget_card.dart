import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_dither_bar.dart';
import 'package:coinsole/core/widgets/app_expandable.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/budgets/domain/models/budget_progress.dart';
import 'package:coinsole/features/budgets/presentation/screens/widgets/budget_form_sheet.dart';
import 'package:coinsole/features/dashboard/presentation/screens/widgets/category_transactions_sheet.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:skeletonizer/skeletonizer.dart';

const _collapsedCount = 3;

class BudgetCard extends StatefulWidget {
  const BudgetCard({super.key, required this.items, required this.period});

  final List<BudgetProgress> items;
  final SalaryPeriodModel? period;

  @override
  State<BudgetCard> createState() => _BudgetCardState();
}

class _BudgetCardState extends State<BudgetCard> {
  bool _budgetedExpanded = false;
  bool _othersExpanded = false;

  @override
  Widget build(BuildContext context) {
    final period = widget.period;
    final budgeted = widget.items.where((i) => i.hasBudget).toList();
    final others = widget.items.where((i) => !i.hasBudget).toList();
    final canSet = period != null && budgeted.isEmpty;

    final sections = <Widget>[
      if (canSet)
        AppButton(
          label: 'SET BUDGET',
          icon: Pixel.plus,
          isFullWidth: true,
          onPressed: () => BudgetFormSheet.show(context, period: period),
        ),
      if (budgeted.isNotEmpty)
        _rows(
          budgeted,
          expanded: _budgetedExpanded,
          onToggle: () =>
              setState(() => _budgetedExpanded = !_budgetedExpanded),
        ),
      if (budgeted.isNotEmpty && others.isNotEmpty) ...[
        const Divider(height: 1, color: AppColors.surfaceVariant),
        Text('OTHER SPENDING', style: AppTextStyles.overlineLg),
      ],
      if (others.isNotEmpty)
        _rows(
          others,
          expanded: _othersExpanded,
          onToggle: () => setState(() => _othersExpanded = !_othersExpanded),
        ),
      if (widget.items.isEmpty)
        Text(
          'No expenses for this period.',
          style: AppTextStyles.bodyNormal.copyWith(color: AppColors.textMuted),
        ),
    ];

    final title = period == null
        ? 'Expenses by category'
        : budgeted.isEmpty
        ? 'Budget'
        : 'Budget · ${budgeted.length}';
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySecondary,
                  ),
                ),
                if (period != null && budgeted.isNotEmpty)
                  _EditAction(
                    onTap: () => BudgetFormSheet.show(context, period: period),
                  ),
              ],
            ),
            for (final section in sections) ...[
              const SizedBox(height: AppSpacing.section),
              section,
            ],
          ],
        ),
      ),
    );
  }

  Widget _rows(
    List<BudgetProgress> items, {
    required bool expanded,
    required VoidCallback onToggle,
  }) {
    final hidden = items.length - _collapsedCount;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, item) in items.take(_collapsedCount).indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.section),
          _row(item),
        ],
        if (hidden > 0) ...[
          AppExpandable(
            expanded: expanded,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in items.skip(_collapsedCount)) ...[
                  const SizedBox(height: AppSpacing.section),
                  _row(item),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.section),
          _MoreButton(
            label: expanded ? 'Show less' : 'Show $hidden more',
            expanded: expanded,
            onTap: onToggle,
          ),
        ],
      ],
    );
  }

  Widget _row(BudgetProgress item) {
    return AppPressable(
      onTap: () => CategoryTransactionsSheet.show(
        context,
        categoryId: item.categoryId,
        categoryName: item.name,
      ),
      child: item.hasBudget ? _BudgetRow(item: item) : _SpendingRow(item: item),
    );
  }
}

class BudgetCardSkeleton extends StatelessWidget {
  const BudgetCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeletonizer(
      child: BudgetCard(
        period: null,
        items: [
          BudgetProgress(
            categoryId: 0,
            name: 'Category',
            spent: 100000,
            share: 60,
          ),
          BudgetProgress(
            categoryId: 1,
            name: 'Category',
            spent: 50000,
            share: 30,
          ),
        ],
      ),
    );
  }
}

class _EditAction extends StatelessWidget {
  const _EditAction({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        child: Align(
          alignment: Alignment.centerRight,
          widthFactor: 1,
          child: Text('Edit ›', style: AppTextStyles.meta),
        ),
      ),
    );
  }
}

class _RowHeader extends StatelessWidget {
  const _RowHeader({required this.item, required this.amount});

  final BudgetProgress item;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            item.name,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyPrimary,
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Text(amount, style: AppTextStyles.bodyStrong),
      ],
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({required this.item});

  final BudgetProgress item;

  String get _percent {
    final rounded = (item.ratio! * 100).round();
    return '${item.ratio! < 1 && rounded > 99 ? 99 : rounded}%';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _RowHeader(
          item: item,
          amount:
              '${CurrencyFormatter.compactBare(item.spent)} / '
              '${CurrencyFormatter.compactBare(item.budget!)}',
        ),
        const SizedBox(height: AppSpacing.s6),
        Row(
          children: [
            Expanded(
              child: _Bar(
                id: item.categoryId,
                fraction: item.ratio!,
                color: item.isOver
                    ? AppColors.expense
                    : AppColors.fromHex(item.colorHex),
                pace: item.pace,
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            SizedBox(
              width: 34,
              child: Text(
                _percent,
                textAlign: TextAlign.right,
                style: AppTextStyles.meta.copyWith(
                  color: item.isOver
                      ? AppColors.expense
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        if (item.isOver) ...[
          const SizedBox(height: AppSpacing.s4),
          Text(
            'Over by ${CurrencyFormatter.format(item.overAmount)}',
            style: AppTextStyles.meta.copyWith(color: AppColors.expense),
          ),
        ],
      ],
    );
  }
}

class _SpendingRow extends StatelessWidget {
  const _SpendingRow({required this.item});

  final BudgetProgress item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _RowHeader(
          item: item,
          amount: CurrencyFormatter.compactBare(item.spent),
        ),
        const SizedBox(height: AppSpacing.s6),
        Row(
          children: [
            Expanded(
              child: _Bar(
                id: item.categoryId,
                fraction: item.share / 100,
                color: AppColors.fromHex(item.colorHex),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            SizedBox(
              width: 34,
              child: Text(
                '${item.share.toStringAsFixed(1)}%',
                textAlign: TextAlign.right,
                style: AppTextStyles.meta.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.id,
    required this.fraction,
    required this.color,
    this.pace,
  });

  final int id;
  final double fraction;
  final Color color;
  final double? pace;

  @override
  Widget build(BuildContext context) {
    return AppDitherBar(
      key: ValueKey('budget-bar-$id'),
      fraction: fraction,
      color: color,
      marker: pace,
    );
  }
}

class _MoreButton extends StatelessWidget {
  const _MoreButton({
    required this.label,
    required this.expanded,
    required this.onTap,
  });

  final String label;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: AppTextStyles.overlineLg.copyWith(
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.s4),
            AnimatedRotation(
              turns: expanded ? 0.5 : 0,
              duration: AppExpandable.duration,
              curve: Curves.easeOut,
              child: const Icon(
                Pixel.chevrondown,
                size: AppSizing.iconSm,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
