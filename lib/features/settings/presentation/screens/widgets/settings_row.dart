import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';

/// Baris hub Settings: ikon, judul, sublabel, trailing. Tanpa [onTap] baris
/// tidak bereaksi; [dimmed] meredupkan ikon dan judul dan menandainya tidak
/// tersedia bagi layanan aksesibilitas. [showDivider] menggambar garis tipis
/// inset di atas baris (untuk baris kedua dan seterusnya), tidak menyentuh tepi kartu.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.sublabel,
    this.trailing,
    this.onTap,
    this.dimmed = false,
    this.showDivider = false,
    this.iconColor,
    this.titleColor,
  });

  final IconData icon;
  final String title;
  final String? sublabel;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool dimmed;
  final bool showDivider;
  final Color? iconColor;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final fg = dimmed
        ? AppColors.textMuted
        : titleColor ?? AppColors.textPrimary;
    Widget row = AppPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: AppSizing.iconMd,
              color: dimmed ? AppColors.textMuted : iconColor ?? AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyPrimary.copyWith(color: fg),
                  ),
                  if (sublabel != null)
                    Text(
                      sublabel!,
                      style: AppTextStyles.meta.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
    if (dimmed) row = Semantics(enabled: false, child: row);
    if (!showDivider) return row;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(
          key: Key('settings-row-divider'),
          height: 1,
          thickness: 1,
          indent: AppSpacing.s16,
          endIndent: AppSpacing.s16,
          color: AppColors.surfaceVariant,
        ),
        row,
      ],
    );
  }
}
