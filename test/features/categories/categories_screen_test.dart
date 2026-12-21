import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/widgets/app_fab.dart';
import 'package:coinsole/core/widgets/app_command_bar.dart';
import 'package:coinsole/features/categories/application/services/category_service.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/presentation/controllers/category_controller.dart';
import 'package:coinsole/features/categories/presentation/screens/categories_screen.dart';
import 'package:coinsole/features/categories/presentation/screens/widgets/category_row.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelarticons/pixel.dart';

class _FakeCategoryController implements CategoryController {
  _FakeCategoryController(this.items);

  Ref? _ref;
  final List<CategoryModel> items;
  final List<int> deletedIds = [];
  final Set<int> usedIds = {};
  final List<int> restoredIds = [];
  bool failDelete = false;

  void attach(Ref ref) => _ref = ref;

  @override
  Future<void> create({
    required String name,
    required String color,
    required String type,
  }) async {
    items.add(
      CategoryModel(
        id: items.length + 100,
        name: name,
        color: color,
        type: type,
      ),
    );
    _ref?.invalidate(categoriesProvider);
  }

  @override
  Future<void> update({
    required int id,
    required String name,
    required String color,
    required String type,
  }) async {
    final idx = items.indexWhere((c) => c.id == id);
    if (idx >= 0) {
      items[idx] = CategoryModel(id: id, name: name, color: color, type: type);
    }
    _ref?.invalidate(categoriesProvider);
  }

  @override
  Future<bool> isUsed(int id) async => usedIds.contains(id);

  @override
  Future<CategoryRemoval> remove(int id) async {
    if (failDelete) throw const Failure(message: 'db error');
    if (usedIds.contains(id)) {
      _setArchived(id, true);
      return CategoryRemoval.archived;
    }
    deletedIds.add(id);
    items.removeWhere((c) => c.id == id);
    _ref?.invalidate(categoriesProvider);
    return CategoryRemoval.deleted;
  }

  @override
  Future<void> restore(int id) async {
    restoredIds.add(id);
    _setArchived(id, false);
  }

  void _setArchived(int id, bool archived) {
    final i = items.indexWhere((c) => c.id == id);
    final c = items[i];
    items[i] = CategoryModel(
      id: c.id,
      name: c.name,
      color: c.color,
      type: c.type,
      isArchived: archived,
    );
    _ref?.invalidate(categoriesProvider);
  }
}

List<CategoryModel> _defaultSample() => [
      const CategoryModel(id: 1, name: 'Housing', color: '#B5847A', type: 'expense'),
      const CategoryModel(id: 2, name: 'Coffee', color: '#CC7358', type: 'expense'),
      const CategoryModel(id: 3, name: 'Admin Fee', color: '#8C6B6B', type: 'expense'),
      const CategoryModel(id: 4, name: 'Salary', color: '#6B8C5F', type: 'income'),
      const CategoryModel(id: 5, name: 'Freelance', color: '#5B7A8C', type: 'income'),
    ];

Future<_FakeCategoryController> _pumpScreen(
  WidgetTester tester, {
  List<CategoryModel>? categories,
}) async {
  final store = List<CategoryModel>.of(categories ?? _defaultSample());
  final fake = _FakeCategoryController(store);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        categoriesProvider.overrideWith((ref) async => List.of(store)),
        categoryControllerProvider.overrideWith((ref) => fake..attach(ref)),
      ],
      child: const MaterialApp(home: CategoriesScreen()),
    ),
  );
  await tester.pumpAndSettle();
  return fake;
}

void main() {
  testWidgets(
      'label EXPENSE · n / INCOME · n, hitungan filter, tanpa kartu BOTH bila kosong',
      (tester) async {
    await _pumpScreen(tester);

    expect(
      find.text('Tap to edit · swipe left to archive or delete'),
      findsOneWidget,
    );
    expect(find.text('All (5)'), findsOneWidget);
    expect(find.text('Expense (3)'), findsOneWidget);
    expect(find.text('Income (2)'), findsOneWidget);
    expect(find.text('EXPENSE · 3'), findsOneWidget);
    expect(find.text('INCOME · 2'), findsOneWidget);
    expect(find.textContaining('BOTH ·'), findsNothing);
  });

  testWidgets('filter Expense menyembunyikan kartu INCOME', (tester) async {
    await _pumpScreen(tester);

    await tester.tap(find.text('Expense (3)'));
    await tester.pumpAndSettle();

    expect(find.text('EXPENSE · 3'), findsOneWidget);
    expect(find.text('INCOME · 2'), findsNothing);
    expect(find.text('Salary'), findsNothing);
  });

  testWidgets('kartu BOTH hanya muncul bila ada isinya dan hanya di tab All',
      (tester) async {
    final items = [
      ..._defaultSample(),
      const CategoryModel(id: 6, name: 'Gift', color: '#FFD65A', type: 'both'),
    ];
    await _pumpScreen(tester, categories: items);

    expect(find.text('All (6)'), findsOneWidget);
    expect(find.text('BOTH · 1'), findsOneWidget);
    expect(find.text('Gift'), findsOneWidget);

    await tester.tap(find.text('Income (2)'));
    await tester.pumpAndSettle();
    expect(find.text('BOTH · 1'), findsNothing);
  });

  testWidgets('tag system hanya tampil pada baris Admin Fee (expense)',
      (tester) async {
    await _pumpScreen(tester);

    expect(find.text('system'), findsOneWidget);
    final adminRow = find.ancestor(
      of: find.text('Admin Fee'),
      matching: find.byType(CategoryRow),
    );
    expect(
      find.descendant(of: adminRow, matching: find.text('system')),
      findsOneWidget,
    );
  });

  testWidgets('geser + konfirmasi memanggil hapus dan menampilkan Category deleted',
      (tester) async {
    final fake = await _pumpScreen(tester);

    await tester.drag(find.text('Coffee'), const Offset(-400, 0));
    await tester.pumpAndSettle();

    expect(find.text('Delete category?'), findsOneWidget);
    await tester.tap(find.text('DELETE'));
    await tester.pumpAndSettle();

    expect(fake.deletedIds, [2]);
    expect(find.text('Coffee'), findsNothing);
    expect(find.text('Category deleted'), findsOneWidget);
    expect(find.text('All (4)'), findsOneWidget);
    expect(find.text('EXPENSE · 2'), findsOneWidget);
  });

  testWidgets('geser + batal tidak menghapus kategori', (tester) async {
    final fake = await _pumpScreen(tester);

    await tester.drag(find.text('Coffee'), const Offset(-400, 0));
    await tester.pumpAndSettle();

    expect(find.text('Delete category?'), findsOneWidget);
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();

    expect(fake.deletedIds, isEmpty);
    expect(find.text('Coffee'), findsOneWidget);
  });

  testWidgets('geser Admin Fee tidak memunculkan dialog dan tidak menghapus',
      (tester) async {
    final fake = await _pumpScreen(tester);

    await tester.drag(find.text('Admin Fee'), const Offset(-400, 0));
    await tester.pumpAndSettle();

    expect(find.text('Delete category?'), findsNothing);
    expect(fake.deletedIds, isEmpty);
    expect(find.text('Admin Fee'), findsOneWidget);
  });

  testWidgets('error menampilkan tombol coba lagi dan FAB tetap tersedia',
      (tester) async {
    var fail = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoriesProvider.overrideWith((ref) async {
            if (fail) throw const Failure(message: 'Load failed');
            return _defaultSample();
          }),
        ],
        child: const MaterialApp(home: CategoriesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppFab), findsOneWidget);
    expect(find.text('Load failed'), findsOneWidget);
    final retryBtn = find.text('TRY AGAIN');
    expect(retryBtn, findsOneWidget);

    fail = false;
    await tester.tap(retryBtn);
    await tester.pumpAndSettle();

    expect(find.text('Housing'), findsOneWidget);
  });

  testWidgets('FAB membuka sheet New category; tanpa bar perintah', (
    tester,
  ) async {
    await _pumpScreen(tester);
    expect(find.byType(AppCommandBar), findsNothing);
    await tester.tap(find.byType(AppFab));
    await tester.pumpAndSettle();
    expect(find.text('New category'), findsOneWidget);
  });

  testWidgets('hapus dari sheet Edit: konfirmasi, hapus, Category deleted', (
    tester,
  ) async {
    final fake = await _pumpScreen(tester);
    await tester.tap(find.text('Coffee'));
    await tester.pumpAndSettle();
    expect(find.text('Edit category'), findsOneWidget);
    await tester.tap(find.byIcon(Pixel.trash));
    await tester.pumpAndSettle();
    expect(find.text('Edit category'), findsNothing);
    expect(find.text('Delete category?'), findsOneWidget);
    await tester.tap(find.text('DELETE'));
    await tester.pumpAndSettle();

    expect(fake.deletedIds, [2]);
    expect(find.text('Category deleted'), findsOneWidget);
  });

  testWidgets('sheet Edit kategori sistem tanpa tombol hapus', (tester) async {
    await _pumpScreen(tester);
    await tester.tap(find.text('Admin Fee'));
    await tester.pumpAndSettle();
    expect(find.text('Edit category'), findsOneWidget);
    expect(find.byIcon(Pixel.trash), findsNothing);
  });

  group('arsip', () {
    List<CategoryModel> withArchived() => [
      ..._defaultSample(),
      const CategoryModel(
        id: 9,
        name: 'Old Gym',
        color: '#5B7A8C',
        type: 'expense',
        isArchived: true,
      ),
    ];

    testWidgets('tanpa kategori arsip tidak ada bagian ARCHIVED', (
      tester,
    ) async {
      await _pumpScreen(tester);
      expect(find.textContaining('ARCHIVED'), findsNothing);
    });

    testWidgets('angka filter hanya aktif; arsip mengikuti filter', (
      tester,
    ) async {
      await _pumpScreen(tester, categories: withArchived());

      expect(find.text('All (5)'), findsOneWidget);
      expect(find.text('Expense (3)'), findsOneWidget);
      expect(find.text('EXPENSE · 3'), findsOneWidget);
      expect(find.text('ARCHIVED · 1'), findsOneWidget);
      expect(find.text('Old Gym'), findsOneWidget);

      await tester.tap(find.text('Income (2)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('ARCHIVED'), findsNothing);
      expect(find.text('Old Gym'), findsNothing);
    });

    testWidgets('geser kategori terpakai mengarsipkan', (tester) async {
      final fake = await _pumpScreen(tester);
      fake.usedIds.add(2);

      await tester.drag(find.text('Coffee'), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Archive category?'), findsOneWidget);
      await tester.tap(find.text('ARCHIVE'));
      await tester.pumpAndSettle();

      expect(fake.deletedIds, isEmpty);
      expect(find.text('Category archived'), findsOneWidget);
      expect(find.text('ARCHIVED · 1'), findsOneWidget);
      expect(find.text('Coffee'), findsOneWidget);
      expect(find.text('All (4)'), findsOneWidget);
      expect(find.text('EXPENSE · 2'), findsOneWidget);
    });

    testWidgets('batal mengarsipkan membiarkan kategori aktif', (tester) async {
      final fake = await _pumpScreen(tester);
      fake.usedIds.add(2);

      await tester.drag(find.text('Coffee'), const Offset(-400, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CANCEL'));
      await tester.pumpAndSettle();

      expect(find.textContaining('ARCHIVED'), findsNothing);
      expect(find.text('EXPENSE · 3'), findsOneWidget);
    });

    testWidgets('tombol hapus di sheet ubah juga mengarsipkan', (tester) async {
      final fake = await _pumpScreen(tester);
      fake.usedIds.add(2);

      await tester.tap(find.text('Coffee'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Pixel.trash));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ARCHIVE'));
      await tester.pumpAndSettle();

      expect(find.text('Category archived'), findsOneWidget);
      expect(find.text('ARCHIVED · 1'), findsOneWidget);
    });

    testWidgets('Restore mengaktifkan kembali setelah dikonfirmasi', (
      tester,
    ) async {
      final fake = await _pumpScreen(tester, categories: withArchived());

      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      expect(find.text('Restore category?'), findsOneWidget);
      expect(fake.restoredIds, isEmpty);
      await tester.tap(find.text('RESTORE'));
      await tester.pumpAndSettle();

      expect(fake.restoredIds, [9]);
      expect(find.text('Category restored'), findsOneWidget);
      expect(find.textContaining('ARCHIVED'), findsNothing);
      expect(find.text('EXPENSE · 4'), findsOneWidget);
    });
  });
}
