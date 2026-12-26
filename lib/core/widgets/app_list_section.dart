import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';

/// Seksi daftar sub-view: label kecil kapital (gaya `DATA`/`BACKUP` di hub)
/// dengan [trailing] opsional di kanan (mis. chevron grup tahun), diikuti
/// [child] dan jarak bawah seragam antarseksi.
class AppListSection extends StatelessWidget {
  const AppListSection({
    super.key,
    required this.label,
    required this.child,
    this.trailing,
    this.onHeaderTap,
  });

  final String label;
  final Widget child;
  final Widget? trailing;
  final VoidCallback? onHeaderTap;

  @override
  Widget build(BuildContext context) {
    Widget header = Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label.toUpperCase(),
              style: AppTextStyles.micro.copyWith(color: AppColors.textMuted),
            ),
          ),
          ?trailing,
        ],
      ),
    );
    if (onHeaderTap != null) {
      header = AppPressable(onTap: onHeaderTap, child: header);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          header,
          child,
        ],
      ),
    );
  }
}
