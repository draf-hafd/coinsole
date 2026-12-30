import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:pixelarticons/pixel.dart';

/// Baris tetap di dasar kartu `~$ INPUT`: keterangan dan tombol scan.
class CaptureScanRow extends StatelessWidget {
  const CaptureScanRow({super.key, required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    // DecoratedBox, bukan Container: garis atas tidak memotong area ketuk 44.
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SizedBox(
        height: AppSizing.touchMd,
        child: Padding(
          padding: const EdgeInsets.only(left: 12, right: AppSpacing.s8),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Offline OCR · max 10 imgs',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.meta,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Semantics(
                button: true,
                label: 'Scan receipt',
                excludeSemantics: true,
                child: GestureDetector(
                  key: const ValueKey('scan-receipt'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onScan,
                  child: SizedBox(
                    height: AppSizing.touchMd,
                    child: Center(
                      widthFactor: 1,
                      child: Container(
                        height: 30,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(
                            AppSizing.radiusControl,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Pixel.imageplus,
                              size: AppSizing.iconSm,
                              color: AppColors.textDark,
                            ),
                            const SizedBox(width: AppSpacing.s6),
                            Text(
                              'Scan receipt',
                              style: AppTextStyles.bodySecondary.copyWith(
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
