import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';

class ChartToggleOption<T> {
  const ChartToggleOption(this.value, this.label);

  final T value;
  final String label;
}

class ChartToggle<T> extends StatelessWidget {
  const ChartToggle({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.gold = false,
    this.keyPrefix = 'chart-toggle',
  });

  final List<ChartToggleOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool gold;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.surfaceVariant),
        borderRadius: BorderRadius.circular(AppSizing.radiusCard),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            _Segment(
              key: ValueKey('$keyPrefix-${option.label.toLowerCase()}'),
              label: option.label,
              active: option.value == selected,
              gold: gold,
              onTap: () => onChanged(option.value),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    super.key,
    required this.label,
    required this.active,
    required this.gold,
    required this.onTap,
  });

  final String label;
  final bool active;
  final bool gold;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = !active
        ? AppColors.background
        : gold
        ? AppColors.primary
        : AppColors.surfaceVariant;
    final foreground = !active
        ? AppColors.textSecondary
        : gold
        ? AppColors.textDark
        : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 19,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          color: background,
          child: Text(
            label,
            maxLines: 1,
            style: AppTextStyles.meta.copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}
