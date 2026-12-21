import 'package:coinsole/core/widgets/app_dither_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

DitherCell? at(List<DitherCell> cells, double x, double y) {
  for (final c in cells) {
    if (c.kind != DitherCellKind.solid && c.rect.left == x && c.rect.top == y) {
      return c;
    }
  }
  return null;
}

void main() {
  const width = 200.0;
  // blok padat 80px
  final cells = ditherCells(width, 0.4);
  const w = 80.0;

  test('blok padat dari tepi kiri setinggi 8', () {
    final solid = cells.where((c) => c.kind == DitherCellKind.solid).single;
    expect(solid.rect, const Rect.fromLTWH(0, 0, w, 8));
  });

  test('lima kolom transisi dengan opasitas sesuai spec', () {
    void expectCell(double dx, double y, DitherCellKind kind, [double o = 1]) {
      final c = at(cells, w + dx, y);
      expect(c, isNotNull, reason: 'x=${w + dx} y=$y');
      expect(c!.kind, kind, reason: 'x=${w + dx} y=$y');
      expect(c.opacity, o, reason: 'x=${w + dx} y=$y');
      expect(c.rect.size, const Size(2, 2));
    }

    const t = DitherCellKind.transition;
    const k = DitherCellKind.track;
    for (final y in [0.0, 3.0, 6.0]) {
      expectCell(2, y, t, 0.95);
    }
    expectCell(6, 0, t, 0.72);
    expectCell(6, 3, k);
    expectCell(6, 6, t, 0.72);
    expectCell(10, 0, k);
    expectCell(10, 3, t, 0.72);
    expectCell(10, 6, t, 0.45);
    expectCell(14, 0, t, 0.45);
    expectCell(14, 3, k);
    expectCell(14, 6, k);
    expectCell(18, 0, k);
    expectCell(18, 3, t, 0.24);
    expectCell(18, 6, k);
  });

  test('tidak ada sel di jeda 2px setelah blok padat', () {
    expect(
      cells.where((c) => c.kind != DitherCellKind.solid && c.rect.left < w + 2),
      isEmpty,
    );
  });

  test('jalur kosong mulai w+22 tiap 4px, tiga baris', () {
    for (var x = w + 22; x < width; x += 4) {
      for (final y in [0.0, 3.0, 6.0]) {
        final c = at(cells, x, y);
        expect(c?.kind, DitherCellKind.track, reason: 'x=$x y=$y');
      }
    }
    // tidak ada sel lain setelah kolom transisi terakhir selain jalur
    expect(
      cells
          .where((c) => c.rect.left >= w + 22)
          .every((c) => c.kind == DitherCellKind.track),
      isTrue,
    );
  });

  test('41 piksel pada lebar 120 dibulatkan menjadi 40', () {
    final c = ditherCells(120, 41 / 120);
    final solid = c.firstWhere((e) => e.kind == DitherCellKind.solid);
    expect(solid.rect.width, 40);
  });

  test('bar kosong: tanpa blok padat, transisi mulai dari kiri', () {
    final c = ditherCells(120, 0);
    expect(c.where((e) => e.kind == DitherCellKind.solid), isEmpty);
    expect(at(c, 2, 0)?.opacity, 0.95);
    expect(c.where((e) => e.rect.left < 2), isEmpty);
    expect(at(c, 22, 0)?.kind, DitherCellKind.track);
  });

  for (final f in [0.9, 0.97, 1.0, 1.5]) {
    test('tidak keluar dari lebar bar (fraction $f)', () {
      for (final bw in [120.0, 122.0, 97.0]) {
        for (final c in ditherCells(bw, f)) {
          expect(c.rect.right, lessThanOrEqualTo(bw));
          expect(c.rect.left, greaterThanOrEqualTo(0));
          expect(c.rect.bottom, lessThanOrEqualTo(8));
        }
      }
    });
  }

  testWidgets('widget bertinggi 8 dan menggambar tanpa error', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(width: 120, child: AppDitherBar(fraction: 0.5)),
        ),
      ),
    );
    expect(tester.getSize(find.byType(AppDitherBar)), const Size(120, 8));
    expect(tester.takeException(), isNull);
  });

  Future<void> pumpMarker(WidgetTester t, double? marker) => t.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 200,
          child: AppDitherBar(fraction: 0.5, marker: marker),
        ),
      ),
    ),
  );

  testWidgets('penanda di tengah: 2x12 di x=99, bar 8 di tengah', (t) async {
    await pumpMarker(t, 0.5);
    expect(t.getSize(find.byType(AppDitherBar)), const Size(200, 12));
    final m = find.byKey(const ValueKey('dither-marker'));
    expect(t.getSize(m), const Size(2, 12));
    expect(t.getTopLeft(m).dx - t.getTopLeft(find.byType(AppDitherBar)).dx, 99);
    final bar = find.descendant(
      of: find.byType(AppDitherBar),
      matching: find.byType(CustomPaint),
    );
    expect(t.getSize(bar.first).height, 8);
    expect(t.getTopLeft(bar.first).dy - t.getTopLeft(m).dy, 2);
  });

  testWidgets('penanda di tepi 0 dan 1 dijepit di dalam lebar', (t) async {
    await pumpMarker(t, 0);
    final m = find.byKey(const ValueKey('dither-marker'));
    expect(t.getTopLeft(m).dx, 0);
    await pumpMarker(t, 1);
    expect(t.getTopRight(m).dx, 200);
  });

  testWidgets('tanpa penanda: tinggi 8 dan tanpa garis', (t) async {
    await pumpMarker(t, null);
    expect(t.getSize(find.byType(AppDitherBar)), const Size(200, 8));
    expect(find.byKey(const ValueKey('dither-marker')), findsNothing);
  });
}
