import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_brand_mark.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:coinsole/features/auth/presentation/widgets/pin_prompt.dart';
import 'package:coinsole/features/auth/presentation/widgets/pin_pad.dart';

class PinLine {
  const PinLine(this.text) : error = false;

  const PinLine.error(this.text) : error = true;

  final String text;
  final bool error;
}

class PinScaffold extends StatefulWidget {
  const PinScaffold({
    super.key,
    required this.prompt,
    required this.length,
    required this.filled,
    required this.onDigit,
    required this.onBackspace,
    this.error = false,
    this.keypadEnabled = true,
    this.footer,
    this.slotsOverride,
  });

  final PinLine prompt;
  final int length;
  final int filled;

  final bool error;

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  final bool keypadEnabled;

  final Widget? footer;

  /// Pengganti baris slot (mis. bar lockout); keypad tetap mengikuti [keypadEnabled].
  final Widget? slotsOverride;

  @override
  State<PinScaffold> createState() => _PinScaffoldState();
}

class _PinScaffoldState extends State<PinScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  @override
  void didUpdateWidget(PinScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.error && !oldWidget.error) {
      HapticFeedback.mediumImpact();
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  double _shakeOffset(double t) => sin(t * pi * 4) * 12 * (1 - t);

  @override
  Widget build(BuildContext context) {
    final prompt = widget.prompt;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.screenAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Center(child: AppBrandMark()),
              SizedBox(height: AppSpacing.s16),
              Text(
                'Coinsole',
                textAlign: TextAlign.center,
                style: AppTextStyles.brand,
              ),
              SizedBox(height: AppSpacing.s8),
              Semantics(
                liveRegion: true,
                child: Text(
                  prompt.text,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySecondary.copyWith(
                    color: prompt.error
                        ? AppColors.expense
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.s24),
              AnimatedBuilder(
                animation: _shake,
                builder: (context, child) => Transform.translate(
                  offset: Offset(_shakeOffset(_shake.value), 0),
                  child: child,
                ),
                child: Center(
                  child:
                      widget.slotsOverride ??
                      PinPrompt(
                        length: widget.length,
                        filled: widget.filled,
                        error: widget.error,
                        enabled: widget.keypadEnabled,
                      ),
                ),
              ),
              SizedBox(height: AppSpacing.s16),
              SizedBox(
                height: 44,
                child: Center(child: widget.footer ?? const SizedBox.shrink()),
              ),
              const Spacer(),
              AnimatedOpacity(
                opacity: widget.keypadEnabled ? 1 : 0.35,
                duration: const Duration(milliseconds: 200),
                child: PinPad(
                  onDigit: widget.onDigit,
                  onBackspace: widget.onBackspace,
                  enabled: widget.keypadEnabled,
                ),
              ),
              SizedBox(height: AppSpacing.s16),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tautan bantuan: `Forgot PIN?` muted, atau CTA emas (`Reset PIN`) bila [cta].
class PinLink extends StatelessWidget {
  const PinLink({
    super.key,
    required this.label,
    required this.onTap,
    this.cta = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool cta;

  @override
  Widget build(BuildContext context) {
    final color = cta ? AppColors.primary : AppColors.textMuted;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: AppTextStyles.bodySecondary.copyWith(
                  color: color,
                  fontWeight: cta ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              if (cta) ...[
                SizedBox(width: AppSpacing.s4),
                Icon(Pixel.chevronright, size: 16, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
