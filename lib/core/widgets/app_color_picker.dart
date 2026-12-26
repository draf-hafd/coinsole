import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';

const List<String> appColorPalette = [
  '#7D9B76',
  '#5F8A8B',
  '#8B6355',
  '#8C7B6B',
  '#C4A882',
  '#6B7C8D',
  '#9B6B8C',
  '#B5847A',
  '#CC7358',
  '#A0856C',
  '#7B6D8D',
  '#4A7C8C',
  '#6B8C5F',
  '#5B7A8C',
  '#8C7A3D',
  '#8C5B3D',
  '#7A8C6B',
  '#8C8C7B',
  '#C1666B',
];

class AppColorPicker extends StatelessWidget {
  const AppColorPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.palette = appColorPalette,
    this.swatchSize = 36,
  });

  final String selected;
  final ValueChanged<String> onChanged;
  final List<String> palette;
  final double swatchSize;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      children: [
        for (final hex in palette)
          _ColorSwatch(
            key: ValueKey(hex),
            hex: hex,
            selected: hex == selected,
            size: swatchSize,
            onTap: () => onChanged(hex),
          ),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    super.key,
    required this.hex,
    required this.selected,
    required this.size,
    required this.onTap,
  });

  final String hex;
  final bool selected;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.fromHex(hex),
          border: Border.all(
            color: selected ? AppColors.textPrimary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
      ),
    );
  }
}
