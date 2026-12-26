import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';

/// Baris kategori arsip: kotak warna dan nama diredupkan, tombol `Restore`.
class ArchivedCategoryRow extends StatelessWidget {
  const ArchivedCategoryRow({
    super.key,
    required this.category,
    required this.onRestore,
  });

  final CategoryModel category;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Opacity(
              opacity: 0.55,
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
                ],
              ),
            ),
          ),
          AppPressable(
            onTap: onRestore,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: AppSpacing.s8,
              ),
              child: Text(
                'Restore',
                style: AppTextStyles.bodyPrimary.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
