import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.onTap,
    this.bordered = false,
  });

  final Widget child;

  final EdgeInsetsGeometry? padding;

  final Color? color;

  final VoidCallback? onTap;

  /// `false` (default) = permukaan datar tanpa border. `true` = border 1px
  /// `AppColors.border`, untuk kartu di atas permukaan selain kanvas.
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        border: bordered ? Border.all(color: AppColors.border) : null,
        borderRadius: BorderRadius.circular(AppSizing.radiusCard),
      ),
      child: padding == null ? child : Padding(padding: padding!, child: child),
    );

    if (onTap != null) {
      content = AppPressable(onTap: onTap, child: content);
    }
    return content;
  }
}
