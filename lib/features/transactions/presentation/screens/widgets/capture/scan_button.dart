import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:flutter/material.dart';
import 'package:pixelarticons/pixel.dart';

/// Tombol scan berbingkai 32x32 dengan area ketuk 44x44. [alignment] mengatur
/// letak bingkai agar rata dengan tepi header pemakainya.
class ScanButton extends StatelessWidget {
  const ScanButton({
    super.key,
    required this.onPressed,
    this.alignment = Alignment.center,
  });

  final VoidCallback onPressed;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Scan receipt',
      child: GestureDetector(
        key: const ValueKey('scan-receipt'),
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: SizedBox(
          width: AppSizing.touchMd,
          height: AppSizing.touchMd,
          child: Align(
            alignment: alignment,
            child: Container(
              width: AppSizing.touchSm,
              height: AppSizing.touchSm,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppSizing.radiusCard),
              ),
              child: const Icon(
                Pixel.imageplus,
                size: AppSizing.iconMd,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
