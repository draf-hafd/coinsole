import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';

/// Toggle on/off datar bergaya Deep Obsidian: trek 36x20, ibu jari persegi
/// 12x12. Area sentuh 44x44. Tanpa [onChanged] toggle nonaktif dan
/// mengabaikan sentuhan.
class AppToggle extends StatelessWidget {
  const AppToggle({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  static const double _trackWidth = 36;
  static const double _trackHeight = 20;
  static const double _thumb = 12;
  static const double _inset = 3;

  /// Trek saat nyala (emas gelap).
  static const Color _trackOn = Color(0xFF332B14);

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;

    return Semantics(
      toggled: value,
      enabled: enabled,
      onTap: enabled ? () => onChanged!(!value) : null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: SizedBox(
          width: AppSizing.touchMd,
          height: AppSizing.touchMd,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              width: _trackWidth,
              height: _trackHeight,
              decoration: BoxDecoration(
                color: value ? _trackOn : AppColors.surface,
                border: Border.all(
                  color: value ? AppColors.primary : AppColors.border,
                  width: AppSizing.borderThin,
                ),
                borderRadius: BorderRadius.circular(AppSizing.radiusCard),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 100),
                alignment: value
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _inset),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: value ? AppColors.primary : AppColors.receiptDash,
                      borderRadius: BorderRadius.circular(
                        AppSizing.radiusPixel,
                      ),
                    ),
                    child: const SizedBox(width: _thumb, height: _thumb),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
