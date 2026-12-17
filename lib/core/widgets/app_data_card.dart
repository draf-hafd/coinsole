import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_chip.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:skeletonizer/skeletonizer.dart';

class AppDataCard extends StatelessWidget {
  const AppDataCard({
    super.key,
    required this.label,
    required this.child,
    required this.addLabel,
    required this.onAdd,
  });

  final String label;
  final Widget child;
  final String addLabel;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: AppSpacing.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.bodyBold),
          const SizedBox(height: AppSpacing.s12),
          child,
          const SizedBox(height: AppSpacing.section),
          AppButton(
            label: addLabel,
            icon: Pixel.plus,
            isFullWidth: true,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}

class AppChipsLoading extends StatelessWidget {
  const AppChipsLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: Wrap(
        spacing: AppSpacing.s8,
        runSpacing: AppSpacing.s8,
        children: const [
          AppChip(label: 'Placeholder'),
          AppChip(label: 'Category'),
          AppChip(label: 'Item'),
        ],
      ),
    );
  }
}

class AppEmptyHint extends StatelessWidget {
  const AppEmptyHint(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: AppTextStyles.bodyNormal.copyWith(color: AppColors.textMuted),
      ),
    );
  }
}
