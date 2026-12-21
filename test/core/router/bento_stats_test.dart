import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/features/budgets/domain/models/daily_allowance.dart';
import 'package:coinsole/features/dashboard/domain/models/transaction_summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionSummary _summary(int n) => TransactionSummary(
  totalIncome: 0,
  totalExpense: 0,
  balance: 0,
  transactionCount: n,
);

AsyncValue<DailyAllowance> _allow(DailyAllowance a) => AsyncData(a);

void main() {
  test('periode berjalan dengan data', () {
    final r = buildBentoStats(
      allowance: _allow(
        const DailyAllowance(
          mode: AllowanceMode.current,
          basis: 10000000,
          spent: 6700000,
          perDay: 362111,
        ),
      ),
      summary: AsyncData(_summary(14)),
      hasPin: true,
    );
    expect(r.stats.home, 'Rp 362,1 rb/day');
    expect(r.stats.history, '14 entries');
    expect(r.stats.chart, '67% used');
    expect(r.stats.settings, 'accounts · pin');
    expect(r.showLock, isTrue);
  });

  test('transaksi baru memperbarui jumlah', () {
    final r = buildBentoStats(
      allowance: _allow(const DailyAllowance(mode: AllowanceMode.current)),
      summary: AsyncData(_summary(15)),
      hasPin: false,
    );
    expect(r.stats.history, '15 entries');
  });

  test('pengeluaran melebihi basis tidak dipotong', () {
    final r = buildBentoStats(
      allowance: _allow(
        const DailyAllowance(
          mode: AllowanceMode.current,
          basis: 1000,
          spent: 1120,
        ),
      ),
      summary: AsyncData(_summary(1)),
      hasPin: true,
    );
    expect(r.stats.chart, '112% used');
  });

  test('tanpa periode → strip', () {
    final r = buildBentoStats(
      allowance: _allow(const DailyAllowance(mode: AllowanceMode.noPeriod)),
      summary: AsyncData(_summary(0)),
      hasPin: true,
    );
    expect(r.stats.home, '--');
    expect(r.stats.chart, '--');
  });

  test('basis nol → strip, bukan 0% atau Infinity%', () {
    final r = buildBentoStats(
      allowance: _allow(
        const DailyAllowance(mode: AllowanceMode.current, perDay: 0),
      ),
      summary: AsyncData(_summary(0)),
      hasPin: true,
    );
    expect(r.stats.chart, '--');
  });

  test('basis nol → angka Home strip di semua mode berperiode', () {
    for (final mode in [
      AllowanceMode.current,
      AllowanceMode.past,
      AllowanceMode.upcoming,
    ]) {
      final r = buildBentoStats(
        allowance: _allow(
          DailyAllowance(mode: mode, spent: 18000, perDay: 600),
        ),
        summary: AsyncData(_summary(1)),
        hasPin: true,
      );
      expect(r.stats.home, '--', reason: mode.name);
    }
  });

  test('loading dan error → strip tanpa melempar', () {
    final loading = buildBentoStats(
      allowance: const AsyncLoading(),
      summary: const AsyncLoading(),
      hasPin: null,
    );
    expect(loading.stats.home, '--');
    expect(loading.stats.history, '--');
    expect(loading.stats.chart, '--');
    expect(loading.showLock, isFalse);

    final err = buildBentoStats(
      allowance: AsyncError(Exception('x'), StackTrace.empty),
      summary: AsyncError(Exception('x'), StackTrace.empty),
      hasPin: true,
    );
    expect(err.stats.home, '--');
    expect(err.stats.history, '--');
    expect(err.stats.settings, 'accounts · pin');
  });

  test('Lock app hanya bila PIN true', () {
    bool lock(bool? pin) => buildBentoStats(
      allowance: const AsyncLoading(),
      summary: const AsyncLoading(),
      hasPin: pin,
    ).showLock;
    expect(lock(true), isTrue);
    expect(lock(false), isFalse);
    expect(lock(null), isFalse);
  });
}
