import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/today_provider.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/chart/presentation/states/chart_state.dart';
import 'package:coinsole/features/salary_period/domain/active_period.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_popover.dart';
import 'package:pixelarticons/pixel.dart';

enum ChartRangeChoice {
  week('Week'),
  month('Month'),
  year('Year'),
  period('Period');

  const ChartRangeChoice(this.label);

  final String label;

  static ChartRangeChoice of(ChartFilter filter) {
    if (filter.isSalaryPeriod) return ChartRangeChoice.period;
    return switch (filter.unit) {
      ChartUnit.week => ChartRangeChoice.week,
      ChartUnit.month => ChartRangeChoice.month,
      ChartUnit.year => ChartRangeChoice.year,
    };
  }
}

Future<void> selectCurrentChartPeriod(WidgetRef ref) async {
  final List<SalaryPeriodModel> periods;
  try {
    periods = await ref.read(salaryPeriodProvider.future);
  } catch (_) {
    return;
  }
  if (periods.isEmpty) return;
  final current =
      activePeriodFor(periods, ref.read(todayProvider)) ??
      ([...periods]..sort((a, b) => b.startDate.compareTo(a.startDate))).first;
  ref.read(chartFilterProvider.notifier).state = ChartFilter.period(current);
}

class ChartRangeDropdown extends ConsumerStatefulWidget {
  const ChartRangeDropdown({super.key});

  @override
  ConsumerState<ChartRangeDropdown> createState() => _ChartRangeDropdownState();
}

class _ChartRangeDropdownState extends ConsumerState<ChartRangeDropdown> {
  final _link = LayerLink();
  bool _open = false;

  void _setOpen(bool value) => setState(() => _open = value);

  void _choose(ChartRangeChoice choice) {
    _setOpen(false);
    if (choice == ChartRangeChoice.period) {
      selectCurrentChartPeriod(ref);
      return;
    }
    ref.read(chartFilterProvider.notifier).state = ChartFilter(
      unit: ChartUnit.values.byName(choice.name),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = ChartRangeChoice.of(ref.watch(chartFilterProvider));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CompositedTransformTarget(
          link: _link,
          child: AppPressable(
            key: const ValueKey('chart-range-button'),
            onTap: () => _setOpen(!_open),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    active.label,
                    style: AppTextStyles.bodyPrimary.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    key: const ValueKey('chart-range-chevron'),
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 120),
                    child: const Icon(
                      Pixel.chevrondown,
                      size: 14,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        CapturePopover(
          link: _link,
          open: _open,
          onClose: () => _setOpen(false),
          width: 132,
          maxHeight: 280,
          targetAnchor: Alignment.bottomRight,
          followerAnchor: Alignment.topRight,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final choice in ChartRangeChoice.values)
                AppPressable(
                  key: ValueKey('chart-range-${choice.name}'),
                  onTap: () => _choose(choice),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          choice.label,
                          style: AppTextStyles.bodyPrimary.copyWith(
                            color: choice == active
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
