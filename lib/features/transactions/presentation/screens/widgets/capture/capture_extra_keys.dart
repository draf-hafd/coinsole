import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/features/transactions/application/services/capture_line_composer.dart';

class CaptureExtraKeys extends StatelessWidget {
  const CaptureExtraKeys({
    super.key,
    required this.readyCount,
    required this.onSave,
    required this.onToken,
    required this.onDate,
    required this.onTab,
    required this.onBackspace,
    this.admEnabled = true,
    this.pickers,
    this.anchor,
  });

  final int readyCount;
  final VoidCallback onSave;
  final ValueChanged<CaptureToken> onToken;
  final VoidCallback onDate;
  final VoidCallback onTab;
  final VoidCallback onBackspace;
  final bool admEnabled;
  final Widget? pickers;
  final LayerLink? anchor;

  @override
  Widget build(BuildContext context) {
    final active = readyCount > 0;
    final bar = Container(
      // Bernilai 0 saat keyboard terbuka; latar bar tetap sampai tepi layar.
      padding: EdgeInsets.fromLTRB(
        2,
        8,
        2,
        8 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                Expanded(child: pickers ?? const SizedBox.shrink()),
                const SizedBox(width: 6),
                _Key(
                  key: const ValueKey('key-save'),
                  label: 'SAVE ($readyCount)',
                  width: 104,
                  background: active
                      ? AppColors.primary
                      : AppColors.surfaceVariant,
                  color: active ? AppColors.textDark : AppColors.textMuted,
                  bold: true,
                  onTap: active ? onSave : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _utility('+', () => onToken(CaptureToken.plus)),
              _utility('-', () => onToken(CaptureToken.minus)),
              _utility('+date', onDate, gold: true),
              _utility('>', () => onToken(CaptureToken.arrow), gold: true),
              _utility(
                'adm',
                admEnabled ? () => onToken(CaptureToken.adm) : null,
              ),
              _utility('k', () => onToken(CaptureToken.thousand)),
              _utility('jt', () => onToken(CaptureToken.million)),
              _utility('TAB', onTab),
              _utility('⌫', onBackspace, keyName: 'backspace', last: true),
            ],
          ),
        ],
      ),
    );
    final link = anchor;
    return link == null
        ? bar
        : CompositedTransformTarget(link: link, child: bar);
  }

  Widget _utility(
    String label,
    VoidCallback? onTap, {
    bool gold = false,
    bool last = false,
    String? keyName,
  }) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.only(right: last ? 0 : 1),
        child: _Key(
          key: ValueKey('key-${keyName ?? label}'),
          label: label,
          background: AppColors.background,
          color: onTap == null
              ? AppColors.textMuted.withValues(alpha: 0.5)
              : (gold ? AppColors.primary : AppColors.textSecondary),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    super.key,
    required this.label,
    required this.background,
    required this.color,
    required this.onTap,
    this.width,
    this.bold = false,
  });

  final String label;
  final Color background;
  final Color color;
  final VoidCallback? onTap;
  final double? width;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: width,
          height: 40,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppSizing.radiusCard),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: AppTextStyles.bodyPrimary.copyWith(
                color: color,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
