import 'package:flutter/material.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/readable_on.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/presentation/states/capture_state.dart';

class PickerButtonModel {
  const PickerButtonModel({
    required this.kind,
    required this.hint,
    this.label,
    this.color,
    this.enabled = true,
    this.suggestedId,
    this.suggestedLabel,
    this.suggestedColor,
  });

  final CapturePickKind kind;
  final String hint;
  final String? label;
  final Color? color;
  final bool enabled;
  final int? suggestedId;
  final String? suggestedLabel;
  final Color? suggestedColor;

  bool get hasValue => label != null;
  bool get hasSuggestion => label == null && suggestedId != null;
}

Color? _hex(String? hex) => hex == null ? null : AppColors.fromHex(hex);

List<PickerButtonModel> buildPickerButtons(
  CaptureState state,
  int lineId, {
  ({int? accountId, int? categoryId}) suggestions = (
    accountId: null,
    categoryId: null,
  ),
}) {
  const disabled = [
    PickerButtonModel(
      kind: CapturePickKind.account,
      hint: 'account',
      enabled: false,
    ),
    PickerButtonModel(
      kind: CapturePickKind.category,
      hint: 'category',
      enabled: false,
    ),
  ];
  final i = state.lines.indexWhere((l) => l.id == lineId);
  if (i < 0 || i >= state.session.lines.length) return disabled;
  final text = state.lines[i].text;
  final parsed = state.session.lines[i].parsed;

  String? accountName(int? id) {
    for (final a in state.accounts) {
      if (a.id == id) return a.name;
    }
    return null;
  }

  Color? accountColor(int? id) {
    for (final a in state.accounts) {
      if (a.id == id) return _hex(a.color);
    }
    return null;
  }

  String wordOf(LineHighlight h) => text.substring(h.start, h.end);

  if (parsed is TransferLine) {
    final from = parsed.highlights.isNotEmpty ? parsed.highlights[0] : null;
    final to = parsed.highlights.length > 1 ? parsed.highlights[1] : null;
    return [
      PickerButtonModel(
        kind: CapturePickKind.from,
        hint: 'from',
        label: from == null ? null : wordOf(from),
        color: from == null ? null : accountColor(from.id),
      ),
      PickerButtonModel(
        kind: CapturePickKind.to,
        hint: 'to',
        label: to == null ? null : wordOf(to),
        color: to == null ? null : accountColor(to.id),
      ),
    ];
  }
  if (parsed is! EntryLine) return disabled;

  LineHighlight? accountH;
  LineHighlight? categoryH;
  for (final h in parsed.highlights) {
    if (h.kind == HighlightKind.account) accountH = h;
    if (h.kind == HighlightKind.category) categoryH = h;
  }
  String? categoryName(int? id) {
    for (final c in state.categories) {
      if (c.id == id) return c.name;
    }
    return null;
  }

  Color? categoryColor(int? id) {
    for (final c in state.categories) {
      if (c.id == id) return _hex(c.color);
    }
    return null;
  }

  final sugAccount = suggestions.accountId;
  final sugCategory = suggestions.categoryId;
  return [
    PickerButtonModel(
      kind: CapturePickKind.account,
      hint: 'account',
      label: accountH == null ? null : wordOf(accountH),
      color: accountH == null ? null : accountColor(accountH.id),
      suggestedId: accountName(sugAccount) == null ? null : sugAccount,
      suggestedLabel: accountName(sugAccount)?.toLowerCase(),
      suggestedColor: accountColor(sugAccount),
    ),
    PickerButtonModel(
      kind: CapturePickKind.category,
      hint: 'category',
      label: categoryH == null ? null : wordOf(categoryH),
      color: categoryH == null ? null : categoryColor(categoryH.id),
      suggestedId: categoryName(sugCategory) == null ? null : sugCategory,
      suggestedLabel: categoryName(sugCategory),
      suggestedColor: categoryColor(sugCategory),
    ),
  ];
}

class CapturePickerButtons extends StatelessWidget {
  const CapturePickerButtons({
    super.key,
    required this.buttons,
    required this.onTapLabel,
    required this.onOpenList,
  });

  final List<PickerButtonModel> buttons;
  final ValueChanged<PickerButtonModel> onTapLabel;
  final ValueChanged<PickerButtonModel> onOpenList;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: _PickerButton(
              model: buttons[i],
              onTapLabel: onTapLabel,
              onOpenList: onOpenList,
            ),
          ),
        ],
      ],
    );
  }
}

class _PickerButton extends StatelessWidget {
  const _PickerButton({
    required this.model,
    required this.onTapLabel,
    required this.onOpenList,
  });

  static const double arrowWidth = 36;

  final PickerButtonModel model;
  final ValueChanged<PickerButtonModel> onTapLabel;
  final ValueChanged<PickerButtonModel> onOpenList;

  @override
  Widget build(BuildContext context) {
    final enabled = model.enabled;
    final String text;
    final Color fg;
    if (!enabled) {
      text = model.hint;
      fg = AppColors.textMuted.withValues(alpha: 0.5);
    } else if (model.hasValue) {
      text = model.label!;
      fg = readableOn(
        model.color ?? AppColors.textSecondary,
        AppColors.background,
      );
    } else if (model.hasSuggestion) {
      text = model.suggestedLabel!;
      fg = readableOn(
        model.suggestedColor ?? AppColors.textSecondary,
        AppColors.background,
      ).withValues(alpha: 0.7);
    } else {
      text = model.hint;
      fg = AppColors.textMuted;
    }
    final dashed = enabled && model.hasSuggestion;
    return Semantics(
      container: true,
      enabled: enabled,
      label: model.hasSuggestion ? 'suggest $text' : text,
      child: CustomPaint(
        foregroundPainter: dashed ? _DashedBorder(fg) : null,
        child: Container(
          key: ValueKey('pick-btn-${model.kind.name}'),
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppSizing.radiusCard),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  key: ValueKey('pick-label-${model.kind.name}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: enabled ? () => onTapLabel(model) : null,
                  onLongPress: enabled ? () => onOpenList(model) : null,
                  child: Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      text,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySecondary.copyWith(color: fg),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                key: ValueKey('pick-arrow-${model.kind.name}'),
                behavior: HitTestBehavior.opaque,
                onTap: enabled ? () => onOpenList(model) : null,
                child: SizedBox(
                  width: arrowWidth,
                  height: 40,
                  child: Icon(Pixel.chevrondown, size: 12, color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          const Radius.circular(AppSizing.radiusCard),
        ),
      );
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 3), paint);
        d += 6;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
