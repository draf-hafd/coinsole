import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_helper_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('menampilkan teks bantuan 10px textMuted', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppHelperText('Tap to edit · swipe left to delete'),
        ),
      ),
    );

    final text = tester.widget<Text>(
      find.text('Tap to edit · swipe left to delete'),
    );
    expect(text.style?.fontSize, 10);
    expect(text.style?.color, AppColors.textMuted);
  });
}
