import 'package:flutter/material.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_display.dart';

class CaptureHeader extends StatelessWidget {
  const CaptureHeader({
    super.key,
    required this.session,
    required this.hadPartialSave,
    required this.onClose,
  });

  final ResolvedSession session;
  final bool hadPartialSave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Close',
            child: GestureDetector(
              key: const ValueKey('capture-close'),
              behavior: HitTestBehavior.opaque,
              onTap: onClose,
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(AppSizing.radiusCard),
                    ),
                    child: const Icon(
                      Pixel.close,
                      size: AppSizing.iconMd,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'NEW ENTRIES',
                  maxLines: 1,
                  style: AppTextStyles.bodyStrong,
                ),
                Text(
                  captureSubtitle(session, hadPartialSave: hadPartialSave),
                  key: const ValueKey('capture-subtitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.meta.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
