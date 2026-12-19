import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/readable_on.dart';

class CapturePickerItem {
  const CapturePickerItem({required this.id, required this.label, this.color});

  final int id;
  final String label;
  final Color? color;
}

class CapturePickerList extends StatelessWidget {
  const CapturePickerList({
    super.key,
    required this.items,
    required this.onPick,
    this.suggestedId,
    this.footnote,
    this.selectedId,
  });

  final List<CapturePickerItem> items;
  final ValueChanged<int> onPick;
  final int? suggestedId;
  final int? selectedId;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: [for (final item in items) _row(item)],
          ),
        ),
        if (footnote != null)
          Container(
            key: const ValueKey('picker-footnote'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Text(footnote!, style: AppTextStyles.micro),
          ),
      ],
    );
  }

  Widget _row(CapturePickerItem item) {
    final base = item.color ?? AppColors.textSecondary;
    final fg = readableOn(base, AppColors.surface);
    final suggested = item.id == suggestedId;
    return GestureDetector(
      key: ValueKey('picker-${item.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => onPick(item.id),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        color: item.id == selectedId ? AppColors.surfaceVariant : null,
        child: Row(
          children: [
            Container(width: 8, height: 8, color: base),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyPrimary.copyWith(color: fg),
              ),
            ),
            if (suggested) ...[
              const SizedBox(width: 8),
              const Text(
                'suggested',
                key: ValueKey('picker-suggested'),
                style: TextStyle(fontSize: 9, color: AppColors.primary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
