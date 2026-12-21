
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_brand_mark.dart';

void main() {
  final rects = brandMarkRects();
  final tilde = rects.where((r) => r.color == AppColors.textPrimary).toList();
  final dollar = rects.where((r) => r.color == AppColors.primary).toList();

  test('square counts match the handoff SVG (5 for ~, 14 for \$_)', () {
    expect(tilde, hasLength(5));
    expect(dollar, hasLength(14));
    expect(rects, hasLength(19));
  });

  test('every square sits inside the 63x33 space', () {
    const bounds = Rect.fromLTWH(0, 0, 63, 33);
    for (final r in rects) {
      expect(bounds.expandToInclude(r.rect), bounds, reason: '${r.rect}');
    }
  });

  test('the union of squares spans the whole 63x33 space', () {
    final union = rects.map((r) => r.rect).reduce((a, b) => a.expandToInclude(b));
    expect(union, const Rect.fromLTWH(0, 0, 63, 33));
  });

  test('~ stays left of x=27 and \$_ starts at x=27', () {
    for (final r in tilde) {
      expect(r.rect.right, lessThanOrEqualTo(27));
    }
    for (final r in dollar) {
      expect(r.rect.left, greaterThanOrEqualTo(27));
    }
  });

  test('~ sits at y 12..21 and \$_ spans y 0..33', () {
    expect(tilde.map((r) => r.rect.top).reduce((a, b) => a < b ? a : b), 12);
    expect(tilde.map((r) => r.rect.bottom).reduce((a, b) => a > b ? a : b), 21);
    expect(dollar.map((r) => r.rect.top).reduce((a, b) => a < b ? a : b), 0);
    expect(dollar.map((r) => r.rect.bottom).reduce((a, b) => a > b ? a : b), 33);
  });

  testWidgets('renders at 63x33', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: AppBrandMark()),
      ),
    );
    expect(tester.getSize(find.byType(AppBrandMark)), const Size(63, 33));
  });
}
