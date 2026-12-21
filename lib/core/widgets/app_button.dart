import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';

enum AppButtonVariant {
  primary,
  secondary,
  danger,
  ghost,
  income,
  expense,
  surface,
  accent,
  inset,
}

enum AppButtonSize { sm, md, lg }

/// Warna datar per varian (design.md keputusan 5). Dipakai [AppButton] dan
/// [AppIconButton]; umpan balik tekan lewat [_AppButtonColors.faceFor].
_AppButtonColors _colorsFor(AppButtonVariant variant, {required bool disabled}) {
  if (disabled) {
    return const _AppButtonColors(
      face: AppColors.surfaceVariant,
      label: AppColors.textMuted,
      border: AppColors.border,
    );
  }
  switch (variant) {
    case AppButtonVariant.primary:
      return const _AppButtonColors(
        face: AppColors.primary,
        label: AppColors.textDark,
        border: AppColors.primary,
        pressOverlay: AppColors.background,
      );
    case AppButtonVariant.secondary:
      return const _AppButtonColors(
        face: AppColors.surface,
        label: AppColors.textPrimary,
        border: AppColors.border,
      );
    case AppButtonVariant.surface:
      return const _AppButtonColors(
        face: AppColors.surfaceVariant,
        label: AppColors.textPrimary,
        border: AppColors.border,
      );
    case AppButtonVariant.accent:
      return const _AppButtonColors(
        face: AppColors.surfaceVariant,
        label: AppColors.primary,
        border: AppColors.goldBorder,
      );
    case AppButtonVariant.inset:
      return const _AppButtonColors(
        face: AppColors.background,
        label: AppColors.textSecondary,
        border: AppColors.border,
      );
    case AppButtonVariant.ghost:
      return const _AppButtonColors(
        face: Color(0x00000000),
        label: AppColors.textPrimary,
        border: AppColors.border,
      );
    case AppButtonVariant.danger:
      return const _AppButtonColors(
        face: AppColors.dangerBg,
        label: AppColors.expense,
        border: AppColors.dangerBorder,
      );
    case AppButtonVariant.expense:
      return const _AppButtonColors(
        face: AppColors.dangerBg,
        label: AppColors.expense,
        border: AppColors.expense,
      );
    case AppButtonVariant.income:
      return const _AppButtonColors(
        face: AppColors.incomeLow,
        label: AppColors.textPrimary,
        border: AppColors.income,
      );
  }
}

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.isLoading = false,
    this.isFullWidth = false,
    this.pressed = false,
    this.foregroundColor,
    this.uppercase = true,
  }) : assert(
         label != null || icon != null,
         'AppButton butuh minimal label atau icon',
       );

  final String? label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final bool isFullWidth;

  final bool pressed;

  final Color? foregroundColor;

  /// Label huruf kapital (default). CTA sheet `docked` memakai `false`.
  final bool uppercase;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  bool get _disabled => widget.onPressed == null || widget.isLoading;

  bool get _iconOnly =>
      (widget.label == null || widget.label!.isEmpty) && widget.icon != null;

  double get _height {
    switch (widget.size) {
      case AppButtonSize.sm:
        return 34;
      case AppButtonSize.md:
        return 44;
      case AppButtonSize.lg:
        return 52;
    }
  }

  EdgeInsets get _padding {
    switch (widget.size) {
      case AppButtonSize.sm:
        return const EdgeInsets.symmetric(horizontal: 12);
      case AppButtonSize.md:
        return const EdgeInsets.symmetric(horizontal: 16);
      case AppButtonSize.lg:
        return const EdgeInsets.symmetric(horizontal: 20);
    }
  }

  double get _fontSize {
    switch (widget.size) {
      case AppButtonSize.sm:
        return 11;
      case AppButtonSize.md:
        return 13;
      case AppButtonSize.lg:
        return 15;
    }
  }

  double get _iconSize {
    switch (widget.size) {
      case AppButtonSize.sm:
        return 14;
      case AppButtonSize.md:
        return 16;
      case AppButtonSize.lg:
        return 18;
    }
  }

  double get _loaderSize {
    switch (widget.size) {
      case AppButtonSize.sm:
        return 12;
      case AppButtonSize.md:
        return 14;
      case AppButtonSize.lg:
        return 16;
    }
  }

  _AppButtonColors get _colors =>
      _colorsFor(widget.variant, disabled: _disabled);

  void _onTapDown(TapDownDetails _) {
    if (_disabled) return;
    HapticFeedback.lightImpact();
    setState(() => _pressed = true);
  }

  void _onTapUp(TapUpDetails _) {
    if (_disabled) return;
    setState(() => _pressed = false);
    widget.onPressed?.call();
  }

  void _onTapCancel() => setState(() => _pressed = false);

  @override
  Widget build(BuildContext context) {
    final colors = _colors;

    final fg = _disabled
        ? colors.label
        : (widget.foregroundColor ?? colors.label);

    final held = _pressed || widget.pressed;
    final face = held && !_disabled ? colors.faceFor(pressed: true) : colors.face;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
        width: _iconOnly
            ? _height
            : (widget.isFullWidth ? double.infinity : null),
        height: _height,
        decoration: BoxDecoration(
          color: face,
          border: Border.all(
            color: colors.border,
            width: AppSizing.borderThin,
          ),
          borderRadius: BorderRadius.circular(AppSizing.radiusCard),
        ),
        child: _iconOnly
            ? Center(child: _iconOnlyChild(fg))
            : Padding(
                padding: _padding,
                child: Row(
                  mainAxisSize: widget.isFullWidth
                      ? MainAxisSize.max
                      : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null && !widget.isLoading) ...[
                      Icon(widget.icon, size: _iconSize, color: fg),
                      SizedBox(
                        width: widget.size == AppButtonSize.sm ? 4 : 6,
                      ),
                    ],

                    if (widget.isLoading) ...[
                      SizedBox(
                        width: _loaderSize,
                        height: _loaderSize,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: fg,
                        ),
                      ),
                      SizedBox(
                        width: widget.size == AppButtonSize.sm ? 4 : 6,
                      ),
                    ],

                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.uppercase
                              ? (widget.label ?? '').toUpperCase()
                              : (widget.label ?? ''),
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: _fontSize,
                            fontWeight: FontWeight.w700,
                            color: fg,
                            letterSpacing: 1.0,
                            height: 1,
                          ),
                        ),
                      ),
                    ),

                    if (widget.trailingIcon != null && !widget.isLoading) ...[
                      SizedBox(
                        width: widget.size == AppButtonSize.sm ? 4 : 6,
                      ),
                      Icon(widget.trailingIcon, size: _iconSize, color: fg),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  Widget _iconOnlyChild(Color color) {
    if (widget.isLoading) {
      return SizedBox(
        width: _loaderSize,
        height: _loaderSize,
        child: CircularProgressIndicator(strokeWidth: 1.5, color: color),
      );
    }
    return Icon(widget.icon, size: _iconSize, color: color);
  }
}

class AppIconButton extends StatefulWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.variant = AppButtonVariant.ghost,
    this.size = AppButtonSize.md,
    this.foregroundColor,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;

  final Color? foregroundColor;

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _pressed = false;

  bool get _disabled => widget.onPressed == null;

  double get _boxSize {
    switch (widget.size) {
      case AppButtonSize.sm:
        return 32;
      case AppButtonSize.md:
        return 40;
      case AppButtonSize.lg:
        return 48;
    }
  }

  double get _iconSize {
    switch (widget.size) {
      case AppButtonSize.sm:
        return 14;
      case AppButtonSize.md:
        return 18;
      case AppButtonSize.lg:
        return 22;
    }
  }

  _AppButtonColors get _colors =>
      _colorsFor(widget.variant, disabled: _disabled);

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    final fg = _disabled
        ? colors.label
        : (widget.foregroundColor ?? colors.label);
    final face = _pressed && !_disabled
        ? colors.faceFor(pressed: true)
        : colors.face;

    return GestureDetector(
      onTapDown: (_) {
        if (_disabled) return;
        HapticFeedback.lightImpact();
        setState(() => _pressed = true);
      },
      onTapUp: (_) {
        if (_disabled) return;
        setState(() => _pressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
        width: _boxSize,
        height: _boxSize,
        decoration: BoxDecoration(
          color: face,
          border: Border.all(
            color: colors.border,
            width: AppSizing.borderThin,
          ),
          borderRadius: BorderRadius.circular(AppSizing.radiusCard),
        ),
        child: Center(
          child: Icon(widget.icon, size: _iconSize, color: fg),
        ),
      ),
    );
  }
}

class _AppButtonColors {
  const _AppButtonColors({
    required this.face,
    required this.label,
    required this.border,
    this.pressOverlay = AppColors.textPrimary,
  });

  final Color face;
  final Color label;
  final Color border;

  /// Warna yang dicampurkan tipis ke [face] saat ditekan.
  final Color pressOverlay;

  Color faceFor({required bool pressed}) => pressed
      ? Color.alphaBlend(pressOverlay.withValues(alpha: 0.12), face)
      : face;
}
