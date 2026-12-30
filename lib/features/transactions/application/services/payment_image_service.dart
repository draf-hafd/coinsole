import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/transactions/application/services/history_matcher.dart';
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

  /// Hitungan transaksi tercatat pada tanggal-tanggal di riwayat: dari basis
  /// data dan dari [session] yang belum disimpan.
  Future<Map<RecordedKey, int>> recordedCounts(
    Iterable<ImageReadResult> results, {
    required ResolvedSession session,
  }) async {
    final dates = {
      for (final r in results.whereType<HistoryRead>())
        for (final row in r.rows) formatLineDate(row.date),
    };
    final counts = {...await _transactions.countsByDate(dates)};
    for (final line in session.lines) {
      final (type, amount) = switch (line.parsed) {
        EntryLine(:final type, :final amount) => (type, amount),
        TransferLine(:final amount) => ('transfer', amount),
        _ => ('', null),
      };
      final date = formatLineDate(line.date);
      if (amount == null || !dates.contains(date)) continue;
      counts.update(
        (date: date, type: type, amount: amount),
        (n) => n + 1,
        ifAbsent: () => 1,
      );
    }
    return counts;
  }

  /// Menyusun teks baris beserta kategori dari riwayat keterangan yang sama.
  Future<List<ImportLine>> compose(
    List<ImportEntry> entries, {
    required List<AccountModel> accounts,
    required List<CategoryModel> categories,
  }) async {
    final suggested = await _transactions.suggestCategoryIds([
      for (final request in {
        for (final e in entries)
          if (e.kind != ImportKind.transfer)
            for (final key in _keysOf(e.description))
              (key: key, type: e.kind.name),
      })
        request,
    ]);
    final accountAliases = buildAccountAliases([
      for (final a in accounts) (id: a.id, name: a.name),
    ]);
    final categoryAliases = buildCategoryAliases(categories);

    AccountModel? accountOf(int? id) =>
        accounts.where((a) => a.id == id).firstOrNull;

    CategoryModel? categoryOf(ImportEntry entry) {
      for (final key in _keysOf(entry.description)) {
        final id = suggested[suggestionKey(key, entry.kind.name)];
        for (final c in categories) {
          if (c.id == id && !c.isArchived) return c;
        }
      }
      return null;
    }

    String textOf(ImportEntry e) {
      final account = accountOf(e.accountId);
      final other = accountOf(e.otherAccountId);
      if (e.kind == ImportKind.transfer && account != null && other != null) {
        final incoming = e.flow == HistoryFlow.incoming;
        return composeTransferLine(
          from: incoming ? other : account,
          to: incoming ? account : other,
          amount: e.amount,
        );
      }
      return composeImportLine(
        description: e.description,
        amount: e.amount,
        account: account,
        category: categoryOf(e),
        accounts: accountAliases,
        categories: categoryAliases,
        isIncome: e.kind == ImportKind.income,
      );
    }

    return [for (final e in entries) ImportLine(date: e.date, text: textOf(e))];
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
  final fromJago =
      result is HistoryRead ||
      result is PaymentRead && result.source == SourceApp.jago;
  if (!fromJago) return null;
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
  if (result is HistoryRead && result.hasCutRows) 'Some rows were cut off',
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
