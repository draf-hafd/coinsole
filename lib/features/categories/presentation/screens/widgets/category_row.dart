import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:pixelarticons/pixel.dart';

/// Baris kategori di sub-view Categories: kotak warna 8x8, nama 12px
/// `textPrimary`, tag opsional `system` (10px `textMuted`), dan chevron kanan.
class CategoryRow extends StatelessWidget {
  const CategoryRow({
    super.key,
    required this.category,
    required this.onTap,
    this.isSystem = false,
  });

  final CategoryModel category;
  final VoidCallback onTap;
  final bool isSystem;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Container(
              width: AppSizing.dotMd,
              height: AppSizing.dotMd,
              color: AppColors.fromHex(category.color),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Text(
                category.name,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyPrimary,
              ),
            ),
            if (isSystem) ...[
              const SizedBox(width: AppSpacing.s8),
              Text(
                'system',
                style: AppTextStyles.meta.copyWith(color: AppColors.textMuted),
              ),
            ],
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
