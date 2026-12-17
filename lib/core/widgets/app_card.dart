import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.onTap,
  });

  final Widget child;

  final EdgeInsetsGeometry? padding;

  final Color? color;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSizing.radiusCard),
      ),
      child: padding == null ? child : Padding(padding: padding!, child: child),
    );

    if (onTap != null) {
      content = InkWell(onTap: onTap, child: content);
    }
    return content;
  }
}
