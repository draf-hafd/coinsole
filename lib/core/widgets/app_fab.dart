import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:pixelarticons/pixel.dart';

/// Tombol tambah mengambang persegi 48x48 untuk sub-view; diletakkan oleh
/// slot `fab` di `AppSubViewScaffold`.
class AppFab extends StatelessWidget {
  const AppFab({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add',
      excludeSemantics: true,
      onTap: onPressed,
      child: Material(
        color: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizing.radiusControl),
          side: const BorderSide(color: AppColors.goldDeep),
        ),
        child: AppPressable(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppSizing.radiusControl),
          child: const SizedBox(
            width: 48,
            height: 48,
            child: Icon(Pixel.plus, size: 20, color: AppColors.textDark),
          ),
        ),
      ),
    );
  }
}
