import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/database/app_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('an empty database gets accounts and this month as a period', () async {
    await db.seedFirstRunData(DateTime(2026, 12, 21));

    expect(await db.select(db.categories).get(), isNotEmpty);

    final accounts = await db.select(db.accounts).get();
    expect(accounts.map((a) => (a.name, a.color, a.sortOrder)), [
      ('Cash', '#7D9B76', 0),
      ('Bank', '#4A7C8C', 1),
    ]);
    for (final a in accounts) {
      expect(a.openingBalance, 0);
      expect(a.isSavings, isFalse);
      expect(a.isArchived, isFalse);
    }

    final period = (await db.select(db.salaryPeriods).get()).single;
    expect(period.name, 'Dec 2026');
    expect(period.startDate, '2026-12-01');
    expect(period.endDate, '2026-12-31');
    expect(period.salaryAmount, isNull);
  });

  test(
    'existing data is left alone, even without accounts or periods',
    () async {
      await db
          .into(db.categories)
          .insert(CategoriesCompanion.insert(name: 'Meal', type: 'expense'));

      await db.seedFirstRunData(DateTime(2026, 12, 21));

      expect((await db.select(db.categories).get()).single.name, 'Meal');
      expect(await db.select(db.accounts).get(), isEmpty);
      expect(await db.select(db.salaryPeriods).get(), isEmpty);
    },
  );

  test('seeding twice adds nothing', () async {
    await db.seedFirstRunData(DateTime(2026, 12, 21));
    final categories = (await db.select(db.categories).get()).length;

    await db.seedFirstRunData(DateTime(2027, 1, 3));

    expect((await db.select(db.categories).get()).length, categories);
    expect((await db.select(db.accounts).get()).length, 2);
    expect((await db.select(db.salaryPeriods).get()).length, 1);
  });

  test('February ends on its last day, leap years included', () async {
    await db.seedFirstRunData(DateTime(2028, 2, 10));

    final period = (await db.select(db.salaryPeriods).get()).single;
    expect(period.name, 'Feb 2028');
    expect(period.endDate, '2028-02-29');
  });
}
