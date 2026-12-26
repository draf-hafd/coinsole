import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/today_provider.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_confirm_dialog.dart';
import 'package:coinsole/core/widgets/app_data_card.dart';
import 'package:coinsole/core/widgets/app_error_view.dart';
import 'package:coinsole/core/widgets/app_fab.dart';
import 'package:coinsole/core/widgets/app_helper_text.dart';
import 'package:coinsole/core/widgets/app_list_card.dart';
import 'package:coinsole/core/widgets/app_list_section.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/core/widgets/app_snack_bar.dart';
import 'package:coinsole/core/widgets/app_sub_view_scaffold.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/controllers/salary_period_controller.dart';
import 'package:coinsole/features/salary_period/presentation/screens/widgets/active_period_card.dart';
import 'package:coinsole/features/salary_period/presentation/screens/widgets/salary_period_form_sheet.dart';
import 'package:coinsole/features/salary_period/presentation/screens/widgets/salary_period_row.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_view.dart';
import 'package:pixelarticons/pixel.dart';

class SalaryPeriodsScreen extends ConsumerStatefulWidget {
  const SalaryPeriodsScreen({super.key});

  @override
  ConsumerState<SalaryPeriodsScreen> createState() =>
      _SalaryPeriodsScreenState();
}

class _SalaryPeriodsScreenState extends ConsumerState<SalaryPeriodsScreen> {
  final Set<String> _expanded = {};
  final Set<int> _dismissedIds = {};
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<SalaryPeriodModel>>>(salaryPeriodProvider, (
      _,
      next,
    ) {
      final list = next.valueOrNull;
      if (list == null || _dismissedIds.isEmpty) return;
      final remaining = list.map((p) => p.id).toSet();
      _dismissedIds.removeWhere((id) => !remaining.contains(id));
    });

    final async = ref.watch(salaryPeriodProvider);
    final today = ref.watch(todayProvider);

    return AppSubViewScaffold(
      title: 'Salary Periods',
      fab: AppFab(onPressed: () => _open(context)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.section,
          AppSpacing.s16,
          AppSubViewScaffold.fabClearance +
              MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          const AppHelperText('Tap to edit · swipe left to delete'),
          const SizedBox(height: AppSpacing.s12),
          async.when(
            loading: () => const AppChipsLoading(),
            error: (e, _) => AppErrorView(
              failure: asFailure(e),
              onRetry: () => ref.invalidate(salaryPeriodProvider),
              compact: true,
            ),
            data: (rawPeriods) {
              final periods = rawPeriods
                  .where((p) => !_dismissedIds.contains(p.id))
                  .toList();
              if (periods.isEmpty) {
                return const AppEmptyHint('No salary periods yet');
              }
              return _buildContent(context, periods, today);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<SalaryPeriodModel> periods,
    DateTime today,
  ) {
    final grouped = groupPeriods(periods, today);
    if (!_initialized) {
      final defaultYear = defaultExpandedYear(grouped.groups, today);
      if (defaultYear.isNotEmpty) {
        _expanded.add(defaultYear);
      }
      _initialized = true;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (grouped.active != null)
          AppListSection(
            label: 'ACTIVE PERIOD',
            child: AppListCard(
              borderColor: AppColors.goldBorder,
              children: [
                _wrapDismissible(
                  context,
                  grouped.active!,
                  ActivePeriodCard(
                    period: grouped.active!,
                    onTap: () => _open(context, existing: grouped.active),
                  ),
                ),
              ],
            ),
          ),
        for (final group in grouped.groups) _buildYearGroup(context, group),
      ],
    );
  }

  Widget _buildYearGroup(BuildContext context, PeriodYearGroup group) {
    final isExpanded = _expanded.contains(group.year);
    if (!isExpanded) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.section),
        child: AppListCard(
          children: [
            _CollapsedYearRow(
              year: group.year,
              countLabel: group.collapsedCountLabel,
              onTap: () => _toggleYear(group.year),
            ),
          ],
        ),
      );
    }

    return AppListSection(
      label: group.expandedLabel,
      onHeaderTap: () => _toggleYear(group.year),
      trailing: const Icon(
        Pixel.chevronup,
        size: AppSizing.iconSm,
        color: AppColors.textMuted,
      ),
      child: AppListCard(
        children: [
          for (final period in group.periods)
            _wrapDismissible(
              context,
              period,
              SalaryPeriodRow(
                period: period,
                onTap: () => _open(context, existing: period),
              ),
            ),
        ],
      ),
    );
  }

  void _toggleYear(String year) {
    setState(() {
      if (_expanded.contains(year)) {
        _expanded.remove(year);
      } else {
        _expanded.add(year);
      }
    });
  }

  Widget _wrapDismissible(
    BuildContext context,
    SalaryPeriodModel period,
    Widget child,
  ) {
    return Dismissible(
      key: ValueKey('salary-period-${period.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppColors.expense,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.s24),
        child: const Icon(Pixel.trash, color: Colors.white),
      ),
      confirmDismiss: (_) => _confirmDelete(context, period),
      onDismissed: (_) => _delete(period),
      child: child,
    );
  }

  Future<void> _open(
    BuildContext context, {
    SalaryPeriodModel? existing,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await SalaryPeriodFormSheet.show(
      context,
      existing: existing,
    );
    if (!context.mounted) return;
    switch (result) {
      case SalaryPeriodFormResult.saved:
        messenger.showAppSnackBar(
          existing == null ? 'Period created' : 'Period updated',
        );
      case SalaryPeriodFormResult.deleted:
        if (existing != null && await _confirmDelete(context, existing)) {
          await _delete(existing);
        }
      case null:
        break;
    }
  }

  Future<bool> _confirmDelete(
    BuildContext context,
    SalaryPeriodModel period,
  ) {
    return showAppConfirm(
      context,
      title: 'Delete period?',
      message: '"${period.name}" will be removed.',
      confirmLabel: 'Delete',
      confirmVariant: AppButtonVariant.danger,
      icon: Pixel.trash,
    );
  }

  Future<void> _delete(SalaryPeriodModel period) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _dismissedIds.add(period.id));
    try {
      await ref.read(salaryPeriodControllerProvider).delete(period.id);
      messenger.showAppSnackBar('Salary period deleted');
    } catch (_) {
      if (mounted) {
        setState(() => _dismissedIds.remove(period.id));
      }
      ref.invalidate(salaryPeriodProvider);
      messenger.showAppSnackBar('Failed to delete', isError: true);
    }
  }
}

class _CollapsedYearRow extends StatelessWidget {
  const _CollapsedYearRow({
    required this.year,
    required this.countLabel,
    required this.onTap,
  });

  final String year;
  final String countLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                year,
                style: AppTextStyles.bodyPrimary.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Text(
              countLabel,
              style: AppTextStyles.meta.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(width: AppSpacing.s6),
            const Icon(
              Pixel.chevrondown,
              size: AppSizing.iconSm,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
