import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/features/transactions/application/services/capture_hint.dart';
import 'package:coinsole/features/transactions/application/services/capture_paste.dart';
import 'package:coinsole/features/transactions/domain/models/capture_line.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_field_registry.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_line_tile.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_scan_row.dart';
import 'package:coinsole/features/transactions/presentation/states/capture_state.dart';

class CaptureEditor extends StatelessWidget {
  const CaptureEditor({
    super.key,
    required this.state,
    required this.registry,
    required this.onText,
    required this.onPaste,
    required this.onEnter,
    required this.onBackspaceEmpty,
    required this.onFocused,
    required this.onPickCategory,
    required this.onScan,
  });

  /// Tinggi selain area gulir: margin, bingkai, judul, dan baris scan.
  static const double chromeHeight =
      AppSpacing.s12 + AppSpacing.s8 + 2 + _titleHeight + AppSizing.touchMd;
  static const double _titleHeight = 28;

  /// Area gulir setinggi dua baris entri.
  static const double comfortableHeight = 72;

  final CaptureState state;
  final CaptureFieldRegistry registry;
  final void Function(int id, String text) onText;
  final PasteResult? Function(
    int id,
    String before,
    String pasted,
    String after,
  )
  onPaste;
  final ValueChanged<int> onEnter;
  final ValueChanged<int> onBackspaceEmpty;
  final ValueChanged<int> onFocused;
  final ValueChanged<int> onPickCategory;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final lines = state.lines;
    final session = state.session;
    final onlyBlank = lines.length == 1 && lines.first.text.isEmpty;
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s12,
        AppSpacing.s16,
        AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSizing.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: _titleHeight,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            color: AppColors.surface,
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    '~\$ INPUT',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Text(
                  'OK:${state.readyCount}',
                  key: const ValueKey('capture-ok'),
                  style: AppTextStyles.meta,
                ),
                const SizedBox(width: 8),
                Text(
                  '!FIX:${state.fixCount}',
                  key: const ValueKey('capture-fix'),
                  style: AppTextStyles.meta.copyWith(
                    color: state.fixCount > 0
                        ? AppColors.expense
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < lines.length; i++)
                    CaptureLineTile(
                      key: ValueKey('line-${lines[i].id}'),
                      line: lines[i],
                      resolved: i < session.lines.length
                          ? session.lines[i]
                          : null,
                      accounts: state.accounts,
                      categories: state.categories,
                      registry: registry,
                      isFocusTarget: state.focusedLineId == lines[i].id,
                      focusTick: state.focusTick,
                      placeholder: _placeholderFor(lines[i], onlyBlank),
                      hint: state.focusedLineId == lines[i].id
                          ? captureHintFor(
                              i < session.lines.length
                                  ? session.lines[i]
                                  : null,
                              lines[i].text,
                            )
                          : null,
                      onText: (t) => onText(lines[i].id, t),
                      onPaste: (b, p, a) => onPaste(lines[i].id, b, p, a),
                      onEnter: () => onEnter(lines[i].id),
                      onBackspaceEmpty: () => onBackspaceEmpty(lines[i].id),
                      onFocused: () => onFocused(lines[i].id),
                      onPickCategory: () => onPickCategory(lines[i].id),
                    ),
                  if (state.discardable && !state.hadPartialSave)
                    const _EmptyHint(),
                ],
              ),
            ),
          ),
          CaptureScanRow(onScan: onScan),
        ],
      ),
    );
  }
}

String? _placeholderFor(CaptureLine line, bool onlyBlank) =>
    onlyBlank && line.text.isEmpty ? 'kopi 18k gopay' : null;

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      key: ValueKey('capture-hint'),
      padding: EdgeInsets.fromLTRB(12, 16, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('+ gaji 5jt bca', style: AppTextStyles.meta),
          Text('bca > jago 500k', style: AppTextStyles.meta),
          Text('11  ·  11/02   (date lines)', style: AppTextStyles.meta),
          SizedBox(height: 6),
          Text(
            'Paste many lines at once to add them all.',
            style: AppTextStyles.meta,
          ),
        ],
      ),
    );
  }
}
