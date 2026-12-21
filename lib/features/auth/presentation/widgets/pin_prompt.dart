import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';

/// Baris slot PIN: terisi (blok 12x12), aktif (kursor blok vertikal),
/// kosong (garis redup), atau error (tint dan border merah).
class PinPrompt extends StatelessWidget {
  const PinPrompt({
    super.key,
    required this.length,
    required this.filled,
    this.error = false,
    this.enabled = true,
  });

  static const slotWidth = 48.0;
  static const slotHeight = 54.0;
  static const slotGap = 12.0;

  final int length;
  final int filled;
  final bool error;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$filled of $length digits entered',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < length; i++) ...[
            if (i > 0) const SizedBox(width: slotGap),
            _PinSlot(
              filled: i < filled,
              active: enabled && !error && i == filled,
              error: error,
            ),
          ],
        ],
      ),
    );
  }
}

class _PinSlot extends StatelessWidget {
  const _PinSlot({
    required this.filled,
    required this.active,
    required this.error,
  });

  final bool filled;
  final bool active;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final Color mark = error ? AppColors.expense : AppColors.primary;
    final Widget? content = filled
        ? Container(width: 12, height: 12, color: AppColors.textPrimary)
        : active
        ? Container(width: 10, height: 22, color: AppColors.primary)
        : error
        ? null
        : Container(width: 12, height: 2, color: AppColors.dotTrack);
    return Container(
      width: PinPrompt.slotWidth,
      height: PinPrompt.slotHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: error ? AppColors.dangerBg : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizing.radiusCard),
        border: Border.all(
          color: error
              ? AppColors.dangerBorder
              : active
              ? mark
              : AppColors.border,
        ),
      ),
      child: error && filled
          ? Container(width: 12, height: 12, color: AppColors.expense)
          : content,
    );
  }
}
