import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';

/// Jenis sel pada bar dither.
enum DitherCellKind {
  /// Blok padat dari tepi kiri.
  solid,

  /// Titik transisi berwarna isi dengan opasitas menurun.
  transition,

  /// Titik jalur (warna `AppColors.dotTrack`).
  track,
}

class DitherCell {
  const DitherCell(this.rect, this.kind, [this.opacity = 1]);

  final Rect rect;
  final DitherCellKind kind;
  final double opacity;

  @override
  bool operator ==(Object other) =>
      other is DitherCell &&
      other.rect == rect &&
      other.kind == kind &&
      other.opacity == opacity;

  @override
  int get hashCode => Object.hash(rect, kind, opacity);

  @override
  String toString() => 'DitherCell($rect, ${kind.name}, $opacity)';
}

/// Tinggi bar dither dalam piksel logis.
const double kDitherBarHeight = 8;

const double _dot = 2;
const List<double> _rows = [0, 3, 6];

// Kolom transisi: offset dari lebar blok padat, lalu opasitas per baris
// (y = 0, 3, 6); null berarti titik jalur.
const List<(double, List<double?>)> _transition = [
  (2, [0.95, 0.95, 0.95]),
  (6, [0.72, null, 0.72]),
  (10, [null, 0.72, 0.45]),
  (14, [0.45, null, null]),
  (18, [null, 0.24, null]),
];

/// Lebar blok padat: [fraction] x [width] dibulatkan ke kelipatan 4 terdekat,
/// dijepit ke `[0, width]`.
double ditherSolidWidth(double width, double fraction) {
  if (width <= 0 || fraction.isNaN) return 0;
  final px = fraction.clamp(0.0, 1.0) * width;
  return math.min((px / 4).round() * 4.0, width);
}

/// Geometri murni bar dither: blok padat, jeda 2px, transisi lima kolom, lalu
/// jalur titik tiap 4px. Semua sel dipotong agar tidak melewati [width].
List<DitherCell> ditherCells(double width, double fraction) {
  final cells = <DitherCell>[];
  if (width <= 0) return cells;

  void add(double x, double y, double w, DitherCellKind kind, [double o = 1]) {
    if (x >= width) return;
    cells.add(
      DitherCell(Rect.fromLTWH(x, y, math.min(w, width - x), w), kind, o),
    );
  }

  final solid = ditherSolidWidth(width, fraction);
  if (solid > 0) {
    cells.add(
      DitherCell(
        Rect.fromLTWH(0, 0, solid, kDitherBarHeight),
        DitherCellKind.solid,
      ),
    );
  }

  for (final (offset, opacities) in _transition) {
    for (var i = 0; i < _rows.length; i++) {
      final o = opacities[i];
      add(
        solid + offset,
        _rows[i],
        _dot,
        o == null ? DitherCellKind.track : DitherCellKind.transition,
        o ?? 1,
      );
    }
  }

  for (var x = solid + 22; x < width; x += 4) {
    for (final y in _rows) {
      add(x, y, _dot, DitherCellKind.track);
    }
  }
  return cells;
}

/// Bar progres dither Bayer: tinggi 8, dibangun dari [ditherCells].
class AppDitherBar extends StatelessWidget {
  const AppDitherBar({
    super.key,
    required this.fraction,
    this.color = AppColors.primary,
  });

  /// Proporsi terisi, 0..1.
  final double fraction;

  /// Warna blok padat dan titik transisi.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: kDitherBarHeight,
      width: double.infinity,
      child: CustomPaint(
        painter: _DitherPainter(fraction: fraction, color: color),
      ),
    );
  }
}

class _DitherPainter extends CustomPainter {
  const _DitherPainter({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    for (final cell in ditherCells(size.width, fraction)) {
      paint.color = switch (cell.kind) {
        DitherCellKind.solid => color,
        DitherCellKind.transition => color.withValues(alpha: cell.opacity),
        DitherCellKind.track => AppColors.dotTrack,
      };
      canvas.drawRect(cell.rect, paint);
    }
  }

  @override
  bool shouldRepaint(_DitherPainter old) =>
      old.fraction != fraction || old.color != color;
}
