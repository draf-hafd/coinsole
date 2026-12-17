import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:coinsole/core/theme/app_color.dart';

enum AppButtonVariant {
  primary,
  secondary,
  danger,
  ghost,
  income,
  expense,
  surface,
}

enum AppButtonSize { sm, md, lg }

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

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  bool get _disabled => widget.onPressed == null || widget.isLoading;

  bool get _iconOnly =>
      (widget.label == null || widget.label!.isEmpty) && widget.icon != null;

  double get _shadowDepth {
    switch (widget.size) {
      case AppButtonSize.sm:
        return 3;
      case AppButtonSize.md:
        return 4;
      case AppButtonSize.lg:
        return 5;
    }
  }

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

  _AppButtonColors get _colors {
    if (_disabled) {
      return _AppButtonColors(
        face: AppColors.surfaceVariant,
        shadow: AppColors.border,
        label: AppColors.textMuted,
        border: AppColors.border,
      );
    }

    switch (widget.variant) {
      case AppButtonVariant.primary:
        return _AppButtonColors(
          face: AppColors.primary,
          shadow: const Color(0xFFB8922A),
          label: AppColors.textDark,
          border: const Color(0xFFB8922A),
        );
      case AppButtonVariant.secondary:
        return _AppButtonColors(
          face: AppColors.secondary,
          shadow: const Color(0xFFB86A10),
          label: Colors.white,
          border: const Color(0xFFB86A10),
        );
      case AppButtonVariant.danger:
        return _AppButtonColors(
          face: AppColors.expense,
          shadow: const Color(0xFFA83232),
          label: Colors.white,
          border: const Color(0xFFA83232),
        );
      case AppButtonVariant.income:
        return _AppButtonColors(
          face: AppColors.income,
          shadow: const Color(0xFF3A5424),
          label: Colors.white,
          border: const Color(0xFF3A5424),
        );
      case AppButtonVariant.expense:
        return _AppButtonColors(
          face: AppColors.expense,
          shadow: const Color(0xFFA83232),
          label: Colors.white,
          border: const Color(0xFFA83232),
        );
      case AppButtonVariant.ghost:
        return _AppButtonColors(
          face: AppColors.surface,
          shadow: AppColors.border,
          label: AppColors.textPrimary,
          border: AppColors.border,
        );
      case AppButtonVariant.surface:
        return _AppButtonColors(
          face: AppColors.surfaceVariant,
          shadow: AppColors.border,
          label: AppColors.textPrimary,
          border: AppColors.border,
        );
    }
  }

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
    final depth = held || _disabled ? 0.0 : _shadowDepth;
    final translateY = held && !_disabled ? _shadowDepth : 0.0;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,

        transform: Matrix4.translationValues(0, translateY, 0),
        width: _iconOnly
            ? _height
            : (widget.isFullWidth ? double.infinity : null),
        height: _height,
        decoration: BoxDecoration(
          color: colors.face,

          border: Border.all(color: colors.border, width: 1.5),

          boxShadow: depth > 0
              ? [
                  BoxShadow(
                    color: colors.shadow,
                    offset: Offset(0, depth),
                    blurRadius: 0,
                    spreadRadius: 0,
                  ),
                ]
              : [],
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
                          (widget.label ?? '').toUpperCase(),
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

  double get _shadowDepth {
    switch (widget.size) {
      case AppButtonSize.sm:
        return 2;
      case AppButtonSize.md:
        return 3;
      case AppButtonSize.lg:
        return 4;
    }
  }

  _AppButtonColors get _colors {
    if (_disabled) {
      return _AppButtonColors(
        face: AppColors.surfaceVariant,
        shadow: AppColors.border,
        label: AppColors.textMuted,
        border: AppColors.border,
      );
    }
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return _AppButtonColors(
          face: AppColors.primary,
          shadow: const Color(0xFFB8922A),
          label: AppColors.textDark,
          border: const Color(0xFFB8922A),
        );
      case AppButtonVariant.secondary:
        return _AppButtonColors(
          face: AppColors.secondary,
          shadow: const Color(0xFFB86A10),
          label: Colors.white,
          border: const Color(0xFFB86A10),
        );
      case AppButtonVariant.danger:
      case AppButtonVariant.expense:
        return _AppButtonColors(
          face: AppColors.expense,
          shadow: const Color(0xFFA83232),
          label: Colors.white,
          border: const Color(0xFFA83232),
        );
      case AppButtonVariant.income:
        return _AppButtonColors(
          face: AppColors.income,
          shadow: const Color(0xFF3A5424),
          label: Colors.white,
          border: const Color(0xFF3A5424),
        );
      case AppButtonVariant.ghost:
        return _AppButtonColors(
          face: AppColors.surface,
          shadow: AppColors.border,
          label: AppColors.textPrimary,
          border: AppColors.border,
        );
      case AppButtonVariant.surface:
        return _AppButtonColors(
          face: AppColors.surfaceVariant,
          shadow: const Color(0xFF0D0D0D),
          label: AppColors.textPrimary,
          border: const Color(0xFF0D0D0D),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    final fg = _disabled
        ? colors.label
        : (widget.foregroundColor ?? colors.label);
    final depth = _pressed || _disabled ? 0.0 : _shadowDepth;
    final translateY = _pressed && !_disabled ? _shadowDepth : 0.0;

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
        transform: Matrix4.translationValues(0, translateY, 0),
        width: _boxSize,
        height: _boxSize,
        decoration: BoxDecoration(
          color: colors.face,
          border: Border.all(color: colors.border, width: 1.5),
          boxShadow: depth > 0
              ? [
                  BoxShadow(
                    color: colors.shadow,
                    offset: Offset(0, depth),
                    blurRadius: 0,
                  ),
                ]
              : [],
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
    required this.shadow,
    required this.label,
    required this.border,
  });

  final Color face;
  final Color shadow;
  final Color label;
  final Color border;
}
