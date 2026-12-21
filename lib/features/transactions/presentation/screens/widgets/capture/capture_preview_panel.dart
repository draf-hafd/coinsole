import 'package:flutter/material.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_display.dart';

class CapturePreviewPanel extends StatefulWidget {
  const CapturePreviewPanel({super.key, required this.rows, required this.net});

  static const double rowHeight = 46;
  static const int visibleRows = 3;

  final List<PreviewRow> rows;
  final double net;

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
    if (old.rows.length != widget.rows.length) _scrollToEnd();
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
    final rows = widget.rows;
    final hidden = rows.length - CapturePreviewPanel.visibleRows;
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
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'LIVE RECEIPT PREVIEW',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1,
                      color: AppColors.textSecondary,
                    ),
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
          const _Dashes(),
          if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              child: Text(
                'No ready entries yet · type below',
                style: AppTextStyles.meta,
              ),
            )
          else ...[
            if (rows.length > CapturePreviewPanel.visibleRows)
              Container(
                key: const ValueKey('capture-earlier'),
                height: 20,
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
              constraints: const BoxConstraints(
                maxHeight:
                    CapturePreviewPanel.rowHeight *
                    CapturePreviewPanel.visibleRows,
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
