import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';

/// Teks bantuan kecil (10px `textMuted`) di atas daftar sub-view Settings.
class AppHelperText extends StatelessWidget {
  const AppHelperText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.meta.copyWith(color: AppColors.textMuted),
    );
  }
}
