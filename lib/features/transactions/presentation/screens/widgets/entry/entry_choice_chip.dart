import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/readable_on.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';

/// Chip rekening/kategori berwarna data. Terpilih: berisi warna (diterangkan
/// sampai tinta gelap terbaca >= 4,5:1); lainnya: permukaan + kotak warna.
class EntryChoiceChip extends StatelessWidget {
  const EntryChoiceChip({
    super.key,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fill = readableOn(color, AppColors.textDark);
    return Semantics(
      button: true,
      selected: selected,
      child: AppPressable(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizing.touchMd),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
          decoration: BoxDecoration(
            color: selected ? fill : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizing.radiusCard),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!selected) ...[
                Container(width: 8, height: 8, color: color),
                const SizedBox(width: AppSpacing.s8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyPrimary.copyWith(
                    color: selected
                        ? AppColors.textDark
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
