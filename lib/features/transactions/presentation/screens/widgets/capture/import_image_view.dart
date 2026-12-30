import 'dart:io';

import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:pixelarticons/pixel.dart';

/// Gambar kecil di kartu hasil scan; ketuk untuk melihat gambar utuh.
class ImportThumbnail extends StatelessWidget {
  const ImportThumbnail({super.key, required this.path});

  final String path;

  static const _size = Size(AppSizing.touchMd, 56);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'View image',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => ImportImageViewer(path: path),
          ),
        ),
        child: Container(
          width: _size.width,
          height: _size.height,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppSizing.radiusCard),
          ),
          child: Image.file(
            File(path),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            cacheWidth: (_size.width * MediaQuery.devicePixelRatioOf(context))
                .ceil(),
            excludeFromSemantics: true,
            errorBuilder: _placeholder,
          ),
        ),
      ),
    );
  }
}

/// Gambar utuh di layar penuh yang dapat diperbesar dan digeser.
class ImportImageViewer extends StatelessWidget {
  const ImportImageViewer({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                // Struk panjang tampil sangat kecil saat utuh.
                maxScale: 8,
                child: Image.file(
                  File(path),
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                  errorBuilder: _placeholder,
                ),
              ),
            ),
            Positioned(
              top: AppSpacing.s4,
              left: AppSpacing.s10,
              child: Semantics(
                button: true,
                label: 'Close',
                child: GestureDetector(
                  key: const ValueKey('import-viewer-close'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: SizedBox(
                    width: AppSizing.touchMd,
                    height: AppSizing.touchMd,
                    child: Center(
                      child: Container(
                        width: AppSizing.touchSm,
                        height: AppSizing.touchSm,
                        decoration: BoxDecoration(
                          // Terbaca juga di atas screenshot putih.
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(
                            AppSizing.radiusCard,
                          ),
                        ),
                        child: const Icon(
                          Pixel.close,
                          size: AppSizing.iconMd,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _placeholder(BuildContext _, Object _, StackTrace? _) => const Center(
  child: Icon(Pixel.image, size: AppSizing.iconMd, color: AppColors.textMuted),
);
