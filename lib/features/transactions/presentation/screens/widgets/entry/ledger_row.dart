import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:pixelarticons/pixel.dart';

/// Baris ledger sheet entri: label di kiri, nilai di kanan, ikon penanda.
class LedgerRow extends StatelessWidget {
  const LedgerRow({
    super.key,
    required this.rowKey,
    required this.label,
    required this.value,
    required this.onTap,
    this.trailingIcon = Pixel.chevronright,
    this.iconTurns = 0,
    this.labelColor = AppColors.textMuted,
  });

  final String rowKey;
  final String label;
  final Widget value;
  final VoidCallback onTap;
  final IconData trailingIcon;
  final double iconTurns;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      key: ValueKey(rowKey),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizing.touchMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s8,
          ),
          child: Row(
            children: [
              Text(
                label,
                style: AppTextStyles.bodySecondary.copyWith(color: labelColor),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Align(alignment: Alignment.centerRight, child: value),
              ),
              const SizedBox(width: AppSpacing.s8),
              AnimatedRotation(
                key: ValueKey('$rowKey-chevron'),
                turns: iconTurns,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  trailingIcon,
                  size: AppSizing.iconSm,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
