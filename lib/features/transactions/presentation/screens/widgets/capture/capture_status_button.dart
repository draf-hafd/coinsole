import 'package:flutter/material.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';

class CaptureStatusButton extends StatelessWidget {
  const CaptureStatusButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  static const double height = 22;

  static double measure(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: DefaultTextStyle.of(context).style.merge(AppTextStyles.meta),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final w = painter.width + 8 * 2 + 2 + 10 + 2;
    painter.dispose();
    return w;
  }

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.expense),
            borderRadius: BorderRadius.circular(AppSizing.radiusCard),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: AppTextStyles.meta.copyWith(color: AppColors.expense),
              ),
              const SizedBox(width: 2),
              const Icon(Pixel.chevrondown, size: 10, color: AppColors.expense),
            ],
          ),
        ),
      ),
    );
  }
}
