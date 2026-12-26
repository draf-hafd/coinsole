import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:pixelarticons/pixel.dart';

/// Kerangka sub-view: top bar 50px (tombol kembali berbingkai + judul) di atas
/// [body], dengan slot [fab] opsional di kanan bawah. Tombol kembali memanggil
/// [onBack], default `context.pop()`.
///
/// Isi daftar yang memakai [fab] sebaiknya memberi ruang bawah
/// [AppSubViewScaffold.fabClearance] (ditambah inset aman) agar baris terakhir
/// bisa digulir melewati tombol.
class AppSubViewScaffold extends StatelessWidget {
  const AppSubViewScaffold({
    super.key,
    required this.title,
    required this.body,
    this.fab,
    this.onBack,
  });

  /// Ruang kosong di bawah isi daftar supaya baris terakhir lepas dari FAB.
  static const double fabClearance = 84;

  final String title;
  final Widget body;
  final Widget? fab;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: Stack(
        children: [
          // Sub-view berada di luar shell, jadi inset atas (notch/status bar)
          // ditangani di sini; inset bawah dipakai FAB dan isi daftar.
          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 50,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    child: Row(
                      children: [
                        AppPressable(
                          onTap: onBack ?? () => context.pop(),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(
                                AppSizing.radiusCard,
                              ),
                            ),
                            child: const Icon(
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
                      ],
                    ),
                  ),
                ),
                Expanded(child: body),
              ],
            ),
          ),
          if (fab != null)
            Positioned(right: 20, bottom: 24 + bottomInset, child: fab!),
        ],
      ),
    );
  }
}
