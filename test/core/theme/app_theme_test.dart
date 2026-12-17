import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final theme = AppTheme.dark;

  test('tema bersifat dark', () {
    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.colorScheme.onPrimary, AppColors.textDark);
  });

  test('fontFamily IBMPlexMono', () {
    expect(theme.textTheme.bodyMedium?.fontFamily, 'IBMPlexMono');
    expect(theme.appBarTheme.titleTextStyle?.fontFamily, 'IBMPlexMono');
  });

  test('kartu berradius 2 dengan garis border', () {
    final shape = theme.cardTheme.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(2));
    expect(shape.side.color, AppColors.border);
    expect(theme.cardTheme.elevation, 0);
  });

  test('divider memakai border dan dialog berradius 8', () {
    expect(theme.dividerTheme.color, AppColors.border);
    final shape = theme.dialogTheme.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(8));
  });
}
