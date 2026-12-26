import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/transactions/application/services/import_line_composer.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_parser.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const jago = AccountModel(id: 1, name: 'Jago', openingBalance: 0);
  const bca = AccountModel(id: 2, name: 'BCA', openingBalance: 0);
  const bcaDigital = AccountModel(id: 3, name: 'BCA Digital', openingBalance: 0);
  const snack = CategoryModel(id: 1, name: 'Snack', type: 'expense');
  const digital = CategoryModel(id: 2, name: 'Digital', type: 'expense');
  const titipBca = CategoryModel(id: 3, name: 'Titip BCA', type: 'expense');
  final accounts = buildAccountAliases([
    for (final a in [jago, bca, bcaDigital]) (id: a.id, name: a.name),
  ]);
  final categories = buildCategoryAliases([snack, digital, titipBca]);

  String compose(
    String description,
    double amount, {
    AccountModel? account,
    CategoryModel? category,
  }) => composeImportLine(
    description: description,
    amount: amount,
    account: account,
    category: category,
    accounts: accounts,
    categories: categories,
  );

  EntryLine parse(String text) =>
      const LineEntryParser().parse(
            text,
            today: DateTime(2026, 12, 24),
            accounts: accounts,
            categories: categories,
          )
          as EntryLine;

  test('keterangan, nominal bertitik, rekening, dan kategori', () {
    expect(
      compose('sedaap aymbwg5s', 15500, account: jago),
      '- sedaap aymbwg5s 15.500 Jago',
    );
    expect(
      compose('tebs cool 330ml', 6200, account: jago, category: snack),
      '- tebs cool 330ml 6.200 Jago Snack',
    );
    expect(compose('  Kopi   TUKU ', 500), '- kopi tuku 500');
    expect(compose('laptop', 12500000), '- laptop 12.500.000');
  });

  test('tanda di awal keterangan dibuang', () {
    expect(compose('> toko', 5000), '- toko 5.000');
    expect(compose('+- toko', 5000), '- toko 5.000');
  });

  test('bolak-balik: tetap pengeluaran dengan nominal dan rekening sama', () {
    const descriptions = [
      'bca expo',
      'aqua 600',
      'toko 24',
      'indomie goreng x3',
      '7 eleven',
      'jago kopi bca',
      '5k laundry',
      '',
    ];
    for (final d in descriptions) {
      for (final account in [jago, bca, bcaDigital]) {
        for (final category in [null, snack, digital, titipBca]) {
          final text = compose(d, 21700, account: account, category: category);
          final line = parse(text);
          expect(line.isIncome, isFalse, reason: text);
          expect(line.amount, 21700, reason: text);
          expect(line.accountId, account.id, reason: text);
        }
      }
    }
  });

  test('tanpa rekening: terbaca tanpa rekening', () {
    for (final d in ['bca expo', 'aqua 600', '']) {
      final line = parse(compose(d, 21700));
      expect((line.amount, line.accountId), (21700.0, null), reason: d);
    }
  });

  test('nama rekening di dalam merchant dikenali seperti saat mengetik', () {
    final text = compose('warung bca', 21700);
    expect(text, '- warung bca 21.700');
    expect(parse(text).accountId, bca.id);
    expect(parse(compose('warung bca', 21700, account: jago)).accountId, 1);
  });

  test('kategori yang mengubah rekening tidak ditulis', () {
    expect(
      compose('pulsa', 5000, account: bca, category: digital),
      '- pulsa 5.000 BCA',
    );
    expect(
      compose('pulsa', 5000, account: jago, category: titipBca),
      isNot(contains('Titip')),
    );
    expect(
      compose('pulsa', 5000, account: jago, category: digital),
      '- pulsa 5.000 Jago', // "Digital" terbaca sebagai rekening BCA Digital
    );
  });
}
