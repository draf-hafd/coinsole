import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:coinsole/core/router/bento_stats.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';

const _tabNames = ['Home', 'History', 'Chart', 'Settings'];

/// Bar bawah: prompt tambah transaksi di kiri, tombol bento 2x2 di kanan.
/// Grid perintahnya adalah [AppCommandGrid], dipasang terpisah oleh shell.
class AppCommandBar extends StatelessWidget {
  const AppCommandBar({
    super.key,
    required this.currentIndex,
    required this.isOpen,
    required this.onToggle,
    required this.onAdd,
  });

  final int currentIndex;
  final bool isOpen;
  final VoidCallback onToggle;
  final VoidCallback onAdd;

  static const cursorBlinkInterval = Duration(milliseconds: 530);
  static const double bentoSize = 46;

  /// Inset horizontal isi bar; dipakai juga oleh [AppCommandGrid] agar lebarnya sama.
  static const double horizontalInset = AppSpacing.s12;
  static const double _minBottomInset = 12;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final inset = max(safe.bottom, _minBottomInset);

    return Container(
      color: AppColors.background,
      foregroundDecoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.fromLTRB(
        safe.left + horizontalInset,
        AppSpacing.s8,
        safe.right + horizontalInset,
        inset,
      ),
      child: SizedBox(
        height: bentoSize,
        child: Row(
          children: [
            Expanded(child: _Prompt(onAdd: onAdd)),
            const SizedBox(width: AppSpacing.s8),
            _BentoButton(
              currentIndex: currentIndex,
              isOpen: isOpen,
              onTap: onToggle,
            ),
          ],
        ),
      ),
    );
  }
}

class _Prompt extends StatelessWidget {
  const _Prompt({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Add transaction',
      button: true,
      excludeSemantics: true,
      onTap: onAdd,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact();
          onAdd();
        },
        child: Container(
          height: AppCommandBar.bentoSize,
          padding: const EdgeInsets.only(left: AppSpacing.s12, right: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppSizing.radiusControl),
          ),
          child: Row(
            children: [
              Text(
                r'$',
                style: AppTextStyles.bodyStrong.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              const _BlockCursor(),
              const SizedBox(width: AppSpacing.s4),
              Expanded(
                child: Text(
                  'add transaction...',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySecondary.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Container(
                key: const Key('command-bar-return'),
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppSizing.radiusControl),
                ),
                child: const Icon(
                  Icons.keyboard_return,
                  size: AppSizing.iconMd,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlockCursor extends StatefulWidget {
  const _BlockCursor();

  @override
  State<_BlockCursor> createState() => _BlockCursorState();
}

class _BlockCursorState extends State<_BlockCursor> {
  Timer? _timer;
  bool _visible = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = !MediaQuery.disableAnimationsOf(context);
    if (animate && _timer == null) {
      _timer = Timer.periodic(
        AppCommandBar.cursorBlinkInterval,
        (_) => setState(() => _visible = !_visible),
      );
    } else if (!animate && _timer != null) {
      _timer!.cancel();
      _timer = null;
      _visible = true;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        key: const Key('command-bar-cursor'),
        width: 7,
        height: 15,
        color: _visible ? AppColors.primary : Colors.transparent,
      ),
    );
  }
}

class _BentoButton extends StatelessWidget {
  const _BentoButton({
    required this.currentIndex,
    required this.isOpen,
    required this.onTap,
  });

  final int currentIndex;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: isOpen ? 'Close command grid' : 'Open command grid',
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Container(
          key: const Key('command-bar-bento'),
          width: AppCommandBar.bentoSize,
          height: AppCommandBar.bentoSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(
              color: isOpen ? AppColors.goldBorder : AppColors.border,
            ),
            borderRadius: BorderRadius.circular(AppSizing.radiusControl),
          ),
          child: isOpen
              ? const Icon(
                  Icons.close,
                  size: AppSizing.iconLg,
                  color: AppColors.primary,
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final row in [0, 2])
                      Padding(
                        padding: EdgeInsets.only(
                          top: row == 0 ? 0 : AppSpacing.s4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final i in [row, row + 1])
                              Padding(
                                padding: EdgeInsets.only(
                                  left: i.isEven ? 0 : AppSpacing.s4,
                                ),
                                child: Container(
                                  key: Key('bento-box-$i'),
                                  width: 8,
                                  height: 8,
                                  color: i == currentIndex
                                      ? AppColors.primary
                                      : AppColors.dotTrack,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Grid 2x2 perintah: nama tab + ringkasan, plus footer `Lock app` bila
/// [onLock] tidak null.
class AppCommandGrid extends StatelessWidget {
  const AppCommandGrid({
    super.key,
    required this.stats,
    required this.currentIndex,
    required this.onSelect,
    this.onLock,
  });

  final BentoStats stats;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback? onLock;

  @override
  Widget build(BuildContext context) {
    final summaries = stats.all;
    final safe = MediaQuery.paddingOf(context);

    return Container(
      key: const Key('command-grid'),
      margin: EdgeInsets.fromLTRB(
        safe.left + AppCommandBar.horizontalInset,
        0,
        safe.right + AppCommandBar.horizontalInset,
        AppSpacing.s8,
      ),
      padding: const EdgeInsets.all(AppSpacing.s8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.goldFrame, width: 1.5),
        borderRadius: BorderRadius.circular(AppSizing.radiusCard),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in [0, 2])
            Padding(
              padding: EdgeInsets.only(top: row == 0 ? 0 : AppSpacing.s8),
              child: Row(
                children: [
                  for (final i in [row, row + 1]) ...[
                    if (i.isOdd) const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: _GridCell(
                        index: i,
                        name: _tabNames[i],
                        summary: summaries[i],
                        selected: i == currentIndex,
                        onTap: () => onSelect(i),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          if (onLock != null) ...[
            const SizedBox(height: AppSpacing.s8),
            const Divider(height: 1, thickness: 1, color: AppColors.border),
            Semantics(
              container: true,
              label: 'Lock app',
              button: true,
              excludeSemantics: true,
              onTap: onLock,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onLock,
                child: Container(
                  height: AppSizing.touchMd,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                  ),
                  child: Text(
                    'Lock app (PIN)',
                    style: AppTextStyles.bodySecondary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GridCell extends StatelessWidget {
  const _GridCell({
    required this.index,
    required this.name,
    required this.summary,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final String name;
  final String summary;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$name, $summary',
      button: true,
      selected: selected,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        key: Key('grid-cell-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(AppSpacing.s12),
          decoration: BoxDecoration(
            color: selected ? AppColors.surfaceVariant : AppColors.background,
            border: Border.all(
              color: selected ? AppColors.goldBorder : AppColors.border,
            ),
            borderRadius: BorderRadius.circular(AppSizing.radiusCard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    Container(
                      key: Key('grid-dot-$index'),
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                  ],
                  Text(
                    name,
                    style: AppTextStyles.bodyStrong.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                summary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.meta,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
