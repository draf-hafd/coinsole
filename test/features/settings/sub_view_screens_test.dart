import 'package:coinsole/core/widgets/app_fab.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/presentation/screens/categories_screen.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/screens/salary_periods_screen.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelarticons/pixel.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget screen,
  List<Override> overrides,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(home: screen),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final year = DateTime.now().year;

  testWidgets('SalaryPeriodsScreen: judul, kembali, daftar, tombol tambah', (
    tester,
  ) async {
    await _pump(tester, const SalaryPeriodsScreen(), [
      salaryPeriodProvider.overrideWith(
        (ref) async => [
          SalaryPeriodModel(
            id: 1,
            name: 'Period A',
            startDate: '$year-01-01',
            endDate: '$year-01-31',
          ),
        ],
      ),
    ]);
    expect(find.text('Salary Periods'), findsOneWidget);
    expect(find.byIcon(Pixel.arrowleft), findsOneWidget);
    expect(find.text('Period A'), findsOneWidget);
    await tester.tap(find.byType(AppFab));
    await tester.pumpAndSettle();
    expect(find.text('New salary period'), findsOneWidget);
  });

  testWidgets('CategoriesScreen: judul, kembali, daftar, tombol tambah', (
    tester,
  ) async {
    await _pump(tester, const CategoriesScreen(), [
      categoriesProvider.overrideWith(
        (ref) async => [
          const CategoryModel(id: 1, name: 'Food', type: 'expense'),
          const CategoryModel(id: 2, name: 'Pay', type: 'income'),
        ],
      ),
    ]);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.byIcon(Pixel.arrowleft), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Pay'), findsOneWidget);
    await tester.tap(find.byType(AppFab));
    await tester.pumpAndSettle();
    expect(find.text('New category'), findsOneWidget);
  });
}
