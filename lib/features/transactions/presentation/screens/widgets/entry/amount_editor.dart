import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/amount_editing_controller.dart';
import 'package:pixelarticons/pixel.dart';

/// Nominal yang sedang disunting lewat `AppNumpad`: kursor blok dan `×`.
/// Dengan [label] tampil sebagai baris (biaya admin), tanpa label di tengah.
class AmountEditor extends StatelessWidget {
  const AmountEditor({
    super.key,
    required this.prefix,
    required this.controller,
    required this.style,
    this.label,
  });

  final String prefix;
  final String? label;
  final AmountEditingController controller;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final field = Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (_, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$prefix${controller.text.isEmpty ? '0' : controller.text}',
              style: style,
            ),
            const SizedBox(width: 2),
            _BlockCursor(height: (style.fontSize ?? 14) * 1.1),
            if (controller.text.isNotEmpty)
              GestureDetector(
                key: const ValueKey('amount-clear'),
                behavior: HitTestBehavior.opaque,
                onTap: controller.clear,
                child: const Padding(
                  padding: EdgeInsets.only(left: AppSpacing.s8),
                  child: Icon(
                    Pixel.close,
                    size: AppSizing.iconMd,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (label == null) {
      return Center(
        child: FittedBox(fit: BoxFit.scaleDown, child: field),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s8,
      ),
      child: Row(
        children: [
          Text(
            label!,
            style: AppTextStyles.bodySecondary.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: field,
            ),
          ),
        ],
      ),
    );
  }
}

class _BlockCursor extends StatefulWidget {
  const _BlockCursor({required this.height});

  final double height;

  @override
  State<_BlockCursor> createState() => _BlockCursorState();
}

class _BlockCursorState extends State<_BlockCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _blink.stop();
      _blink.value = 0;
    } else if (!_blink.isAnimating) {
      _blink.repeat();
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _blink,
      builder: (_, _) => Opacity(
        opacity: _blink.value < 0.5 ? 1 : 0,
        child: Container(
          key: const ValueKey('block-cursor'),
          width: widget.height * 0.38,
          height: widget.height,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
