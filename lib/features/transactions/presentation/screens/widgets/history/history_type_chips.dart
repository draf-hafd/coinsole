import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_header.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';

class HistoryTypeChips extends ConsumerWidget {
  const HistoryTypeChips({super.key});

  static const _labels = {
    HistoryTypeFilter.all: 'All',
    HistoryTypeFilter.expense: 'Expense',
    HistoryTypeFilter.income: 'Income',
    HistoryTypeFilter.transfer: 'Transfer',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(historyTypeFilterProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(historyMargin, 10, historyMargin, 0),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final entry in _labels.entries)
            _Chip(
              key: ValueKey('history-chip-${entry.key.name}'),
              label: entry.value,
              selected: entry.key == active,
              onTap: () => ref.read(historyTypeFilterProvider.notifier).state =
                  entry.key,
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: AppPressable(
        onTap: onTap,
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizing.radiusCard),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: AppTextStyles.meta.copyWith(
                color: selected ? AppColors.textDark : AppColors.textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
