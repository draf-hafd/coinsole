import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_chip.dart';
import 'package:coinsole/core/widgets/app_confirm_dialog.dart';
import 'package:coinsole/core/widgets/app_data_card.dart';
import 'package:coinsole/core/widgets/app_error_view.dart';
import 'package:coinsole/core/widgets/app_snack_bar.dart';
import 'package:coinsole/core/widgets/app_sub_view_scaffold.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/controllers/salary_period_controller.dart';
import 'package:coinsole/features/salary_period/presentation/screens/widgets/salary_period_form_sheet.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';

class SalaryPeriodsScreen extends StatelessWidget {
  const SalaryPeriodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSubViewScaffold(
      title: 'Salary Periods',
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.section,
          AppSpacing.s16,
          AppSpacing.bottomInset(context),
        ),
        children: const [_SalaryPeriodSection()],
      ),
    );
  }
}

class _SalaryPeriodSection extends ConsumerStatefulWidget {
  const _SalaryPeriodSection();

  @override
  ConsumerState<_SalaryPeriodSection> createState() =>
      _SalaryPeriodSectionState();
}

class _SalaryPeriodSectionState extends ConsumerState<_SalaryPeriodSection> {
  final Set<String> _collapsedYears = {};
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(salaryPeriodProvider);
    return AppDataCard(
      label: 'SALARY PERIOD',
      addLabel: 'Add Salary Period',
      onAdd: () => _open(context),
      child: async.when(
        loading: () => const AppChipsLoading(),
        error: (e, _) => AppErrorView(
          failure: asFailure(e),
          onRetry: () => ref.invalidate(salaryPeriodProvider),
          compact: true,
        ),
        data: (periods) => periods.isEmpty
            ? const AppEmptyHint('No salary periods yet')
            : _grouped(context, periods),
      ),
    );
  }

  Widget _grouped(BuildContext context, List<SalaryPeriodModel> periods) {
    final byYear = <String, List<SalaryPeriodModel>>{};
    for (final p in periods) {
      final year = p.endDate.length >= 4 ? p.endDate.substring(0, 4) : '—';
      byYear.putIfAbsent(year, () => []).add(p);
    }
    final years = byYear.keys.toList()..sort((a, b) => b.compareTo(a));

    if (!_initialized) {
      final currentYear = DateTime.now().year.toString();

      _collapsedYears.addAll(years.where((year) => year != currentYear));
      _initialized = true;
    }

    final sections = <Widget>[];
    for (final year in years) {
      if (sections.isNotEmpty) {
        sections.add(const SizedBox(height: AppSpacing.s12));
      }
      final collapsed = _collapsedYears.contains(year);
      sections.add(
        _YearGroupHeader(
          year: year,
          expanded: !collapsed,
          onTap: () => setState(() {
            if (collapsed) {
              _collapsedYears.remove(year);
            } else {
              _collapsedYears.add(year);
            }
          }),
        ),
      );
      sections.add(
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.topLeft,
          child: collapsed
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s8),
                  child: Wrap(
                    spacing: AppSpacing.s8,
                    runSpacing: AppSpacing.s8,
                    children: [
                      for (final p in byYear[year]!)
                        AppChip(
                          label: p.name,
                          onTap: () => _open(context, existing: p),
                          onDelete: () => _delete(context, p),
                        ),
                    ],
                  ),
                ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sections,
    );
  }

  Future<void> _open(
    BuildContext context, {
    SalaryPeriodModel? existing,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await SalaryPeriodFormSheet.show(context, existing: existing);
    if (saved == true) {
      messenger.showAppSnackBar(
        existing == null ? 'Period created' : 'Period updated',
      );
    }
  }

  Future<void> _delete(BuildContext context, SalaryPeriodModel period) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showAppConfirm(
      context,
      title: 'Delete period?',
      message: '"${period.name}" will be removed.',
      confirmLabel: 'Delete',
      confirmVariant: AppButtonVariant.danger,
      icon: Pixel.trash,
    );
    if (!confirmed) return;
    try {
      await ref.read(salaryPeriodControllerProvider).delete(period.id);
      messenger.showAppSnackBar('Salary period deleted');
    } catch (_) {
      messenger.showAppSnackBar('Failed to delete', isError: true);
    }
  }
}

class _YearGroupHeader extends StatelessWidget {
  const _YearGroupHeader({
    required this.year,
    required this.expanded,
    required this.onTap,
  });

  final String year;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(child: Text(year, style: AppTextStyles.bodyNormal)),
          AnimatedRotation(
            turns: expanded ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: const Icon(
              Pixel.chevrondown,
              size: AppSizing.iconSm,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
