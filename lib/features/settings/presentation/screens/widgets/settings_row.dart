import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';

/// Baris hub Settings: ikon, judul, sublabel, trailing. Tanpa [onTap] baris
/// tidak bereaksi; [dimmed] meredupkan ikon dan judul dan menandainya tidak
/// tersedia bagi layanan aksesibilitas. [showDivider] menggambar garis tipis
/// di atas baris (untuk baris kedua dan seterusnya).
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
  });

  final IconData icon;
  final String title;
  final String? sublabel;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool dimmed;
  final bool showDivider;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final fg = dimmed ? AppColors.textMuted : AppColors.textPrimary;
    Widget row = InkWell(
      onTap: onTap,
      child: Container(
        decoration: showDivider
            ? const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              )
            : null,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: AppSizing.iconMd,
              color: dimmed ? AppColors.textMuted : iconColor ?? AppColors.primary,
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
    return row;
  }
}
