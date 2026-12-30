import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/amount_editing_controller.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:pixelarticons/pixel.dart';

class AppNumpad extends StatefulWidget {
  const AppNumpad({
    super.key,
    required this.controller,
    required this.onDone,
    this.replaceOnFirstDigit = false,
  });

  final AmountEditingController controller;
  final VoidCallback onDone;
  final bool replaceOnFirstDigit;

  static const double keyHeight = 46;
  static const double utilityWidth = 45;
  static const double doneWidth = 66;

  @override
  State<AppNumpad> createState() => _AppNumpadState();
}

const double _gap = 6;

class _AppNumpadState extends State<AppNumpad> {
  late bool _replace = widget.replaceOnFirstDigit;

  AmountEditingController get controller => widget.controller;

  void _digits(String digits) {
    if (_replace) controller.clear();
    _replace = false;
    controller.appendDigits(digits);
  }

  void _backspace() {
    _replace = false;
    controller.backspace();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.keyboardTray,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s8,
        AppSpacing.s8,
        AppSpacing.s8,
        AppSpacing.s8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _utility('000', () => controller.appendThousand()),
              const SizedBox(width: _gap),
              _utility('k', () => controller.multiplyBy(1000), gold: true),
              const SizedBox(width: _gap),
              _utility('jt', () => controller.multiplyBy(1000000), gold: true),
              const SizedBox(width: _gap),
              const Spacer(),
              SizedBox(
                width: AppNumpad.doneWidth,
                child: _Key(
                  keyId: 'done',
                  label: 'Done',
                  semantics: 'Done',
                  background: AppColors.primary,
                  onTap: widget.onDone,
                  child: Text(
                    'Done',
                    style: AppTextStyles.bodyStrong.copyWith(
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ]) ...[
            const SizedBox(height: _gap),
            Row(
              children: [
                for (var i = 0; i < row.length; i++) ...[
                  if (i > 0) const SizedBox(width: _gap),
                  Expanded(child: _digit(row[i])),
                ],
              ],
            ),
          ],
          const SizedBox(height: _gap),
          Row(
            children: [
              Expanded(child: _digit('00', muted: true)),
              const SizedBox(width: _gap),
              Expanded(child: _digit('0')),
              const SizedBox(width: _gap),
              Expanded(
                child: _Key(
                  keyId: 'backspace',
                  label: 'Backspace',
                  semantics: 'Backspace',
                  onTap: _backspace,
                  child: const Icon(
                    Pixel.delete,
                    size: AppSizing.iconLg,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _utility(String label, VoidCallback onTap, {bool gold = false}) {
    return SizedBox(
      width: AppNumpad.utilityWidth,
      child: _Key(
        keyId: label,
        label: label,
        semantics: label,
        onTap: onTap,
        child: Text(
          label,
          style: AppTextStyles.bodyPrimary.copyWith(
            color: gold ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _digit(String digits, {bool muted = false}) {
    return _Key(
      keyId: digits,
      label: digits,
      semantics: digits,
      onTap: () => _digits(digits),
      child: Text(
        digits,
        style: AppTextStyles.titleMd.copyWith(
          fontSize: 18,
          color: muted ? AppColors.textMuted : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.keyId,
    required this.label,
    required this.semantics,
    required this.onTap,
    required this.child,
    this.background = AppColors.surface,
  });

  final String keyId;
  final String label;
  final String semantics;
  final VoidCallback onTap;
  final Widget child;
  final Color background;

  void _press() {
    HapticFeedback.lightImpact();
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semantics,
      excludeSemantics: true,
      onTap: _press,
      child: Material(
        key: ValueKey('numpad-$keyId'),
        color: background,
        borderRadius: BorderRadius.circular(AppSizing.radiusCard),
        child: AppPressable(
          onTap: _press,
          borderRadius: BorderRadius.circular(AppSizing.radiusCard),
          child: SizedBox(
            height: AppNumpad.keyHeight,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
