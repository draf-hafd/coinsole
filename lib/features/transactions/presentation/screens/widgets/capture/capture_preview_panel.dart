import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_display.dart';

class CapturePreviewPanel extends StatefulWidget {
  const CapturePreviewPanel({
    super.key,
    required this.rows,
    required this.net,
    this.level = visibleRows,
  });

  static const double rowHeight = 46;
  static const int visibleRows = 3;
  static const double _earlierHeight = 20;

  /// [level] tanpa baris: hanya judul dan net, atau tidak tampil sama sekali.
  static const int titleOnly = 0;
  static const int gone = -1;

  static const _titleStyle = TextStyle(
    fontSize: 10,
    letterSpacing: 1,
    color: AppColors.textSecondary,
  );
  static const _titlePadding = EdgeInsets.fromLTRB(12, 10, 12, 8);
  static const _emptyPadding = EdgeInsets.symmetric(
    vertical: 14,
    horizontal: 12,
  );
  static const _emptyText = 'No ready entries yet · type below';

  final List<PreviewRow> rows;
  final double net;

  /// Baris terbanyak yang tampil (1..[visibleRows]), [titleOnly], atau [gone].
  final int level;

  /// Tingkat terbesar yang muat di [maxHeight] untuk [rows] baris.
  static int levelFor(
    BuildContext context, {
    required int rows,
    required double maxWidth,
    required double maxHeight,
  }) {
    final title =
        AppSpacing.s12 +
        2 +
        _titlePadding.vertical +
        math.max(
          _textHeight(context, 'LIVE RECEIPT PREVIEW', _titleStyle),
          _textHeight(context, '0 net', AppTextStyles.bodyStrong),
        );
    for (var level = visibleRows; level > titleOnly; level--) {
      final body = rows == 0
          ? _emptyPadding.vertical +
                _textHeight(
                  context,
                  _emptyText,
                  AppTextStyles.meta,
                  maxWidth:
                      maxWidth -
                      2 * AppSpacing.s16 -
                      2 -
                      _emptyPadding.horizontal,
                )
          : math.min(rows, level) * rowHeight +
                (rows > level ? _earlierHeight : 0);
      // 1 = garis putus-putus di bawah judul.
      if (title + 1 + body <= maxHeight) return level;
    }
    return title <= maxHeight ? titleOnly : gone;
  }

  static double _textHeight(
    BuildContext context,
    String text,
    TextStyle style, {
    double maxWidth = double.infinity,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: maxWidth.isFinite ? null : 1,
    )..layout(maxWidth: math.max(0, maxWidth));
    final height = painter.height;
    painter.dispose();
    return height;
  }

  @override
  State<CapturePreviewPanel> createState() => _CapturePreviewPanelState();
}

class _CapturePreviewPanelState extends State<CapturePreviewPanel> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollToEnd();
  }

  @override
  void didUpdateWidget(CapturePreviewPanel old) {
    super.didUpdateWidget(old);
    if (old.rows.length != widget.rows.length || old.level != widget.level) {
      _scrollToEnd();
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final level = widget.level;
    if (level == CapturePreviewPanel.gone) return const SizedBox.shrink();
    final rows = widget.rows;
    final hidden = rows.length - level;
    final netText = formatNet(widget.net);
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s12,
        AppSpacing.s16,
        0,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSizing.radiusCard),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: CapturePreviewPanel._titlePadding,
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'LIVE RECEIPT PREVIEW',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CapturePreviewPanel._titleStyle,
                  ),
                ),
                Text(
                  netText,
                  key: const ValueKey('capture-net'),
                  maxLines: 1,
                  style: AppTextStyles.bodyStrong,
                ),
              ],
            ),
          ),
          if (level > CapturePreviewPanel.titleOnly) const _Dashes(),
          if (level == CapturePreviewPanel.titleOnly)
            const SizedBox.shrink()
          else if (rows.isEmpty)
            const Padding(
              padding: CapturePreviewPanel._emptyPadding,
              child: Text(
                CapturePreviewPanel._emptyText,
                style: AppTextStyles.meta,
              ),
            )
          else ...[
            if (hidden > 0)
              Container(
                key: const ValueKey('capture-earlier'),
                height: CapturePreviewPanel._earlierHeight,
                alignment: Alignment.center,
                color: AppColors.surfaceVariant,
                child: Text(
                  '↑ $hidden earlier entries · scroll to view',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.micro,
                ),
              ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: CapturePreviewPanel.rowHeight * level,
              ),
              child: ListView.builder(
                controller: _scroll,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemExtent: CapturePreviewPanel.rowHeight,
                itemCount: rows.length,
                itemBuilder: (_, i) => _PreviewRowTile(row: rows[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Dashes extends StatelessWidget {
  const _Dashes();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final n = (c.maxWidth / 6).floor();
        return SizedBox(
          height: 1,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < n; i++)
                const SizedBox(
                  width: 3,
                  height: 1,
                  child: ColoredBox(color: AppColors.receiptDash),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _PreviewRowTile extends StatelessWidget {
  const _PreviewRowTile({required this.row});

  final PreviewRow row;

  @override
  Widget build(BuildContext context) {
    final warn = !row.ready;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      color: warn ? AppColors.dangerBg : null,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyPrimary,
                ),
                Text(
                  row.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.micro.copyWith(
                    color: warn ? AppColors.expense : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(row.amount, maxLines: 1, style: AppTextStyles.bodyPrimary),
          const SizedBox(width: 8),
          Icon(
            warn ? Pixel.alert : Pixel.check,
            size: 14,
            color: warn ? AppColors.expense : AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}
