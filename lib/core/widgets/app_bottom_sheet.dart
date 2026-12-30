import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:pixelarticons/pixel.dart';

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool enableDrag = true,
  Color? barrierColor,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    enableDrag: enableDrag,
    backgroundColor: Colors.transparent,
    barrierColor: barrierColor ?? AppColors.background.withValues(alpha: 0.72),
    useSafeArea: true,
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 420),
      reverseDuration: Duration(milliseconds: 280),
      curve: Easing.emphasizedDecelerate,
      reverseCurve: FlippedCurve(Easing.emphasizedAccelerate),
    ),
    builder: (context) => ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: Builder(builder: builder),
      ),
    ),
  );
}

class AppBottomSheetFrame extends StatelessWidget {
  const AppBottomSheetFrame({
    super.key,
    required this.child,
    required this.title,
    this.docked = false,
    this.trailing,
    this.maxHeightFactor = 0.85,
  });

  final Widget child;
  final String title;

  /// Varian form: menempel di dasar selebar layar, sudut atas bulat, handle,
  /// header `[x]` + judul tengah + [trailing] opsional. Default `false`:
  /// kartu melayang seperti sebelumnya.
  final bool docked;

  /// Aksi kanan header (hanya varian [docked]), mis. [AppSheetDeleteAction].
  final Widget? trailing;

  /// Tinggi maksimum sheet sebagai pecahan tinggi layar (varian [docked]).
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    final bottomInset = MediaQuery.paddingOf(context).bottom;

    if (docked) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.only(bottom: keyboard),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: size.height * maxHeightFactor,
            ),
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(
                  top: BorderSide(
                    color: AppColors.border,
                    width: AppSizing.borderNormal,
                  ),
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: AppSpacing.s8),
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  _DockedHeader(title: title, trailing: trailing),
                  Flexible(child: child),
                  SizedBox(height: bottomInset),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s16,
          0,
          AppSpacing.s16,
          AppSpacing.s16 + keyboard + bottomInset,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: size.height * 0.85),
          child: SizedBox(
            width: double.infinity,
            child: AppCard(
              bordered: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _AppSheetHeader(title: title),
                  Flexible(child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Header varian docked: `[x]` berbingkai 32x32 di kiri, judul tepat di
/// tengah, aksi opsional di kanan (min 32x32, selebar isinya, mis. `Manage`).
/// Ruang kiri/kanan yang disisakan judul agar tidak menabrak aksi.
const double _sideSlot = 72;

class _DockedHeader extends StatelessWidget {
  const _DockedHeader({required this.title, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s6,
        AppSpacing.s16,
        AppSpacing.s6,
      ),
      // 44 agar aksi kanan dapat memiliki area ketuk penuh; bingkainya 32.
      child: SizedBox(
        height: AppSizing.touchMd,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: AppPressable(
                key: const ValueKey('sheet-close'),
                onTap: () => Navigator.of(context).maybePop(),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppSizing.radiusCard),
                  ),
                  child: const Icon(
                    Pixel.close,
                    size: AppSizing.iconMd,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _sideSlot),
                child: Center(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyPrimary,
                  ),
                ),
              ),
            ),
            if (trailing != null)
              Align(
                alignment: Alignment.centerRight,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  child: trailing,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Isi standar sheet form `docked`: [children] bergulir (papan ketik tidak
/// menutupi), [cta] (tombol utama) tetap di dasar.
class AppSheetFormBody extends StatelessWidget {
  const AppSheetFormBody({
    super.key,
    required this.children,
    required this.cta,
  });

  final List<Widget> children;
  final Widget cta;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16,
              AppSpacing.s4,
              AppSpacing.s16,
              AppSpacing.s16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            0,
            AppSpacing.s16,
            AppSpacing.s16,
          ),
          child: cta,
        ),
      ],
    );
  }
}

/// Tombol hapus merah 32x32 untuk slot `trailing` sheet docked.
class AppSheetDeleteAction extends StatelessWidget {
  const AppSheetDeleteAction({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Delete',
      excludeSemantics: true,
      onTap: onPressed,
      child: AppPressable(
        onTap: onPressed,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.dangerBg,
            border: Border.all(color: AppColors.dangerBorder),
            borderRadius: BorderRadius.circular(AppSizing.radiusCard),
          ),
          child: const Icon(
            Pixel.trash,
            size: AppSizing.iconMd,
            color: AppColors.expense,
          ),
        ),
      ),
    );
  }
}

class _AppSheetHeader extends StatelessWidget {
  const _AppSheetHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s12,
        AppSpacing.s8,
        AppSpacing.s12,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.headingSmall,
            ),
          ),
          AppPressable(
            onTap: () => Navigator.of(context).maybePop(),
            child: const Padding(
              padding: EdgeInsets.all(AppSpacing.s4),
              child: Icon(
                Pixel.close,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
