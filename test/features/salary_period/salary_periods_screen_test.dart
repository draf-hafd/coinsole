import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/widgets/app_command_bar.dart';
import 'package:coinsole/core/widgets/app_fab.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/controllers/salary_period_controller.dart';
import 'package:coinsole/features/salary_period/presentation/screens/salary_periods_screen.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelarticons/pixel.dart';

class _FakeSalaryPeriodController implements SalaryPeriodController {
  _FakeSalaryPeriodController(this.items);

  Ref? _ref;
  final List<SalaryPeriodModel> items;
  final List<int> deletedIds = [];

  void attach(Ref ref) => _ref = ref;

  @override
  Future<void> create({
    required String name,
    required String startDate,
    required String endDate,
    double? salaryAmount,
  }) async {
    items.add(
      SalaryPeriodModel(
        id: items.length + 100,
        name: name,
        startDate: startDate,
        endDate: endDate,
        salaryAmount: salaryAmount,
      ),
    );
    _ref?.invalidate(salaryPeriodProvider);
  }

  @override
  Future<void> update({
    required int id,
    required String name,
    required String startDate,
    required String endDate,
    double? salaryAmount,
  }) async {
    final idx = items.indexWhere((p) => p.id == id);
    if (idx >= 0) {
      items[idx] = SalaryPeriodModel(
        id: id,
        name: name,
        startDate: startDate,
        endDate: endDate,
        salaryAmount: salaryAmount,
      );
    }
    _ref?.invalidate(salaryPeriodProvider);
  }

  @override
  Future<void> delete(int id) async {
    deletedIds.add(id);
    items.removeWhere((p) => p.id == id);
    _ref?.invalidate(salaryPeriodProvider);
  }
}

List<SalaryPeriodModel> _samplePeriods() => [
      const SalaryPeriodModel(
        id: 100,
        name: 'December 2026',
        startDate: '2026-11-25',
        endDate: '2026-12-24',
        salaryAmount: 12500000,
      ),
      const SalaryPeriodModel(
        id: 101,
        name: 'November 2026',
        startDate: '2026-10-25',
        endDate: '2026-11-24',
        salaryAmount: 12500000,
      ),
      const SalaryPeriodModel(
        id: 102,
        name: 'July 2026',
        startDate: '2026-06-25',
        endDate: '2026-07-24',
      ),
      for (var m = 1; m <= 12; m++)
        SalaryPeriodModel(
          id: m,
          name: 'Period 2025-$m',
          startDate: '2025-${m.toString().padLeft(2, '0')}-01',
          endDate: '2025-${m.toString().padLeft(2, '0')}-24',
          salaryAmount: 10000000,
        ),
    ];

final _fixedToday = DateTime(2026, 12, 17);

Future<({ProviderContainer container, _FakeSalaryPeriodController fake})>
    _pumpScreen(
  WidgetTester tester, {
  List<SalaryPeriodModel>? periods,
  DateTime? today,
}) async {
  final store = List<SalaryPeriodModel>.of(periods ?? _samplePeriods());
  final fake = _FakeSalaryPeriodController(store);
  final container = ProviderContainer(
    overrides: [
      todayProvider.overrideWithValue(today ?? _fixedToday),
      salaryPeriodProvider.overrideWith((ref) async => List.of(store)),
      salaryPeriodControllerProvider.overrideWith((ref) => fake..attach(ref)),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: SalaryPeriodsScreen()),
    ),
  );
  await tester.pumpAndSettle();
  return (container: container, fake: fake);
}

void main() {
  testWidgets(
      'kartu aktif menampilkan nama, ACTIVE, 25 Nov – 24 Dec · 30 days, Rp 12.500.000',
      (tester) async {
    await _pumpScreen(tester);

    expect(find.text('ACTIVE PERIOD'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('ACTIVE'), findsOneWidget);
    expect(find.text('25 Nov \u2013 24 Dec · 30 days'), findsOneWidget);
    expect(find.text('Rp 12.500.000'), findsNWidgets(2));
  });

  testWidgets('tanpa periode aktif, seksi ACTIVE PERIOD tidak tampil',
      (tester) async {
    await _pumpScreen(
      tester,
      periods: _samplePeriods().where((p) => p.id != 100).toList(),
    );

    expect(find.text('ACTIVE PERIOD'), findsNothing);
    expect(find.text('November 2026'), findsOneWidget);
  });

  testWidgets(
      '2026 terbuka (2026 · 2 PAST), 2025 terlipat dengan 12 periods, ketuk kartu 2025 membukanya',
      (tester) async {
    await _pumpScreen(tester);

    expect(find.text('2026 · 2 PAST'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('2025'), findsOneWidget);
    expect(find.text('12 periods'), findsOneWidget);
    expect(find.text('Period 2025-12'), findsNothing);

    await tester.tap(find.text('2025'));
    await tester.pumpAndSettle();

    expect(find.text('2025 · 12 PAST'), findsOneWidget);
    expect(find.text('Period 2025-12'), findsOneWidget);
  });

  testWidgets('periode tanpa nominal gaji menampilkan em dash (—)',
      (tester) async {
    await _pumpScreen(tester);

    expect(find.text('July 2026'), findsOneWidget);
    expect(find.text('\u2014'), findsOneWidget);
  });

  testWidgets(
      'geser + konfirmasi menghapus periode dan menampilkan Salary period deleted',
      (tester) async {
    final (:fake, container: _) = await _pumpScreen(tester);

    await tester.drag(find.text('July 2026'), const Offset(-400, 0));
    await tester.pumpAndSettle();

    expect(find.text('Delete period?'), findsOneWidget);
    await tester.tap(find.text('DELETE'));
    await tester.pumpAndSettle();

    expect(fake.deletedIds, [102]);
    expect(find.text('July 2026'), findsNothing);
    expect(find.text('2026 · 1 PAST'), findsOneWidget);
    expect(find.text('Salary period deleted'), findsOneWidget);
  });

  testWidgets('grup yang dibuka tetap terbuka setelah provider dimuat ulang',
      (tester) async {
    final (:container, :fake) = await _pumpScreen(tester);

    await tester.tap(find.text('2025'));
    await tester.pumpAndSettle();
    expect(find.text('Period 2025-12'), findsOneWidget);

    await fake.update(
      id: 12,
      name: 'December 2025 Updated',
      startDate: '2025-12-01',
      endDate: '2025-12-24',
      salaryAmount: 11000000,
    );
    container.invalidate(salaryPeriodProvider);
    await tester.pumpAndSettle();

    expect(find.text('2025 · 12 PAST'), findsOneWidget);
    expect(find.text('December 2025 Updated'), findsOneWidget);
  });

  testWidgets('kosong menampilkan petunjuk No salary periods yet',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayProvider.overrideWithValue(_fixedToday),
          salaryPeriodProvider.overrideWith((ref) async => const []),
        ],
        child: const MaterialApp(home: SalaryPeriodsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No salary periods yet'), findsOneWidget);
    expect(find.byType(AppFab), findsOneWidget);
  });

  testWidgets('error menampilkan tombol coba lagi dan FAB tetap tersedia',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayProvider.overrideWithValue(_fixedToday),
          salaryPeriodProvider.overrideWith(
            (ref) async => throw const Failure(message: 'Failed periods'),
          ),
        ],
        child: const MaterialApp(home: SalaryPeriodsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Failed periods'), findsOneWidget);
    expect(find.text('TRY AGAIN'), findsOneWidget);
    expect(find.byType(AppFab), findsOneWidget);
  });

  testWidgets('FAB membuka sheet New salary period; tanpa bar perintah', (
    tester,
  ) async {
    await _pumpScreen(tester);
    expect(find.byType(AppCommandBar), findsNothing);
    await tester.tap(find.byType(AppFab));
    await tester.pumpAndSettle();
    expect(find.text('New salary period'), findsOneWidget);
  });

  testWidgets('hapus dari sheet Edit: konfirmasi, hapus, Salary period deleted', (
    tester,
  ) async {
    final (:fake, container: _) = await _pumpScreen(tester);
    await tester.tap(find.text('July 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Edit salary period'), findsOneWidget);
    await tester.tap(find.byIcon(Pixel.trash));
    await tester.pumpAndSettle();
    expect(find.text('Edit salary period'), findsNothing);
    expect(find.text('Delete period?'), findsOneWidget);
    await tester.tap(find.text('DELETE'));
    await tester.pumpAndSettle();

    expect(fake.deletedIds, [102]);
    expect(find.text('Salary period deleted'), findsOneWidget);
  });
}
