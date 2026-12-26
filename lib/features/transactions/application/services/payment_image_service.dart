import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/transactions/application/services/import_line_composer.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_parser.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_resolver.dart';
import 'package:coinsole/features/transactions/application/services/payment_image_reader.dart';
import 'package:coinsole/features/transactions/application/services/transaction_service.dart';
import 'package:coinsole/features/transactions/data/repositories/payment_image_repository.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PaymentImageService {
  PaymentImageService(this._images, this._transactions);

  final PaymentImageRepository _images;
  final TransactionService _transactions;

  /// Salinan sementara gambar yang dipilih; kosong bila dibatalkan.
  Future<List<String>> pick() => _images.pick();

  Future<void> discard(String path) => _images.discard(path);

  /// Gambar yang gagal dibaca tidak menghalangi gambar lain. Salinan [path]
  /// tidak dihapus di sini karena masih ditampilkan di sheet hasil.
  Future<ImageReadResult> read(String path, {required DateTime today}) async {
    try {
      return readPaymentImage(await _images.recognize(path), today: today);
    } catch (_) {
      return const UnreadableImage();
    }
  }

  /// Nominal yang sudah tercatat pada tanggal hasil scan: dari basis data dan
  /// dari [session] yang belum disimpan.
  Future<Map<String, Set<double>>> recordedAmounts(
    Iterable<ImageReadResult> results, {
    required ResolvedSession session,
    required DateTime today,
  }) async {
    final dates = {for (final r in results) formatLineDate(r.date ?? today)};
    final saved = await _transactions.amountsByDate(dates);
    final recorded = {
      for (final d in dates) d: {...?saved[d]},
    };
    for (final line in session.lines) {
      final amount = switch (line.parsed) {
        EntryLine(isIncome: false, :final amount) => amount,
        TransferLine(:final amount) => amount,
        _ => null,
      };
      if (amount != null) recorded[formatLineDate(line.date)]?.add(amount);
    }
    return recorded;
  }

  /// Menyusun teks baris beserta kategori dari riwayat keterangan yang sama.
  Future<List<ImportLine>> compose(
    List<ImportEntry> entries, {
    required List<AccountModel> accounts,
    required List<CategoryModel> categories,
  }) async {
    final suggested = await _transactions.suggestCategoryIds([
      for (final key in {for (final e in entries) ..._keysOf(e.description)})
        (key: key, type: 'expense'),
    ]);
    final accountAliases = buildAccountAliases([
      for (final a in accounts) (id: a.id, name: a.name),
    ]);
    final categoryAliases = buildCategoryAliases(categories);

    CategoryModel? categoryOf(String description) {
      for (final key in _keysOf(description)) {
        final id = suggested[suggestionKey(key, 'expense')];
        for (final c in categories) {
          if (c.id == id && !c.isArchived) return c;
        }
      }
      return null;
    }

    return [
      for (final e in entries)
        ImportLine(
          date: e.date,
          text: composeImportLine(
            description: e.description,
            amount: e.amount,
            account: accounts.where((a) => a.id == e.accountId).firstOrNull,
            category: categoryOf(e.description),
            accounts: accountAliases,
            categories: categoryAliases,
          ),
        ),
    ];
  }

  /// Keterangan lengkap lebih dulu, lalu tanpa akhiran `xN`.
  static List<String> _keysOf(String description) {
    final full = normalizeLineText(description);
    final bare = full.replaceFirst(RegExp(r' x\d+$'), '');
    return [
      if (full.isNotEmpty) full,
      if (bare != full && bare.isNotEmpty) bare,
    ];
  }
}

/// Rekening awal: hanya bila app sumbernya dikenali dan tepat satu rekening
/// bernama sesuai. Metode bayar di struk tidak dipakai untuk menebak.
int? defaultAccountId(ImageReadResult result, List<AccountModel> accounts) {
  if (result is! PaymentRead || result.source != SourceApp.jago) return null;
  final matches = [
    for (final a in accounts)
      if (a.name.toLowerCase().contains('jago')) a.id,
  ];
  return matches.length == 1 ? matches.single : null;
}

/// Peringatan hasil baca untuk pengguna; tidak menghalangi penambahan.
List<String> readWarnings(ImageReadResult result) => [
  if (result is ReceiptRead)
    if (result.total == null)
      'Total not found'
    else if (result.total != result.itemsTotal)
      'Items ${CurrencyFormatter.input(result.itemsTotal)} ≠ '
          'total ${CurrencyFormatter.input(result.total!)}',
  if (result is PaymentRead && result.merchant == null) 'Merchant not found',
  if (result.date == null && result.entries().isNotEmpty)
    'Date not found, using today',
];

/// Indeks hasil yang tanggal dan salah satu nominalnya sudah ada di [recorded]
/// atau di gambar lain. Hanya penanda: hasilnya tetap dapat ditambahkan.
Set<int> findDuplicates(
  List<ImageReadResult> results, {
  required Map<String, Set<double>> recorded,
  required DateTime today,
}) {
  final keys = [for (final r in results) formatLineDate(r.date ?? today)];
  final found = <int>{};
  for (var i = 0; i < results.length; i++) {
    final amounts = results[i].amounts;
    final others = {
      ...?recorded[keys[i]],
      for (var k = 0; k < results.length; k++)
        if (k != i && keys[k] == keys[i]) ...results[k].amounts,
    };
    if (amounts.any(others.contains)) found.add(i);
  }
  return found;
}

final paymentImageServiceProvider = Provider<PaymentImageService>(
  (ref) => PaymentImageService(
    ref.watch(paymentImageRepositoryProvider),
    ref.watch(transactionServiceProvider),
  ),
);
