import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_row.dart';
import 'package:pixelarticons/pixel.dart';

class HistorySwipeRow extends StatefulWidget {
  const HistorySwipeRow({
    super.key,
    required this.transaction,
    required this.confirmDelete,
    required this.onDelete,
    this.onTap,
    this.showDate = false,
  });

  final TransactionModel transaction;
  final Future<bool> Function() confirmDelete;
  final VoidCallback onDelete;
  final VoidCallback? onTap;
  final bool showDate;

  @override
  State<HistorySwipeRow> createState() => _HistorySwipeRowState();
}

class _HistorySwipeRowState extends State<HistorySwipeRow> {
  bool _lifted = false;

  void _onUpdate(DismissUpdateDetails details) {
    final lifted = details.progress > 0;
    if (lifted != _lifted) setState(() => _lifted = lifted);
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(widget.transaction.id),
      direction: DismissDirection.endToStart,
      onUpdate: _onUpdate,
      background: const Align(
        alignment: Alignment.centerRight,
        child: _DeleteSlot(),
      ),
      confirmDismiss: (_) => widget.confirmDelete(),
      onDismissed: (_) => widget.onDelete(),
      child: DecoratedBox(
        key: const ValueKey('history-swipe-surface'),
        decoration: _lifted
            ? BoxDecoration(
                color: AppColors.liftedRow,
                borderRadius: BorderRadius.circular(AppSizing.radiusControl),
                border: Border.all(color: AppColors.border),
              )
            : const BoxDecoration(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: _lifted ? 8 : 0),
          child: HistoryRow(
            transaction: widget.transaction,
            showDate: widget.showDate,
            onTap: widget.onTap,
          ),
        ),
      ),
    );
  }
}

class _DeleteSlot extends StatelessWidget {
  const _DeleteSlot();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('history-delete-slot'),
      width: 78,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.dangerBg,
        borderRadius: BorderRadius.circular(AppSizing.radiusControl),
        border: Border.all(color: AppColors.dangerBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Pixel.trash, size: 16, color: AppColors.expense),
          const SizedBox(height: 2),
          Text(
            'Delete',
            style: AppTextStyles.micro.copyWith(color: AppColors.expense),
          ),
        ],
      ),
    );
  }
}
