import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/salary_period/domain/active_period.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_popover.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';
import 'package:pixelarticons/pixel.dart';

enum HistoryRangeChoice {
  day('Day'),
  week('Week'),
  month('Month'),
  year('Year'),
  all('All'),
  period('Period');

  const HistoryRangeChoice(this.label);

  final String label;

  static HistoryRangeChoice of(RangeFilter range) {
    if (range.isSalaryPeriod) return HistoryRangeChoice.period;
    return switch (range.unit) {
      RangeUnit.day => HistoryRangeChoice.day,
      RangeUnit.week => HistoryRangeChoice.week,
      RangeUnit.month => HistoryRangeChoice.month,
      RangeUnit.year => HistoryRangeChoice.year,
      RangeUnit.all => HistoryRangeChoice.all,
    };
  }
}

Future<void> selectCurrentPeriod(WidgetRef ref) async {
  final List<SalaryPeriodModel> periods;
  try {
    periods = await ref.read(salaryPeriodProvider.future);
  } catch (_) {
    return;
  }
  if (periods.isEmpty) return;

  final now = DateTime.now();
  final current =
      activePeriodFor(periods, DateTime(now.year, now.month, now.day)) ??
      ([...periods]..sort((a, b) => b.startDate.compareTo(a.startDate))).first;

  ref.read(rangeFilterProvider.notifier).state = RangeFilter.period(current);
}

class HistoryRangeDropdown extends ConsumerStatefulWidget {
  const HistoryRangeDropdown({super.key});

  @override
  ConsumerState<HistoryRangeDropdown> createState() =>
      _HistoryRangeDropdownState();
}

class _HistoryRangeDropdownState extends ConsumerState<HistoryRangeDropdown> {
  final _link = LayerLink();
  bool _open = false;

  void _setOpen(bool value) => setState(() => _open = value);

  void _choose(HistoryRangeChoice choice) {
    _setOpen(false);
    if (choice == HistoryRangeChoice.period) {
      selectCurrentPeriod(ref);
      return;
    }
    final unit = RangeUnit.values.byName(choice.name);
    ref.read(rangeFilterProvider.notifier).state = RangeFilter.now(unit);
  }

  @override
  Widget build(BuildContext context) {
    final active = HistoryRangeChoice.of(ref.watch(rangeFilterProvider));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CompositedTransformTarget(
          link: _link,
          child: AppPressable(
            key: const ValueKey('history-range-button'),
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
                    key: const ValueKey('history-range-chevron'),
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
              for (final choice in HistoryRangeChoice.values)
                AppPressable(
                  key: ValueKey('history-range-${choice.name}'),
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
