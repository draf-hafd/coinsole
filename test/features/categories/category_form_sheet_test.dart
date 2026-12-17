import 'package:coinsole/core/widgets/app_color_picker.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/presentation/controllers/category_controller.dart';
import 'package:coinsole/features/categories/presentation/screens/widgets/category_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingCategoryController implements CategoryController {
  ({int id, String name, String color, String type})? lastUpdate;

  @override
  Future<void> create({
    required String name,
    required String color,
    required String type,
  }) async {}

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
  Future<void> delete(int id) async {}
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

    await tester.tap(find.text('INCOME'));
    await tester.pump();

    final newColor = appColorPalette.first;
    await tester.tap(find.byKey(ValueKey(newColor)));
    await tester.pump();

    await tester.tap(find.text('SAVE CHANGES'));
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

    await tester.tap(find.text('INCOME'));
    await tester.pump();

    final newColor = appColorPalette[1];
    await tester.tap(find.byKey(ValueKey(newColor)));
    await tester.pump();

    await tester.tap(find.text('SAVE CHANGES'));
    await tester.pumpAndSettle();

    expect(
      recorder.lastUpdate,
      (id: 5, name: 'Side Gig', color: newColor, type: 'income'),
    );
  });
}
