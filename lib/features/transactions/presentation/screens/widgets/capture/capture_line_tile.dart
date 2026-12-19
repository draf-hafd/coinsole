import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/core/utils/readable_on.dart';
import 'package:coinsole/features/transactions/application/services/capture_paste.dart';
import 'package:coinsole/features/transactions/domain/models/capture_line.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_display.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_field_registry.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_status_button.dart';

class CaptureLineTile extends StatefulWidget {
  const CaptureLineTile({
    super.key,
    required this.line,
    required this.resolved,
    required this.accounts,
    required this.categories,
    required this.registry,
    required this.isFocusTarget,
    required this.focusTick,
    required this.placeholder,
    required this.hint,
    required this.onText,
    required this.onPaste,
    required this.onEnter,
    required this.onBackspaceEmpty,
    required this.onFocused,
    required this.onPickCategory,
  });

  static const double minFieldWidth = 40;

  final CaptureLine line;
  final ResolvedLine? resolved;
  final List<AccountModel> accounts;
  final List<CategoryModel> categories;
  final CaptureFieldRegistry registry;
  final bool isFocusTarget;
  final int focusTick;
  final String? placeholder;
  final String? hint;
  final ValueChanged<String> onText;
  final PasteResult? Function(String before, String pasted, String after)
  onPaste;
  final VoidCallback onEnter;
  final VoidCallback onBackspaceEmpty;
  final VoidCallback onFocused;
  final VoidCallback onPickCategory;

  @override
  State<CaptureLineTile> createState() => _CaptureLineTileState();
}

class CapturePasteFormatter extends TextInputFormatter {
  CapturePasteFormatter(this.onPaste);

  final void Function(String before, String pasted, String after) onPaste;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.text.contains(RegExp(r'[\r\n]'))) return newValue;
    final sel = oldValue.selection;
    final start = sel.isValid ? sel.start : oldValue.text.length;
    final end = sel.isValid ? sel.end : oldValue.text.length;
    final inserted =
        newValue.text.length - (oldValue.text.length - (end - start));
    if (inserted <= 1) {
      final stripped = newValue.text.replaceAll(RegExp(r'[\r\n]'), '');
      return TextEditingValue(
        text: stripped,
        selection: TextSelection.collapsed(offset: stripped.length),
      );
    }
    final after = oldValue.text.substring(end);
    final pasted = newValue.text.substring(
      start,
      newValue.text.length - after.length,
    );
    var before = oldValue.text.substring(0, start);
    if (before.startsWith(captureGuard)) {
      before = before.substring(1);
    }
    onPaste(before, pasted, after);
    return newValue;
  }
}

typedef HighlightSpan = ({int start, int end, Color color});

class _GuardedController extends TextEditingController {
  _GuardedController({super.text});

  List<HighlightSpan> spans = const [];

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (!text.startsWith(captureGuard)) {
      return TextSpan(style: style, text: text);
    }
    final body = text.substring(1);
    final children = <InlineSpan>[
      const TextSpan(text: captureGuard, style: TextStyle(fontSize: 0.01)),
    ];
    var cursor = 0;
    final sorted = [...spans]..sort((a, b) => a.start.compareTo(b.start));
    for (final h in sorted) {
      if (h.start < cursor || h.end > body.length || h.start >= h.end) continue;
      if (h.start > cursor) {
        children.add(TextSpan(text: body.substring(cursor, h.start)));
      }
      children.add(
        TextSpan(
          text: body.substring(h.start, h.end),
          style: TextStyle(color: h.color),
        ),
      );
      cursor = h.end;
    }
    if (cursor < body.length) {
      children.add(TextSpan(text: body.substring(cursor)));
    }
    return TextSpan(style: style, children: children);
  }
}

class _CaptureLineTileState extends State<CaptureLineTile> {
  late final TextEditingController _controller;
  late final FocusNode _node;
  ({String before, String pasted, String after})? _pendingPaste;

  @override
  void initState() {
    super.initState();
    _controller = _GuardedController(text: '$captureGuard${widget.line.text}');
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
    _controller.addListener(_keepAfterGuard);
    _node = FocusNode()..addListener(_onFocusChange);
    widget.registry.register(widget.line.id, _controller);
    if (widget.isFocusTarget) _requestFocus();
  }

  @override
  void didUpdateWidget(CaptureLineTile old) {
    super.didUpdateWidget(old);
    final typed = _controller.text.startsWith(captureGuard)
        ? _controller.text.substring(1)
        : _controller.text;
    if (typed != widget.line.text) {
      final text = '$captureGuard${widget.line.text}';
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
    if (widget.isFocusTarget && widget.focusTick != old.focusTick) {
      _requestFocus();
    }
  }

  @override
  void dispose() {
    widget.registry.unregister(widget.line.id, _controller);
    _controller.dispose();
    _node.dispose();
    super.dispose();
  }

  void _requestFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _node.requestFocus();
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 120),
      );
    });
  }

  void _onFocusChange() {
    if (_node.hasFocus) widget.onFocused();
  }

  void _keepAfterGuard() {
    final sel = _controller.selection;
    if (!sel.isValid || _controller.text.isEmpty) return;
    if (sel.baseOffset < 1 || sel.extentOffset < 1) {
      _controller.selection = TextSelection(
        baseOffset: sel.baseOffset < 1 ? 1 : sel.baseOffset,
        extentOffset: sel.extentOffset < 1 ? 1 : sel.extentOffset,
      );
    }
  }

  void _onChanged(String value) {
    final paste = _pendingPaste;
    if (paste != null) {
      _pendingPaste = null;
      final result = widget.onPaste(paste.before, paste.pasted, paste.after);
      if (result != null) {
        final text = '$captureGuard${result.lines.first}';
        final single = result.lines.length == 1;
        _controller.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(
            offset: single ? 1 + result.cursor : text.length,
          ),
        );
      }
      return;
    }
    if (value.isEmpty) {
      if (widget.line.text.isEmpty) {
        widget.onBackspaceEmpty();
      } else {
        _controller.value = const TextEditingValue(
          text: captureGuard,
          selection: TextSelection.collapsed(offset: 1),
        );
        widget.onText('');
      }
      return;
    }
    var raw = value;
    if (!raw.startsWith(captureGuard)) {
      raw = '$captureGuard$raw';
      _controller.value = TextEditingValue(
        text: raw,
        selection: TextSelection.collapsed(offset: raw.length),
      );
    }
    widget.onText(raw.substring(1).replaceAll('\n', ''));
  }

  Color? _colorOf(String? hex) => hex == null ? null : AppColors.fromHex(hex);

  List<HighlightSpan> _spans() {
    final parsed = widget.resolved?.parsed;
    if (parsed == null) return const [];
    return [
      for (final h in parsed.highlights)
        if (_highlightColor(h) case final c)
          (start: h.start, end: h.end, color: c),
    ];
  }

  Color _highlightColor(LineHighlight h) {
    String? hex;
    if (h.kind == HighlightKind.account) {
      for (final a in widget.accounts) {
        if (a.id == h.id) hex = a.color;
      }
    } else {
      for (final c in widget.categories) {
        if (c.id == h.id) hex = c.color;
      }
    }
    return readableOn(
      _colorOf(hex) ?? AppColors.textSecondary,
      AppColors.background,
    );
  }

  double _textWidth(String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w;
  }

  Widget _field(TextStyle style, double width, {bool single = false}) {
    return SizedBox(
      width: width,
      child: Stack(
        alignment: Alignment.topLeft,
        children: [
          if (widget.placeholder != null && widget.line.text.isEmpty)
            IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  widget.placeholder!,
                  key: ValueKey('placeholder-${widget.line.id}'),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: style.copyWith(color: AppColors.textMuted),
                ),
              ),
            ),
          TextField(
            key: ValueKey('field-${widget.line.id}'),
            controller: _controller,
            focusNode: _node,
            style: style,
            cursorColor: AppColors.primary,
            cursorWidth: 7,
            cursorHeight: 14,
            cursorRadius: Radius.zero,
            autocorrect: false,
            enableSuggestions: false,
            keyboardAppearance: Brightness.dark,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            minLines: 1,
            maxLines: single ? 1 : null,
            inputFormatters: [
              CapturePasteFormatter(
                (before, pasted, after) => _pendingPaste = (
                  before: before,
                  pasted: pasted,
                  after: after,
                ),
              ),
            ],
            onChanged: _onChanged,
            onEditingComplete: () {},
            onSubmitted: (_) => widget.onEnter(),
            onTapOutside: (_) {},
            decoration: const InputDecoration(
              isDense: true,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 4),
              filled: false,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolved = widget.resolved;
    final parsed = resolved?.parsed;
    final isDate = parsed is DateLine;
    final problem =
        resolved != null &&
        (isDate
            ? resolved.issue != null
            : resolved.isCounted && resolved.issue != null);
    (_controller as _GuardedController).spans = _spans();
    final line = widget.line;
    final style = AppTextStyles.bodyPrimary.copyWith(
      color: isDate
          ? (resolved!.issue != null ? AppColors.expense : AppColors.primary)
          : AppColors.textPrimary,
    );

    final hint = widget.hint;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _node.requestFocus(),
      child: Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: problem
              ? const Border.symmetric(
                  horizontal: BorderSide(color: AppColors.dangerBorder),
                )
              : null,
        ),
        alignment: Alignment.centerLeft,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final avail = constraints.maxWidth;
                if (isDate) return _dateRow(style, avail, resolved!);
                return _entryRow(style, avail, resolved, line);
              },
            ),
            if (hint != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  hint,
                  key: ValueKey('hint-${line.id}'),
                  style: AppTextStyles.meta.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _dateRow(TextStyle style, double avail, ResolvedLine resolved) {
    final parsed = resolved.parsed as DateLine;
    final invalid = resolved.issue != null;
    final caption = invalid
        ? 'invalid date'
        : (parsed.date == null ? '' : longDate(parsed.date!));
    final captionStyle = AppTextStyles.meta.copyWith(
      color: invalid ? AppColors.expense : AppColors.textMuted,
    );
    final captionW = _textWidth(caption, captionStyle);
    final textW = _textWidth(widget.line.text, style) + 10;
    final fieldW = textW.clamp(
      CaptureLineTile.minFieldWidth,
      (avail - captionW - 24).clamp(CaptureLineTile.minFieldWidth, avail),
    );
    return Row(
      children: [
        _field(style, fieldW.toDouble(), single: true),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 1,
            color: invalid ? AppColors.dangerBorder : AppColors.primary,
          ),
        ),
        const SizedBox(width: 8),
        Text(caption, maxLines: 1, style: captionStyle),
      ],
    );
  }

  Widget _entryRow(
    TextStyle style,
    double avail,
    ResolvedLine? resolved,
    CaptureLine line,
  ) {
    final parsed = resolved?.parsed;
    final counted = resolved != null && resolved.isCounted;
    final isTransfer = parsed is TransferLine;
    final needsCategory = resolved?.issue == LineIssue.needCategory;

    String? statusText;
    var statusError = false;
    if (counted) {
      final issue = resolved.issue;
      if (issue == null) {
        statusText = isTransfer ? 'transfer' : 'ok';
      } else {
        statusText = statusWord(issue);
        statusError = true;
      }
    }
    final statusStyle = AppTextStyles.meta.copyWith(
      color: statusError ? AppColors.expense : AppColors.textMuted,
    );
    final asButton = needsCategory && statusText != null;
    final statusW = statusText == null
        ? 0.0
        : (asButton
              ? CaptureStatusButton.measure(context, statusText)
              : _textWidth(statusText, statusStyle));
    const gap = 6.0;
    final statusBlock = statusText == null ? 0.0 : statusW + gap;
    final columnW = (avail - statusBlock).clamp(
      CaptureLineTile.minFieldWidth,
      avail,
    );

    const rowH = 25.0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field(style, columnW),
        const Spacer(),
        if (statusText != null) ...[
          const SizedBox(width: gap),
          SizedBox(
            height: rowH,
            child: Align(
              alignment: Alignment.centerLeft,
              child: asButton
                  ? CaptureStatusButton(
                      key: ValueKey('status-${line.id}'),
                      label: statusText,
                      onTap: widget.onPickCategory,
                    )
                  : Text(
                      statusText,
                      key: ValueKey('status-${line.id}'),
                      maxLines: 1,
                      softWrap: false,
                      style: statusStyle,
                    ),
            ),
          ),
        ],
      ],
    );
  }
}
