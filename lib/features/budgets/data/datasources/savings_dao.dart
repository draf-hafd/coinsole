import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/database/app_database.dart';

const _netSavingsSql = '''
SELECT COALESCE(SUM(CASE
    WHEN t.transaction_type = 'transfer'
      AND src.is_savings = 0 AND dst.is_savings = 1 THEN t.amount
    WHEN t.transaction_type = 'transfer'
      AND src.is_savings = 1 AND dst.is_savings = 0 THEN -t.amount
    WHEN t.transaction_type = 'income'
      AND src.is_savings = 1 THEN t.amount
    WHEN t.transaction_type = 'expense'
      AND src.is_savings = 1 THEN -t.amount
    ELSE 0 END), 0) AS net
FROM transactions t
LEFT JOIN accounts src ON src.id = t.account_id
LEFT JOIN accounts dst ON dst.id = t.to_account_id
WHERE t.transaction_type IN ('transfer', 'income', 'expense')
  AND t.transaction_date >= ?
  AND t.transaction_date <= ?
''';

class SavingsDao {
  SavingsDao(this._db);

  final AppDatabase _db;

  Future<double> netSavings(String startDate, String endDate) async {
    final row = await _db
        .customSelect(
          _netSavingsSql,
          variables: [
            Variable.withString(startDate),
            Variable.withString(endDate),
          ],
          readsFrom: {_db.transactions, _db.accounts},
        )
        .getSingle();
    return (row.data['net'] as num).toDouble();
  }
}

final savingsDaoProvider = Provider<SavingsDao>(
  (ref) => SavingsDao(ref.watch(appDatabaseProvider)),
);
