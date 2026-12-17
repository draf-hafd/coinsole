import 'dart:math' as math;

import 'package:coinsole/core/theme/app_color.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('kontras teks (WCAG AA 4,5:1)', () {
    final texts = {
      'textPrimary': AppColors.textPrimary,
      'textSecondary': AppColors.textSecondary,
      'textMuted': AppColors.textMuted,
    };
    final grounds = {
      'background': AppColors.background,
      'surface': AppColors.surface,
    };

    for (final t in texts.entries) {
      for (final g in grounds.entries) {
        test('${t.key} di atas ${g.key}', () {
          expect(_contrast(t.value, g.value), greaterThanOrEqualTo(4.5));
        });
      }
    }
  });

  test('textDark terbaca di atas emas', () {
    expect(
      _contrast(AppColors.textDark, AppColors.primary),
      greaterThanOrEqualTo(4.5),
    );
  });
}
