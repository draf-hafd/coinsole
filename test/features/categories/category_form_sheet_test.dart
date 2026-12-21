import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/core/widgets/app_color_picker.dart';
import 'package:coinsole/features/categories/application/services/category_service.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/presentation/controllers/category_controller.dart';
import 'package:coinsole/features/categories/presentation/screens/widgets/category_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingCategoryController implements CategoryController {
  ({int id, String name, String color, String type})? lastUpdate;
  ({String name, String color, String type})? lastCreate;

  @override
  Future<void> create({
    required String name,
    required String color,
    required String type,
  }) async {
    lastCreate = (name: name, color: color, type: type);
  }

  @override
  Future<void> update({
    required int id,
    required String name,
    required String color,
    required String type,
  }) async {
    lastUpdate = (id: id, name: name, color: color, type: type);
  }

  @override
  Future<bool> isUsed(int id) async => false;

  @override
  Future<CategoryRemoval> remove(int id) async => CategoryRemoval.deleted;

  @override
  Future<void> restore(int id) async {}
}

Future<_RecordingCategoryController> _pumpSheet(
  WidgetTester tester,
  CategoryModel existing,
) async {
  final recorder = _RecordingCategoryController();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        categoryControllerProvider.overrideWithValue(recorder),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: CategoryFormSheet(existing: existing),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return recorder;
}

void main() {
  testWidgets(
      'kategori sistem: nama terkunci, tombol jenis tidak bereaksi, warna tetap bisa diubah dan disimpan',
      (tester) async {
    final recorder = await _pumpSheet(
      tester,
      const CategoryModel(
        id: 12,
        name: 'Admin Fee',
        color: '#8C6B6B',
        type: 'expense',
      ),
    );

    final field = tester.widget<TextFormField>(find.byType(TextFormField));
    expect(field.enabled, isFalse);

    await tester.enterText(find.byType(TextFormField), 'Custom Fee');
    await tester.pump();
    expect(find.text('Admin Fee'), findsOneWidget);
    expect(find.text('Custom Fee'), findsNothing);

    await tester.tap(find.text('Income'));
    await tester.pump();

    final newColor = appColorPalette.first;
    await tester.tap(find.byKey(ValueKey(newColor)));
    await tester.pump();

    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(
      recorder.lastUpdate,
      (id: 12, name: 'Admin Fee', color: newColor, type: 'expense'),
    );
  });

  testWidgets('kategori biasa tetap bisa diubah nama, jenis, dan warna penuh',
      (tester) async {
    final recorder = await _pumpSheet(
      tester,
      const CategoryModel(
        id: 5,
        name: 'Coffee',
        color: '#CC7358',
        type: 'expense',
      ),
    );

    final field = tester.widget<TextFormField>(find.byType(TextFormField));
    expect(field.enabled, isTrue);

    await tester.enterText(find.byType(TextFormField), 'Side Gig');
    await tester.pump();

    await tester.tap(find.text('Income'));
    await tester.pump();

    final newColor = appColorPalette[1];
    await tester.tap(find.byKey(ValueKey(newColor)));
    await tester.pump();

    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(
      recorder.lastUpdate,
      (id: 5, name: 'Side Gig', color: newColor, type: 'income'),
    );
  });

  testWidgets('kategori baru: isi sheet, simpan sebagai income', (tester) async {
    final recorder = _RecordingCategoryController();
    CategoryFormResult? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [categoryControllerProvider.overrideWithValue(recorder)],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async =>
                    result = await CategoryFormSheet.show(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('New category'), findsOneWidget);
    expect(find.text('NAME'), findsOneWidget);
    expect(find.text('TYPE'), findsOneWidget);
    expect(find.text('COLOR'), findsOneWidget);
    expect(find.text('Expense'), findsOneWidget);
    expect(find.text('Both'), findsOneWidget);
    expect(find.byType(AppSheetDeleteAction), findsNothing);
    expect(find.text('Save category'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Bonus');
    await tester.tap(find.text('Income'));
    await tester.pump();
    await tester.tap(find.text('Save category'));
    await tester.pumpAndSettle();

    expect(recorder.lastCreate?.name, 'Bonus');
    expect(recorder.lastCreate?.type, 'income');
    expect(result, CategoryFormResult.saved);
  });

  testWidgets('mode ubah: hapus di header mengembalikan deleted', (
    tester,
  ) async {
    CategoryFormResult? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoryControllerProvider.overrideWithValue(
            _RecordingCategoryController(),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => result = await CategoryFormSheet.show(
                  context,
                  existing: const CategoryModel(
                    id: 5,
                    name: 'Coffee',
                    color: '#CC7358',
                    type: 'expense',
                  ),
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
    expect(find.text('Edit category'), findsOneWidget);
    await tester.tap(find.byType(AppSheetDeleteAction));
    await tester.pumpAndSettle();
    expect(result, CategoryFormResult.deleted);
  });

  testWidgets('kategori sistem tidak punya tombol hapus', (tester) async {
    await _pumpSheet(
      tester,
      const CategoryModel(
        id: 12,
        name: 'Admin Fee',
        color: '#8C6B6B',
        type: 'expense',
      ),
    );
    expect(find.byType(AppSheetDeleteAction), findsNothing);
  });
}
