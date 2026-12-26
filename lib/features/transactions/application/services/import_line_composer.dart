import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_parser.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';

/// Menyusun teks baris `- keterangan nominal Rekening Kategori`.
///
/// `-` di depan mencegah merchant berawalan nama rekening terbaca transfer.
/// Rekening dan kategori di akhir karena parser memilih kecocokan paling kanan.
/// Kategori tidak ditulis bila namanya mengubah rekening, nominal, atau
/// kategori yang terbaca.
String composeImportLine({
  required String description,
  required double amount,
  required List<AccountAlias> accounts,
  required List<CategoryAlias> categories,
  AccountModel? account,
  CategoryModel? category,
}) {
  final text = normalizeLineText(
    description,
  ).replaceFirst(RegExp(r'^[>+\-\s]+'), '');
  final base = [
    '-',
    if (text.isNotEmpty) text,
    CurrencyFormatter.input(amount),
    ?account?.name,
  ].join(' ');
  if (category == null) return base;

  EntryLine parse(String line) =>
      const LineEntryParser().parse(
            line,
            today: DateTime(2000), // hanya dipakai untuk baris tanggal
            accounts: accounts,
            categories: categories,
          )
          as EntryLine;
  final full = '$base ${category.name}';
  final before = parse(base);
  final after = parse(full);
  final safe =
      after.accountId == before.accountId &&
      after.amount == before.amount &&
      after.categoryId == category.id;
  return safe ? full : base;
}
