import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_confirm_dialog.dart';
import 'package:coinsole/core/widgets/app_snack_bar.dart';
import 'package:coinsole/features/transactions/application/services/transaction_service.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_delete_preview.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/transaction_form_sheet.dart';
import 'package:pixelarticons/pixel.dart';

Future<void> openHistoryTransaction(
  BuildContext context,
  WidgetRef ref,
  TransactionModel tx,
) async {
  if (tx.isAdjustment) {
    if (await confirmHistoryDelete(context, tx) && context.mounted) {
      await deleteHistoryTransaction(context, ref, tx);
    }
    return;
  }
  final parentId = tx.linkedTransactionId;
  if (parentId == null) {
    await _showEdit(context, tx);
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  try {
    final parent = await ref.read(transactionServiceProvider).getById(parentId);
    if (!context.mounted) return;
    await _showEdit(context, parent);
  } on Failure catch (e) {
    messenger.showAppSnackBar(e.message, isError: true);
  }
}

Future<void> _showEdit(BuildContext context, TransactionModel tx) async {
  final messenger = ScaffoldMessenger.of(context);
  final result = await TransactionFormSheet.show(context, existing: tx);
  if (result == TransactionFormResult.deleted) {
    messenger.showAppSnackBar('Transaction deleted');
  }
}

Future<bool> confirmHistoryDelete(BuildContext context, TransactionModel tx) {
  return showAppConfirm(
    context,
    title: 'Delete transaction?',
    message: 'This action cannot be undone.',
    confirmLabel: 'Delete',
    confirmVariant: AppButtonVariant.danger,
    icon: Pixel.trash,
    preview: HistoryDeletePreview(transaction: tx),
  );
}

Future<void> deleteHistoryTransaction(
  BuildContext context,
  WidgetRef ref,
  TransactionModel tx,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final ok = await ref
      .read(transactionsControllerProvider.notifier)
      .delete(tx.id);
  if (ok) {
    messenger.showAppSnackBar('Transaction deleted');
    return;
  }

  final error = ref.read(transactionsControllerProvider).error;
  final message = error is Failure ? error.message : 'Failed to delete';
  messenger.showAppSnackBar(message, isError: true);
  ref.invalidate(transactionsControllerProvider);
}
