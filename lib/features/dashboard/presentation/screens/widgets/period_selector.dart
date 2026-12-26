import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/utils/today_provider.dart';
import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/salary_period/domain/active_period.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_view.dart';
import 'package:pixelarticons/pixelarticons.dart';
import 'package:skeletonizer/skeletonizer.dart';

class PeriodSelector extends ConsumerStatefulWidget {
  const PeriodSelector({super.key});

  @override
  ConsumerState<PeriodSelector> createState() => _PeriodSelectorState();
}

class _PeriodSelectorState extends ConsumerState<PeriodSelector> {
  bool _sheetOpen = false;

  @override
  Widget build(BuildContext context) {
    final selection = ref.watch(selectedPeriodProvider);
    final effective = ref.watch(effectivePeriodProvider);

    final label = effective.hasError
        ? '-'
        : switch (selection) {
            AutoPeriod() =>
              effective.valueOrNull?.name ??
                  (effective.isLoading ? 'June 2026' : 'Current Period'),
            AllPeriods() => 'All Periods',
            SpecificPeriod() => effective.valueOrNull?.name ?? '...',
          };
    final periodDetails =
        effective.valueOrNull != null && selection is! AllPeriods
        ? '${DateFormat('d MMM').format(DateTime.parse(effective.valueOrNull!.startDate))} - ${DateFormat('d MMM').format(DateTime.parse(effective.valueOrNull!.endDate))}'
        : '';

    return AppPressable(
      onTap: _openPicker,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Skeletonizer(
          enabled: effective.isLoading && !effective.hasValue,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    style: AppTextStyles.bodyPrimary.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  if (periodDetails.isNotEmpty)
                    Text(
                      periodDetails,
                      maxLines: 1,
                      style: AppTextStyles.meta.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: AppSpacing.s8),
              AnimatedRotation(
                turns: _sheetOpen ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Icon(
                  Pixel.chevrondown,
                  size: AppSizing.iconMd,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openPicker() async {
    setState(() => _sheetOpen = true);
    var manage = false;
    await showAppBottomSheet<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.68),
      builder: (sheetContext) {
        return AppBottomSheetFrame(
          docked: true,
          title: 'Select period',
          maxHeightFactor: 0.8,
          trailing: _ManageAction(
            onTap: () {
              manage = true;
              Navigator.of(sheetContext).pop();
            },
          ),
          child: const _PeriodPickerSheet(),
        );
      },
    );
    if (!mounted) return;
    setState(() => _sheetOpen = false);
    if (manage) context.push(AppRoutes.salaryPeriods);
  }
}

class _ManageAction extends StatelessWidget {
  const _ManageAction({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        child: Align(
          widthFactor: 1,
          child: Text(
            'Manage',
            style: AppTextStyles.bodyPrimary.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

const _selectedFill = Color(0xFF1D1A12);

class _PeriodPickerSheet extends ConsumerStatefulWidget {
  const _PeriodPickerSheet();

  @override
  ConsumerState<_PeriodPickerSheet> createState() => _PeriodPickerSheetState();
}

class _PeriodPickerSheetState extends ConsumerState<_PeriodPickerSheet> {
  int? _pickedYear;

  int _yearOf(SalaryPeriodModel period) =>
      DateTime.parse(period.startDate).year;

  bool _isCurrentPeriod(SalaryPeriodModel period) =>
      periodCovers(period, ref.read(todayProvider));

  /// Tahun awal: tahun periode terpilih; Auto = tahun periode yang mencakup
  /// hari ini; selain itu (All, atau tidak ada) tahun terbaru.
  int _initialYear(List<SalaryPeriodModel> periods, PeriodSelection sel) {
    final newest = periods.isEmpty
        ? ref.read(todayProvider).year
        : periods.map(_yearOf).reduce((a, b) => a > b ? a : b);
    switch (sel) {
      case SpecificPeriod(:final period):
        return _yearOf(period);
      case AutoPeriod():
        for (final p in periods) {
          if (_isCurrentPeriod(p)) return _yearOf(p);
        }
        return newest;
      case AllPeriods():
        return newest;
    }
  }

  void _select(PeriodSelection selection) {
    ref.read(selectedPeriodProvider.notifier).state = selection;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final periodsAsync = ref.watch(salaryPeriodProvider);
    final selection = ref.watch(selectedPeriodProvider);

    return periodsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.s24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Failed to load periods',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyStrong.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              '$error',
              textAlign: TextAlign.center,
              style: AppTextStyles.meta,
            ),
            const SizedBox(height: AppSpacing.section),
            TextButton(
              onPressed: () => ref.invalidate(salaryPeriodProvider),
              child: Builder(
                builder: (context) => Text(
                  'Try Again',
                  style: AppTextStyles.bodyStrong.copyWith(
                    // Warna tombol, agar meredup saat ditekan.
                    color: DefaultTextStyle.of(context).style.color,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      data: (periods) {
        final years = periods.map(_yearOf).toSet().toList()
          ..sort((a, b) => b.compareTo(a));
        final year = _pickedYear ?? _initialYear(periods, selection);
        final filtered = periods.where((p) => _yearOf(p) == year).toList()
          ..sort((a, b) => b.startDate.compareTo(a.startDate));

        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s4,
            AppSpacing.s16,
            AppSpacing.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PanelCard(
                children: [
                  _QuickRow(
                    icon: Pixel.calendar,
                    title: 'Current Period',
                    subtitle: "Auto · matches today's date",
                    selected: selection is AutoPeriod,
                    onTap: () => _select(const AutoPeriod()),
                  ),
                  _QuickRow(
                    icon: Pixel.menu,
                    title: 'All Periods',
                    subtitle: 'Combined across all periods',
                    selected: selection is AllPeriods,
                    onTap: () => _select(const AllPeriods()),
                  ),
                ],
              ),
              if (years.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final y in years)
                          Padding(
                            padding: const EdgeInsets.only(
                              right: AppSpacing.s8,
                            ),
                            child: _YearChip(
                              year: y,
                              selected: y == year,
                              onTap: () => setState(() => _pickedYear = y),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s12),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.s24),
                  child: Text(
                    'No periods for $year',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySecondary,
                  ),
                )
              else
                Flexible(
                  child: SingleChildScrollView(
                    child: _PanelCard(
                      inset: true,
                      children: [
                        for (final period in filtered)
                          _PeriodRow(
                            period: period,
                            isCurrent: _isCurrentPeriod(period),
                            selected:
                                selection is SpecificPeriod &&
                                selection.period.id == period.id,
                            onTap: () => _select(SpecificPeriod(period)),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Kartu `surface` dengan pemisah tipis antarbaris.
class _PanelCard extends StatelessWidget {
  const _PanelCard({required this.children, this.inset = false});

  final List<Widget> children;

  /// Pemisah inset 16/16 (daftar periode) alih-alih selebar kartu.
  final bool inset;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizing.radiusCard),
      child: DecoratedBox(
        decoration: const BoxDecoration(color: AppColors.surface),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, c) in children.indexed) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  indent: inset ? AppSpacing.s16 : 0,
                  endIndent: inset ? AppSpacing.s16 : 0,
                  color: AppColors.surfaceVariant,
                ),
              c,
            ],
          ],
        ),
      ),
    );
  }
}

class _RowShell extends StatelessWidget {
  const _RowShell({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: Container(
        color: selected ? _selectedFill : null,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: child,
      ),
    );
  }
}

class _QuickRow extends StatelessWidget {
  const _QuickRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _RowShell(
      selected: selected,
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            size: AppSizing.iconMd,
            color: selected ? AppColors.primary : AppColors.textMuted,
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyPrimary.copyWith(
                    color: selected ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.meta,
                ),
              ],
            ),
          ),
          if (selected) ...[
            const SizedBox(width: AppSpacing.s8),
            const Icon(
              Pixel.check,
              size: AppSizing.iconMd,
              color: AppColors.primary,
            ),
          ],
        ],
      ),
    );
  }
}

class _PeriodRow extends StatelessWidget {
  const _PeriodRow({
    required this.period,
    required this.isCurrent,
    required this.selected,
    required this.onTap,
  });

  final SalaryPeriodModel period;
  final bool isCurrent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final salary = period.salaryAmount;
    return _RowShell(
      selected: selected,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        period.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyPrimary.copyWith(
                          color: selected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(width: AppSpacing.s8),
                      const _CurrentBadge(),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(periodRangeLabel(period), style: AppTextStyles.meta),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Text(
            salary == null
                ? '—'
                : 'Rp ${CurrencyFormatter.compactBare(salary)}',
            style: AppTextStyles.bodySecondary,
          ),
          if (selected) ...[
            const SizedBox(width: AppSpacing.s8),
            const Icon(
              Pixel.check,
              size: AppSizing.iconMd,
              color: AppColors.primary,
            ),
          ],
        ],
      ),
    );
  }
}

class _CurrentBadge extends StatelessWidget {
  const _CurrentBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s6,
        vertical: AppSpacing.s2,
      ),
      decoration: BoxDecoration(
        color: AppColors.goldBadge,
        border: Border.all(color: AppColors.goldBorder),
        borderRadius: BorderRadius.circular(AppSizing.radiusCard),
      ),
      child: Text(
        'CURRENT',
        style: AppTextStyles.micro.copyWith(color: AppColors.primary),
      ),
    );
  }
}

class _YearChip extends StatelessWidget {
  const _YearChip({
    required this.year,
    required this.selected,
    required this.onTap,
  });

  final int year;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
        decoration: BoxDecoration(
          color: selected ? AppColors.goldBadge : AppColors.surface,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
          borderRadius: BorderRadius.circular(AppSizing.radiusCard),
        ),
        child: Align(
          widthFactor: 1,
          child: Text(
            '$year',
            style: AppTextStyles.bodyPrimary.copyWith(
              color: selected ? AppColors.primary : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
