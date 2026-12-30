import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_dither_bar.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/budgets/domain/models/daily_allowance.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:skeletonizer/skeletonizer.dart';

const _mask = 'Rp ******';
const _maskBare = '******';

String _signed(double amount) {
  final formatted = CurrencyFormatter.format(amount);
  return amount < 0 ? '-$formatted' : formatted;
}

String _days(int count) => count == 1 ? '1 day' : '$count days';

/// Hero Home tanpa permukaan kartu: judul + hari, nominal + mata, subline,
/// bar hari dither (periode berjalan) dan baris ringkasan In/Out/Saved.
/// Periode yang sudah lewat menampilkan hasil akhirnya (`Period result`).
class AllowanceHeroCard extends ConsumerWidget {
  const AllowanceHeroCard({super.key, required this.allowance});

  final DailyAllowance allowance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: allowance.mode == AllowanceMode.noPeriod
          ? const _NoPeriod()
          : _Content(
              allowance: allowance,
              hidden: ref.watch(balanceHiddenProvider),
              onToggle: () => ref
                  .read(balanceHiddenProvider.notifier)
                  .update((hidden) => !hidden),
            ),
    );
  }
}

class AllowanceHeroSkeleton extends StatelessWidget {
  const AllowanceHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeletonizer(
      child: AllowanceHeroCard(
        allowance: DailyAllowance(
          mode: AllowanceMode.current,
          basis: 3000000,
          daysLeft: 30,
          totalDays: 30,
          dayIndex: 1,
          perDay: 100000,
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.allowance,
    required this.hidden,
    required this.onToggle,
  });

  final DailyAllowance allowance;
  final bool hidden;
  final VoidCallback onToggle;

  bool get _isAllPeriods => allowance.mode == AllowanceMode.allPeriods;

  bool get _showsSavings =>
      !_isAllPeriods && (allowance.savingsTarget > 0 || allowance.savedNet > 0);

  bool get _isOverNow =>
      !allowance.hasNoMoney &&
      allowance.mode == AllowanceMode.current &&
      allowance.isOver;

  bool get _isResult =>
      !allowance.hasNoMoney && allowance.mode == AllowanceMode.past;

  /// Jatah belanja: basis setelah tabungan disisihkan, sehingga selisihnya
  /// dengan pengeluaran sama dengan angka utama.
  double get _spendable => max(allowance.basis - allowance.savings, 0);

  String get _title => switch (allowance.mode) {
    _ when allowance.hasNoMoney => 'Spending this period',
    _ when _isOverNow => 'Over budget',
    AllowanceMode.current => "Today's allowance",
    AllowanceMode.upcoming => 'Daily allowance',
    AllowanceMode.past => 'Period result',
    _ => 'Balance · all periods',
  };

  String get _headline {
    if (allowance.hasNoMoney) {
      return hidden ? _mask : CurrencyFormatter.format(allowance.spent);
    }
    if (_isAllPeriods) {
      return hidden ? _mask : _signed(allowance.remaining);
    }
    if (_isOverNow) {
      return 'Over by ${CurrencyFormatter.format(allowance.remaining)}';
    }
    if (_isResult) {
      if (hidden) return '$_mask left';
      final amount = CurrencyFormatter.format(allowance.remaining);
      return allowance.isOver ? 'Over by $amount' : '$amount left';
    }
    return '${CurrencyFormatter.format(allowance.perDay ?? 0)} / day';
  }

  bool get _headlineWarns =>
      _isOverNow ||
      ((_isAllPeriods || _isResult) && !hidden && allowance.isOver);

  String get _remainingText {
    if (hidden) return '$_mask left';
    final amount = CurrencyFormatter.format(allowance.remaining);
    return allowance.isOver ? 'over by $amount' : '$amount left';
  }

  String get _subline => switch (allowance.mode) {
    _ when _isOverNow => '${_days(allowance.daysLeft)} left',
    AllowanceMode.current =>
      '${_days(allowance.daysLeft)} left · $_remainingText',
    _ => '${_days(allowance.totalDays)} · $_remainingText',
  };

  String _full(double amount) =>
      hidden ? _mask : CurrencyFormatter.format(amount);

  List<String> get _resultLines => [
    'Spent ${_full(allowance.spent)} of ${_full(_spendable)}',
    'Avg ${_full(allowance.perDay ?? 0)} / day · '
        '${_days(allowance.totalDays)}',
  ];

  @override
  Widget build(BuildContext context) {
    final sublineWarns =
        !hidden && allowance.isOver && allowance.mode != AllowanceMode.current;
    final noMoney = allowance.hasNoMoney;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Skeleton.keep(
                child: Text(
                  _title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyPrimary.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            if (allowance.mode == AllowanceMode.current)
              Text(
                'Day ${allowance.dayIndex} / ${allowance.totalDays}',
                style: AppTextStyles.micro,
              )
            else if (_isResult)
              Text('Ended', style: AppTextStyles.micro),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  _headline,
                  maxLines: 1,
                  softWrap: false,
                  style: AppTextStyles.hero.copyWith(
                    color: _headlineWarns
                        ? AppColors.expense
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            Skeleton.keep(
              child: AppPressable(
                onTap: onToggle,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    hidden ? Pixel.eyeclosed : Pixel.eye,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (noMoney)
          const _SetSalaryLink()
        else if (_isResult)
          for (final line in _resultLines)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                line,
                maxLines: 1,
                softWrap: false,
                style: AppTextStyles.bodyPrimary.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
        else if (!_isAllPeriods)
          Text(
            _subline,
            style: AppTextStyles.bodyPrimary.copyWith(
              color: sublineWarns ? AppColors.expense : AppColors.textSecondary,
            ),
          ),
        if (allowance.mode == AllowanceMode.current) ...[
          const SizedBox(height: AppSpacing.item + 5),
          AppDitherBar(fraction: allowance.elapsed.clamp(0.0, 1.0)),
        ],
        const SizedBox(height: AppSpacing.s16),
        _SummaryRow(
          allowance: allowance,
          hidden: hidden,
          showsSavings: _showsSavings,
        ),
      ],
    );
  }
}

class _SetSalaryLink extends StatelessWidget {
  const _SetSalaryLink();

  @override
  Widget build(BuildContext context) {
    return Skeleton.keep(
      child: AppPressable(
        onTap: () => context.push(AppRoutes.salaryPeriods),
        child: SizedBox(
          height: 44,
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            child: Text(
              'Set salary ›',
              style: AppTextStyles.bodyPrimary.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Satu baris `In` / `Out` (kiri) dan `Saved` (kanan). Menyusut (tidak
/// membungkus) bila lebar tidak cukup.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.allowance,
    required this.hidden,
    required this.showsSavings,
  });

  final DailyAllowance allowance;
  final bool hidden;
  final bool showsSavings;

  String _amount(String sign, double value) =>
      hidden ? _maskBare : '$sign${CurrencyFormatter.compactBare(value)}';

  @override
  Widget build(BuildContext context) {
    final target = allowance.savingsTarget;
    final saved = allowance.savedNet < 0 ? 0.0 : allowance.savedNet;
    final reached = target > 0 && saved >= target;
    final savedText = hidden
        ? _maskBare
        : target > 0
        ? '${CurrencyFormatter.compactBare(saved)}/'
              '${CurrencyFormatter.compactBare(target)}'
        : CurrencyFormatter.compactBare(saved);

    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SummaryItem(
                    label: 'In',
                    dot: AppColors.income,
                    value: _amount('+', allowance.income),
                  ),
                  const SizedBox(width: 14),
                  _SummaryItem(
                    label: 'Out',
                    dot: AppColors.expense,
                    value: _amount('-', allowance.spent),
                  ),
                ],
              ),
              if (showsSavings) ...[
                const SizedBox(width: 14),
                _SummaryItem(
                  label: 'Saved',
                  dot: AppColors.primary,
                  value: savedText,
                  valueColor: reached ? AppColors.income : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.dot,
    required this.value,
    this.valueColor,
  });

  final String label;
  final Color dot;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Skeleton.keep(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 6, height: 6, color: dot),
              const SizedBox(width: AppSpacing.s4),
              Text(label, style: AppTextStyles.meta),
              const SizedBox(width: AppSpacing.s4),
            ],
          ),
        ),
        Text(
          value,
          maxLines: 1,
          softWrap: false,
          style: AppTextStyles.bodyPrimary.copyWith(
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _NoPeriod extends StatelessWidget {
  const _NoPeriod();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'No salary period covers today. Create one to see how much you can '
          'spend per day.',
          style: AppTextStyles.bodyNormal,
        ),
        const SizedBox(height: AppSpacing.section),
        AppButton(
          label: 'SET UP PERIOD',
          icon: Pixel.calendar,
          isFullWidth: true,
          onPressed: () => context.go(AppRoutes.settings),
        ),
      ],
    );
  }
}
