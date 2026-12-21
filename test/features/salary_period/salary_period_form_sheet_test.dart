import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/controllers/salary_period_controller.dart';
import 'package:coinsole/features/salary_period/presentation/screens/widgets/salary_period_form_sheet.dart';

class _RecordingController extends SalaryPeriodController {
  _RecordingController(super.ref);

  final saved = <double?>[];

  @override
  Future<void> create({
    required String name,
    required String startDate,
    required String endDate,
    double? salaryAmount,
  }) async {
    saved.add(salaryAmount);
  }

  @override
  Future<void> update({
    required int id,
    required String name,
    required String startDate,
    required String endDate,
    double? salaryAmount,
  }) async {
    saved.add(salaryAmount);
  }
}

void main() {
  late _RecordingController controller;
  SalaryPeriodFormResult? result;

  Future<void> open(
    WidgetTester tester, {
    SalaryPeriodModel? existing,
    DateTime? today,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (today != null) todayProvider.overrideWithValue(today),
          salaryPeriodControllerProvider.overrideWith((ref) {
            controller = _RecordingController(ref);
            return controller;
          }),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => result =
                    await SalaryPeriodFormSheet.show(
                      context,
                      existing: existing,
                    ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('an empty salary amount saves without a salary',
      (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Juli');
    await save(tester, 'Save period');
    expect(controller.saved, [null]);
  });

  testWidgets('a typed salary amount is grouped and saved as a number',
      (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Juli');
    await tester.enterText(find.byType(TextFormField).at(1), '7500000');
    await tester.pump();
    expect(find.text('7.500.000'), findsOneWidget);
    await save(tester, 'Save period');
    expect(controller.saved, [7500000.0]);
  });

  testWidgets('an existing salary is prefilled with thousands dots',
      (tester) async {
    await open(
      tester,
      existing: const SalaryPeriodModel(
        id: 1,
        name: 'Juli',
        startDate: '2026-07-01',
        endDate: '2026-07-31',
        salaryAmount: 8000000,
      ),
    );
    expect(find.text('8.000.000'), findsOneWidget);
    await save(tester, 'Save changes');
    expect(controller.saved, [8000000.0]);
  });

  const july = SalaryPeriodModel(
    id: 1,
    name: 'Juli',
    startDate: '2026-07-01',
    endDate: '2026-07-31',
  );

  testWidgets('new period: fields, side-by-side dates, CTA, no delete', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('New salary period'), findsOneWidget);
    expect(find.text('NAME'), findsOneWidget);
    expect(find.text('START DATE'), findsOneWidget);
    expect(find.text('END DATE'), findsOneWidget);
    expect(find.text('SALARY AMOUNT (OPTIONAL)'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('END DATE')).dy,
      tester.getTopLeft(find.text('START DATE')).dy,
    );
    expect(find.byIcon(Pixel.calendar), findsNWidgets(2));
    expect(find.text('Save period'), findsOneWidget);
    expect(find.byType(AppSheetDeleteAction), findsNothing);
  });

  testWidgets('days label shows the length, with active when it covers today', (
    tester,
  ) async {
    await open(tester, existing: july, today: DateTime(2026, 12, 17));
    expect(find.text('31 days'), findsOneWidget);
    expect(find.text('31 days · active'), findsNothing);
    expect(find.text('1 Jul 2026'), findsOneWidget);
  });

  testWidgets('days label is active when today is inside the range', (
    tester,
  ) async {
    await open(tester, existing: july, today: DateTime(2026, 7, 10));
    expect(find.text('31 days · active'), findsOneWidget);
  });

  testWidgets('days label changes when the end date changes', (tester) async {
    await open(tester, existing: july, today: DateTime(2026, 12, 17));
    await tester.tap(find.text('31 Jul 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('15 days'), findsOneWidget);
    expect(find.text('31 days'), findsNothing);
  });

  testWidgets('delete in the header of an edit sheet returns deleted', (
    tester,
  ) async {
    await open(tester, existing: july);
    expect(find.text('Edit salary period'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);
    await tester.tap(find.byType(AppSheetDeleteAction));
    await tester.pumpAndSettle();
    expect(result, SalaryPeriodFormResult.deleted);
  });

  testWidgets('saving closes the sheet with saved', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Juli');
    await save(tester, 'Save period');
    expect(result, SalaryPeriodFormResult.saved);
  });
}
