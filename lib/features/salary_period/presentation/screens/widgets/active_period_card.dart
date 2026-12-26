import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/salary_period/domain/active_period.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_view.dart';
import 'package:pixelarticons/pixel.dart';

/// Isi baris kartu `ACTIVE PERIOD`: nama periode berwarna emas, badge `ACTIVE`,
/// chevron emas, rentang tanggal · jumlah hari, dan nominal gaji (atau `—`).
class ActivePeriodCard extends StatelessWidget {
  const ActivePeriodCard({
    super.key,
    required this.period,
    required this.onTap,
  });

  final SalaryPeriodModel period;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = periodLengthDays(period);
    final range = '${periodRangeLabel(period)} · $days days';
    final amountText = period.salaryAmount != null
        ? CurrencyFormatter.format(period.salaryAmount!)
        : '\u2014';

    return AppPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          period.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primary,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s6,
                          vertical: AppSpacing.s2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.goldBadge,
                          borderRadius: BorderRadius.circular(
                            AppSizing.radiusCard,
                          ),
                        ),
                        child: Text(
                          'ACTIVE',
                          style: AppTextStyles.micro.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                const Icon(
                  Pixel.chevronright,
                  size: AppSizing.iconMd,
                  color: AppColors.primary,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    range,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.meta.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Text(
                  amountText,
                  style: AppTextStyles.bodySecondary.copyWith(
                    color: period.salaryAmount != null
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
