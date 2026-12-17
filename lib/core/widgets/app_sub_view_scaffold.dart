import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:pixelarticons/pixel.dart';

/// Kerangka sub-view: top bar 50px (tombol kembali + judul + slot aksi kanan
/// opsional) di atas [body]. Tombol kembali memanggil [onBack], default
/// `context.pop()`.
class AppSubViewScaffold extends StatelessWidget {
  const AppSubViewScaffold({
    super.key,
    required this.title,
    required this.body,
    this.action,
    this.onBack,
  });

  final String title;
  final Widget body;
  final Widget? action;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 50,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              child: Row(
                children: [
                  InkWell(
                    onTap: onBack ?? () => context.pop(),
                    child: const SizedBox(
                      width: 32,
                      height: 32,
                      child: Icon(
                        Pixel.arrowleft,
                        size: AppSizing.iconMd,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.screenTitle,
                    ),
                  ),
                  ?action,
                ],
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
