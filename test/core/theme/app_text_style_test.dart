import 'dart:ui';

import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const tabular = FontFeature.tabularFigures();

  final styles = {
    'hero': AppTextStyles.hero,
    'net': AppTextStyles.net,
    'brand': AppTextStyles.brand,
    'screenTitle': AppTextStyles.screenTitle,
    'dialogTitle': AppTextStyles.dialogTitle,
    'bodyPrimary': AppTextStyles.bodyPrimary,
    'bodyStrong': AppTextStyles.bodyStrong,
    'bodySecondary': AppTextStyles.bodySecondary,
    'meta': AppTextStyles.meta,
    'micro': AppTextStyles.micro,
    'numericXl': AppTextStyles.numericXl,
    'numericLg': AppTextStyles.numericLg,
    'numericMd': AppTextStyles.numericMd,
  };

  for (final e in styles.entries) {
    test('${e.key} memakai angka tabular', () {
      expect(e.value.fontFeatures, contains(tabular));
    });
  }

  test('ukuran gaya baru sesuai skala handoff', () {
    expect(AppTextStyles.hero.fontSize, 24);
    expect(AppTextStyles.net.fontSize, 23);
    expect(AppTextStyles.brand.fontSize, 18);
    expect(AppTextStyles.screenTitle.fontSize, 16);
    expect(AppTextStyles.dialogTitle.fontSize, 14);
    expect(AppTextStyles.bodyPrimary.fontSize, 12);
    expect(AppTextStyles.bodySecondary.fontSize, 11);
    expect(AppTextStyles.meta.fontSize, 10);
    expect(AppTextStyles.micro.fontSize, 9);
  });
}
