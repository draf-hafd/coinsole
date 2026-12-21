import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/database/default_categories.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/utils/readable_on.dart';
import 'package:coinsole/core/widgets/app_color_picker.dart';

void main() {
  final colors = <String>{
    for (final c in defaultCategories) c.color,
    ...appColorPalette,
  };

  test('every default color is readable on its tinted chip background', () {
    for (final hex in colors) {
      final base = AppColors.fromHex(hex);
      for (final surface in [AppColors.background, AppColors.surface]) {
        final bg = Color.alphaBlend(base.withValues(alpha: 0.18), surface);
        final fg = readableOn(base, bg);
        expect(
          contrastRatio(fg, bg),
          greaterThanOrEqualTo(4.5),
          reason: '$hex on $surface',
        );
      }
    }
  });

  test('already readable color is returned unchanged', () {
    const c = Color(0xFFF0ECE4);
    expect(readableOn(c, AppColors.background), c);
  });

  test('dark color is lightened', () {
    const c = Color(0xFF222244);
    final fg = readableOn(c, AppColors.background);
    expect(fg, isNot(c));
    expect(contrastRatio(fg, AppColors.background), greaterThanOrEqualTo(4.5));
  });

  test('fallback gray token is readable', () {
    final bg = Color.alphaBlend(
      AppColors.other.withValues(alpha: 0.18),
      AppColors.background,
    );
    expect(
      contrastRatio(readableOn(AppColors.other, bg), bg),
      greaterThan(4.5),
    );
  });
}
