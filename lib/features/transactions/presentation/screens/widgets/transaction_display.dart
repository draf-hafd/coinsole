import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';

/// Teks tampilan transaksi yang dipakai bersama oleh daftar transaksi dan
/// kartu RECENT di Home. Fungsi murni, tanpa widget.
String _thousands(double amount) {
  final formatted = CurrencyFormatter.input(amount);
  return formatted.isEmpty ? '0' : formatted;
}

bool _hasDescription(TransactionModel tx) =>
    tx.description?.isNotEmpty ?? false;

String _route(TransactionModel tx) =>
    '${tx.accountName ?? '?'} → ${tx.toAccountName ?? '?'}';

/// Judul baris: deskripsi, atau rute transfer, `Adjustment`, nama kategori.
String transactionTitle(TransactionModel tx) {
  if (_hasDescription(tx)) return tx.description!;
  if (tx.isTransfer) return _route(tx);
  if (tx.isAdjustment) return 'Adjustment';
  return tx.categoryName ?? 'Uncategorized';
}

/// Subjudul baris, atau null bila tidak ada.
String? transactionSubtitle(TransactionModel tx) {
  if (tx.isTransfer) return _hasDescription(tx) ? _route(tx) : null;
  if (tx.isAdjustment) return tx.accountName;
  final parts = [
    if (_hasDescription(tx) && tx.categoryName != null) tx.categoryName!,
    if (tx.accountName != null) tx.accountName!,
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// Nominal bertanda tanpa `Rp`. Transfer tanpa tanda kecuali ada
/// [perspectiveAccountId] (detail rekening).
String transactionAmountText(TransactionModel tx, {int? perspectiveAccountId}) {
  final value = _thousands(tx.amount.abs());
  if (tx.isAdjustment) return '${tx.amount < 0 ? '-' : '+'}$value';
  if (tx.isTransfer) {
    if (perspectiveAccountId == null) return value;
    return '${perspectiveAccountId == tx.toAccountId ? '+' : '-'}$value';
  }
  return '${tx.isIncome ? '+' : '-'}$value';
}
