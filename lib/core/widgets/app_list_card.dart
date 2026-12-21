import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/widgets/app_card.dart';

/// Kartu daftar sub-view: permukaan `AppCard` (tanpa border secara default,
/// padding 0) yang menyisipkan pemisah 1px `surfaceVariant` inset 16 di kiri
/// dan kanan di antara [children]. [borderColor] opsional memberi border 1px
/// warna tersebut (mis. `AppColors.goldBorder` pada kartu periode aktif).
class AppListCard extends StatelessWidget {
  const AppListCard({
    super.key,
    required this.children,
    this.borderColor,
  });

  final List<Widget> children;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(
          const Divider(
            height: 1,
            thickness: 1,
            indent: AppSpacing.s16,
            endIndent: AppSpacing.s16,
            color: AppColors.surfaceVariant,
          ),
        );
      }
      items.add(children[i]);
    }

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items,
    );

    if (borderColor != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppSizing.radiusCard),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(
              color: borderColor!,
              width: AppSizing.borderThin,
            ),
            borderRadius: BorderRadius.circular(AppSizing.radiusCard),
          ),
          child: column,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizing.radiusCard),
      child: AppCard(child: column),
    );
  }
}
