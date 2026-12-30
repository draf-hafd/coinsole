import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/theme/app_theme.dart';
import 'package:coinsole/features/transactions/presentation/controllers/capture_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/capture_screen.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_banner.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_editor.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_extra_keys.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_picker_list.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_preview_panel.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preview mengalah pada area ketik saat ruang sempit.
void main() {
  late AppDatabase db;
  final start = DateTime(2026, 12, 11);

  // Font asli: font tes jauh lebih lebar sehingga teks membungkus.
  setUpAll(() async {
    final loader = FontLoader('IBMPlexMono');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(rootBundle.load('assets/fonts/IBMPlexMono-$weight.ttf'));
    }
    await loader.load();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(id: const Value(1), name: 'BCA'));
    await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: const Value(1),
            name: 'Coffee',
            type: 'expense',
          ),
        );
  });
  tearDown(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pumpAndSettle();
  }

  late ProviderContainer container;
  CaptureController ctl() =>
      container.read(captureControllerProvider(start).notifier);

  Future<void> open(
    WidgetTester tester, {
    required Size size,
    required double top,
    required double keyboard,
    required int entries,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.view.padding = FakeViewPadding(top: top);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: CaptureScreen(startDate: start),
        ),
      ),
    );
    await settle(tester);
    container = ProviderScope.containerOf(
      tester.element(find.byType(CaptureScreen)),
    );
    if (entries > 0) {
      ctl().paste(
        1,
        '',
        [for (var i = 1; i <= entries; i++) 'kopi$i ${i}k bca'].join('\n'),
        '',
      );
    }
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    await settle(tester);
  }

  double typingArea(WidgetTester tester) => tester
      .getSize(
        find
            .descendant(
              of: find.byType(CaptureEditor),
              matching: find.byType(SingleChildScrollView),
            )
            .first,
      )
      .height;
  int level(WidgetTester tester) => tester
      .widget<CapturePreviewPanel>(find.byType(CapturePreviewPanel))
      .level;
  double previewHeight(WidgetTester tester) =>
      tester.getSize(find.byType(CapturePreviewPanel)).height;

  void expectUsable(WidgetTester tester, double keyboard, double minimum) {
    expect(tester.takeException(), isNull);
    expect(typingArea(tester), greaterThanOrEqualTo(minimum));
    final bottom = tester.view.physicalSize.height - keyboard;
    final scan = tester.getRect(find.byKey(const ValueKey('scan-receipt')));
    expect(scan.bottom, lessThan(bottom));
    // Baris berfokus terlihat di dalam area gulir.
    final focused = container
        .read(captureControllerProvider(start))
        .focusedLineId;
    final line = tester.getRect(find.byKey(ValueKey('field-$focused')));
    final area = tester.getRect(
      find
          .descendant(
            of: find.byType(CaptureEditor),
            matching: find.byType(SingleChildScrollView),
          )
          .first,
    );
    expect(line.top, greaterThanOrEqualTo(area.top - 0.5));
    expect(line.top + 24, lessThanOrEqualTo(area.bottom + 0.5));
  }

  for (final (width, height, top, keyboard, minimum) in [
    (320.0, 568.0, 20.0, 216.0, 72.0),
    (320.0, 568.0, 20.0, 253.0, 32.0),
    (375.0, 667.0, 20.0, 260.0, 72.0),
    (390.0, 844.0, 47.0, 336.0, 72.0),
    (411.0, 914.0, 52.0, 300.0, 72.0),
  ]) {
    for (final entries in [0, 1, 7]) {
      testWidgets(
        '${width.toInt()}x${height.toInt()} keyboard ${keyboard.toInt()}, '
        '$entries entri',
        (tester) async {
          await open(
            tester,
            size: Size(width, height),
            top: top,
            keyboard: keyboard,
            entries: entries,
          );
          expectUsable(tester, keyboard, minimum);
          // Tidak mengecil lebih dari yang perlu: tingkat di atasnya tak muat.
          final room =
              typingArea(tester) +
              previewHeight(tester) -
              CaptureEditor.comfortableHeight;
          expect(
            CapturePreviewPanel.levelFor(
              tester.element(find.byType(CapturePreviewPanel)),
              rows: entries,
              maxWidth: width,
              maxHeight: room,
            ),
            level(tester),
          );
          if (level(tester) > CapturePreviewPanel.titleOnly && entries > 0) {
            expect(
              find.descendant(
                of: find.byType(CapturePreviewPanel),
                matching: find.textContaining('Kopi$entries'),
              ),
              findsOneWidget,
            );
          }

          tester.view.viewInsets = FakeViewPadding.zero;
          await settle(tester);
          expect(tester.takeException(), isNull);
          if (height >= 667) {
            expect(level(tester), CapturePreviewPanel.visibleRows);
          }
        },
      );
    }
  }

  testWidgets('tingkat mengecil berurutan dan strip mengikuti yang tersembunyi', (
    tester,
  ) async {
    await open(
      tester,
      size: const Size(390, 844),
      top: 47,
      keyboard: 0,
      entries: 7,
    );
    final seen = <int, double>{};
    for (var keyboard = 0.0; keyboard <= 430; keyboard += 2) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final now = level(tester);
      if (seen.isNotEmpty) expect(now, lessThanOrEqualTo(seen.keys.last));
      if (now >= 0 || typingArea(tester) >= 72) {
        expect(typingArea(tester), greaterThanOrEqualTo(72));
      }
      if (seen.containsKey(now)) continue;
      seen[now] = previewHeight(tester);
      final strip = find.textContaining('earlier entries');
      if (now > 0) {
        expect(
          find.text('↑ ${7 - now} earlier entries · scroll to view'),
          findsOneWidget,
        );
      } else {
        expect(strip, findsNothing);
      }
      expect(
        find.byKey(const ValueKey('capture-net')),
        now == CapturePreviewPanel.gone ? findsNothing : findsOneWidget,
      );
    }
    expect(seen.keys, [3, 2, 1, 0, -1]);
    expect(seen[3]! - seen[2]!, 46);
    expect(seen[2]! - seen[1]!, 46);
  });

  testWidgets('daftar yang mengecil tetap dapat digulir', (tester) async {
    await open(
      tester,
      size: const Size(411, 914),
      top: 52,
      keyboard: 340,
      entries: 7,
    );
    expect(level(tester), inInclusiveRange(1, 2));
    final list = find.descendant(
      of: find.byType(CapturePreviewPanel),
      matching: find.byType(ListView),
    );
    await tester.drag(list, const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: list, matching: find.textContaining('Kopi1')),
      findsOneWidget,
    );
  });

  testWidgets('mengetik saat preview mengecil: fokus dan teks tetap', (
    tester,
  ) async {
    await open(
      tester,
      size: const Size(390, 844),
      top: 47,
      keyboard: 336,
      entries: 0,
    );
    for (var i = 1; i <= 5; i++) {
      final id = container.read(captureControllerProvider(start)).focusedLineId;
      final field = find.byKey(ValueKey('field-$id'));
      await tester.enterText(field, ' teh $i${'0' * 3} bca');
      await settle(tester);
      expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
      expectUsable(tester, 336, 72);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await settle(tester);
      expectUsable(tester, 336, 72);
    }
  });

  testWidgets('banner simpan sebagian ikut dihitung', (tester) async {
    await open(
      tester,
      size: const Size(390, 844),
      top: 47,
      keyboard: 336,
      entries: 0,
    );
    ctl().paste(
      1,
      '',
      ['kopi 18k bca coffee', for (var i = 1; i <= 4; i++) 'teh$i ${i}k'].join(
        '\n',
      ),
      '',
    );
    await settle(tester);
    final before = level(tester);
    await tester.runAsync(ctl().save);
    await settle(tester);
    expect(find.byType(CaptureBanner), findsOneWidget);
    expect(level(tester), lessThan(before));
    expectUsable(tester, 336, 72);
  });

  testWidgets('layar terkecil dengan banner: sempit tetapi tidak overflow', (
    tester,
  ) async {
    await open(
      tester,
      size: const Size(320, 568),
      top: 20,
      keyboard: 253,
      entries: 0,
    );
    ctl().paste(1, '', 'kopi 18k bca coffee\nteh 5k', '');
    await settle(tester);
    await tester.runAsync(ctl().save);
    await settle(tester);
    expect(find.byType(CaptureBanner), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(level(tester), CapturePreviewPanel.gone);
    expect(
      tester.getRect(find.byKey(const ValueKey('scan-receipt'))).bottom,
      lessThan(568 - 253),
    );
  });

  testWidgets('tombol bawah di atas bar navigasi sistem', (tester) async {
    await open(
      tester,
      size: const Size(411, 914),
      top: 52,
      keyboard: 0,
      entries: 1,
    );
    final keys = find.byKey(const ValueKey('key-backspace'));
    final bar = find.byType(CaptureExtraKeys);

    // Keyboard tertutup, navigasi tiga tombol.
    tester.view.viewPadding = const FakeViewPadding(top: 52, bottom: 48);
    tester.view.padding = const FakeViewPadding(top: 52, bottom: 48);
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(tester.getRect(keys).bottom, 914 - 48 - 8);
    expect(tester.getRect(bar).bottom, 914);

    // Pilihan tetap menempel di atas bar.
    await tester.tap(find.byKey(const ValueKey('pick-arrow-account')));
    await settle(tester);
    final list = tester.getRect(find.byType(CapturePickerList));
    expect(list.bottom, lessThanOrEqualTo(tester.getRect(bar).top));
    expect(list.bottom, greaterThan(tester.getRect(bar).top - 12));
    await tester.tapAt(const Offset(200, 80));
    await settle(tester);

    // Keyboard terbuka: sistem melaporkan padding bawah 0.
    tester.view.padding = const FakeViewPadding(top: 52);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await settle(tester);
    expect(tester.getRect(keys).bottom, 914 - 300 - 8);
    expect(tester.getRect(bar).bottom, 914 - 300);
  });
}
