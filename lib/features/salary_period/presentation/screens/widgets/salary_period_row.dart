import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_view.dart';
import 'package:pixelarticons/pixel.dart';

/// Baris periode gaji dua lapis: nama 13px `textPrimary` di atas, rentang
/// tanggal 10px `textMuted` di bawah, serta nominal gaji `tnum` 11px (atau
/// `—`) dan chevron di kanan.
class SalaryPeriodRow extends StatelessWidget {
  const SalaryPeriodRow({
    super.key,
    required this.period,
    required this.onTap,
  });

  final SalaryPeriodModel period;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasSalary = period.salaryAmount != null;
    final amountText = hasSalary
        ? CurrencyFormatter.format(period.salaryAmount!)
        : '\u2014';

    return AppPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    period.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textPrimary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    periodRangeLabel(period),
                    style: AppTextStyles.meta.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Text(
              amountText,
              style: AppTextStyles.bodySecondary.copyWith(
                color: hasSalary
                    ? AppColors.textSecondary
                    : AppColors.textMuted,
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            const Icon(
              Pixel.chevronright,
              size: AppSizing.iconMd,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
