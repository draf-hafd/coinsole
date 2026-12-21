import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';

/// Ukuran mark `~$_` dalam piksel logis (ruang gambar SVG handoff).
const Size kBrandMarkSize = Size(63, 33);

/// Satu persegi mark: [rect] dalam ruang 63x33 dan [color] token-nya.
class BrandMarkRect {
  const BrandMarkRect(this.rect, this.color);

  final Rect rect;
  final Color color;
}

// Disalin dari docs/design-handoff/assets/brand_pixel_mark.svg: (x, y, w, h).
// Grup `~` berwarna textPrimary, offset y=12.
const List<(double, double, double, double)> _tilde = [
  (3, 12, 6, 3),
  (0, 15, 3, 3),
  (9, 15, 3, 3),
  (18, 15, 3, 3),
  (12, 18, 6, 3),
];

// Grup `$_` berwarna primary, offset x=27.
const List<(double, double, double, double)> _dollarUnderscore = [
  (36, 0, 3, 3),
  (30, 3, 15, 3),
  (27, 6, 3, 3),
  (45, 6, 3, 3),
  (27, 9, 3, 3),
  (27, 12, 3, 3),
  (30, 15, 15, 3),
  (45, 18, 3, 3),
  (45, 21, 3, 3),
  (27, 24, 3, 3),
  (45, 24, 3, 3),
  (30, 27, 15, 3),
  (51, 27, 12, 3),
  (36, 30, 3, 3),
];

/// Geometri murni mark `~$_`: persegi dalam ruang [kBrandMarkSize].
List<BrandMarkRect> brandMarkRects() => [
  for (final r in _tilde)
    BrandMarkRect(Rect.fromLTWH(r.$1, r.$2, r.$3, r.$4), AppColors.textPrimary),
  for (final r in _dollarUnderscore)
    BrandMarkRect(Rect.fromLTWH(r.$1, r.$2, r.$3, r.$4), AppColors.primary),
];

/// Mark pixel `~$_`, digambar dari [brandMarkRects] dan diskalakan ke [width].
class AppBrandMark extends StatelessWidget {
  const AppBrandMark({super.key, this.width = 63});

  final double width;

  @override
  Widget build(BuildContext context) {
    final scale = width / kBrandMarkSize.width;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: kBrandMarkSize.height * scale,
        child: CustomPaint(painter: const _BrandMarkPainter()),
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / kBrandMarkSize.width;
    final paint = Paint()..isAntiAlias = false;
    for (final r in brandMarkRects()) {
      paint.color = r.color;
      canvas.drawRect(
        Rect.fromLTWH(
          r.rect.left * scale,
          r.rect.top * scale,
          r.rect.width * scale,
          r.rect.height * scale,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BrandMarkPainter old) => false;
}
