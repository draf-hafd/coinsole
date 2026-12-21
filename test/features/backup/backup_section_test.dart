import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_toggle.dart';
import 'package:coinsole/features/backup/presentation/screens/widgets/backup_section.dart';
import 'package:coinsole/features/backup/presentation/screens/widgets/restore_decision_dialog.dart';
import 'package:coinsole/features/backup/presentation/states/backup_state.dart';

Future<Widget> _host(
  Map<String, Object> values, {
  BackupAction? running,
}) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      if (running != null)
        backupRunningActionProvider.overrideWith((ref) => running),
    ],
    child: const MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: BackupSection())),
    ),
  );
}

Future<void> _setNarrowSurface(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(320, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

Finder _spinnerInsideButton(String label) => find.descendant(
      of: find.ancestor(
        of: find.text(label),
        matching: find.byType(AppButton),
      ),
      matching: find.byType(CircularProgressIndicator),
    );

void main() {
  _sectionLayoutTests();
  testWidgets('shows the restore-decision banner instead of the synced row',
      (tester) async {
    await tester.pumpWidget(await _host({
      'backup_spreadsheet_id': 'sheet123',
      'backup_account_email': 'user@example.com',
      'backup_needs_restore_decision': true,
      'backup_remote_tx_count': 142,
    }));
    await tester.pump();

    expect(find.textContaining('142 transactions'), findsOneWidget);
    expect(find.textContaining('Synced'), findsNothing);
    expect(find.text('KEEP LOCAL'), findsOneWidget);
  });

  testWidgets('falls back to generic copy when the remote count is unknown',
      (tester) async {
    await tester.pumpWidget(await _host({
      'backup_spreadsheet_id': 'sheet123',
      'backup_needs_restore_decision': true,
    }));
    await tester.pump();

    expect(find.textContaining('Drive holds a backup'), findsOneWidget);
  });

  testWidgets('keeping local data dismisses the banner', (tester) async {
    await tester.pumpWidget(await _host({
      'backup_spreadsheet_id': 'sheet123',
      'backup_needs_restore_decision': true,
      'backup_remote_tx_count': 142,
    }));
    await tester.pump();

    await tester.tap(find.text('KEEP LOCAL'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('142 transactions'), findsNothing);
    expect(find.textContaining('Synced'), findsOneWidget);
  });

  testWidgets('shows the synced row when no decision is pending',
      (tester) async {
    await tester.pumpWidget(await _host({
      'backup_spreadsheet_id': 'sheet123',
      'backup_account_email': 'user@example.com',
    }));
    await tester.pump();

    expect(find.textContaining('Synced'), findsOneWidget);
    expect(find.text('KEEP LOCAL'), findsNothing);
  });

  testWidgets('a running restore spins the Restore button, not Backup Now',
      (tester) async {
    await tester.pumpWidget(await _host(
      {
        'backup_spreadsheet_id': 'sheet123',
        'backup_account_email': 'user@example.com',
      },
      running: BackupAction.restore,
    ));
    await tester.pump();

    expect(_spinnerInsideButton('RESTORE'), findsOneWidget);
    expect(_spinnerInsideButton('BACKUP NOW'), findsNothing);
    expect(_spinnerInsideButton('DISCONNECT'), findsNothing);
  });

  testWidgets('a running backup spins Backup Now, not Restore', (tester) async {
    await tester.pumpWidget(await _host(
      {
        'backup_spreadsheet_id': 'sheet123',
        'backup_account_email': 'user@example.com',
      },
      running: BackupAction.backup,
    ));
    await tester.pump();

    expect(_spinnerInsideButton('BACKUP NOW'), findsOneWidget);
    expect(_spinnerInsideButton('RESTORE'), findsNothing);
  });

  testWidgets('a running keep-local spins the banner Keep Local button',
      (tester) async {
    await tester.pumpWidget(await _host(
      {
        'backup_spreadsheet_id': 'sheet123',
        'backup_needs_restore_decision': true,
        'backup_remote_tx_count': 142,
      },
      running: BackupAction.keepLocal,
    ));
    await tester.pump();

    expect(_spinnerInsideButton('KEEP LOCAL'), findsOneWidget);
    expect(_spinnerInsideButton('BACKUP NOW'), findsNothing);
  });

  testWidgets('banner lays out without overflow on a narrow screen',
      (tester) async {
    await _setNarrowSurface(tester);
    await tester.pumpWidget(await _host({
      'backup_spreadsheet_id': 'sheet123',
      'backup_account_email': 'averylongaccountname@example.com',
      'backup_needs_restore_decision': true,
      'backup_remote_tx_count': 148291,
    }));
    await tester.pump();

    expect(find.text('KEEP LOCAL'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('decision dialog lays out without overflow on a narrow screen',
      (tester) async {
    await _setNarrowSurface(tester);
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    showRestoreDecisionDialog(ctx, transactionCount: 148291);
    await tester.pumpAndSettle();

    expect(find.text('Backup found'), findsOneWidget);
    expect(find.text('RESTORE'), findsOneWidget);
    expect(find.text('KEEP LOCAL'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('decision dialog returns keepLocal, restore, or null on dismiss',
      (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    final keepLocal = showRestoreDecisionDialog(ctx, transactionCount: 1);
    await tester.pumpAndSettle();
    expect(find.textContaining('1 transaction '), findsOneWidget);
    await tester.tap(find.text('KEEP LOCAL'));
    await tester.pumpAndSettle();
    expect(await keepLocal, RestoreDecision.keepLocal);

    final restore = showRestoreDecisionDialog(ctx, transactionCount: 3);
    await tester.pumpAndSettle();
    await tester.tap(find.text('RESTORE'));
    await tester.pumpAndSettle();
    expect(await restore, RestoreDecision.restore);

    final dismissed = showRestoreDecisionDialog(ctx, transactionCount: 3);
    await tester.pumpAndSettle();
    Navigator.of(ctx).pop();
    await tester.pumpAndSettle();
    expect(await dismissed, isNull);
  });
}

void _sectionLayoutTests() {
  final now = DateTime(2026, 12, 17, 12);
  group('relativeSyncLabel', () {
    test('null -> Never', () => expect(relativeSyncLabel(null, now), 'Never'));
    test('< 1 min -> now', () {
      expect(relativeSyncLabel(now.subtract(const Duration(seconds: 30)), now),
          'now');
    });
    test('minutes', () {
      expect(relativeSyncLabel(now.subtract(const Duration(minutes: 2)), now),
          '2m');
    });
    test('hours', () {
      expect(relativeSyncLabel(now.subtract(const Duration(hours: 3)), now),
          '3h');
    });
    test('days', () {
      expect(
          relativeSyncLabel(now.subtract(const Duration(days: 5)), now), '5d');
    });
    test('> 30 days -> d MMM', () {
      expect(relativeSyncLabel(DateTime(2026, 10, 1), now), '1 Oct');
    });
  });

  group('BackupSection connected layout', () {
    Future<Widget> host({DateTime? last, bool pending = false}) => _host({
          'backup_spreadsheet_id': 'sheet123',
          'backup_account_email': 'user@example.com',
          if (last != null) 'backup_last_at': last.toIso8601String(),
        });

    testWidgets('element order and sizes', (tester) async {
      await tester.pumpWidget(await host());
      await tester.pump();

      double y(Finder f) => tester.getTopLeft(f).dy;
      final title = find.text('Google Sheets');
      final email = find.text('user@example.com');
      final auto = find.text('Auto-backup');
      final backup = find.text('BACKUP NOW');
      final restore = find.text('RESTORE');
      final disconnect = find.text('DISCONNECT');

      expect(y(title), lessThan(y(email)));
      expect(y(email), lessThan(y(auto)));
      expect(y(auto), lessThan(y(backup)));
      expect(y(backup), y(restore));
      expect(y(backup), lessThan(y(disconnect)));
      expect(find.byKey(const Key('backup-divider')), findsOneWidget);

      // status rata kanan di baris judul
      final status = find.byKey(const Key('backup-sync-status'));
      expect(tester.getCenter(status).dy, closeTo(tester.getCenter(title).dy + 8, 12));
      expect(tester.getTopRight(status).dx,
          greaterThan(tester.getCenter(title).dx));

      // Disconnect selebar kartu
      final card = tester.getRect(find.byType(AppCard));
      final disc = tester.getRect(find.ancestor(
          of: disconnect, matching: find.byType(AppButton)));
      expect(disc.width, card.width - 32);
      expect(find.byType(AppCard), findsOneWidget);
      expect(tester.widget<AppCard>(find.byType(AppCard)).bordered, isFalse);
    });

    Future<void> expectFlushRight(
      WidgetTester tester,
      Map<String, Object> extra,
    ) async {
      await tester.pumpWidget(await _host({
        'backup_spreadsheet_id': 'sheet123',
        'backup_account_email': 'user@example.com',
        ...extra,
      }));
      await tester.pump();
      final status = find.byKey(const Key('backup-sync-status'));
      final card = tester.getRect(find.byType(AppCard));
      expect(tester.getTopRight(status).dx, closeTo(card.right - 16, 0.5));
      final toggle = tester.getRect(find.byType(AppToggle));
      expect(tester.getTopRight(status).dx, closeTo(toggle.right, 0.5));
    }

    testWidgets('status pendek (Never) menempel di tepi kanan isi kartu',
        (tester) async {
      await expectFlushRight(tester, {});
      expect(find.text('Synced · Never'), findsOneWidget);
    });

    testWidgets('status panjang menempel di tepi kanan isi kartu',
        (tester) async {
      await expectFlushRight(tester, {'backup_pending': true});
      expect(find.text('Changes not backed up yet'), findsOneWidget);
    });

    testWidgets('status Synced · 2m', (tester) async {
      await tester.pumpWidget(await host(
        last: DateTime.now().subtract(const Duration(minutes: 2, seconds: 5)),
      ));
      await tester.pump();
      expect(find.text('Synced · 2m'), findsOneWidget);
    });

    testWidgets('Backup Now dan Restore memakai varian accent/surface',
        (tester) async {
      await tester.pumpWidget(await host());
      await tester.pump();
      AppButton btn(String l) => tester.widget<AppButton>(find.ancestor(
          of: find.text(l), matching: find.byType(AppButton)));
      expect(btn('BACKUP NOW').variant, AppButtonVariant.accent);
      expect(btn('RESTORE').variant, AppButtonVariant.surface);
      expect(btn('BACKUP NOW').icon, isNull);
      expect(btn('RESTORE').icon, isNull);
    });
  });
}
