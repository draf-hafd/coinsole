import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_range_dropdown.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';
import 'package:pixelarticons/pixel.dart';

const double historyMargin = 22;

class HistoryHeader extends ConsumerWidget {
  const HistoryHeader({super.key, required this.onToggleSearch});

  final VoidCallback onToggleSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchOpen = ref.watch(historySearchOpenProvider);
    return SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.only(
          left: historyMargin,
          right: historyMargin,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'History',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.screenTitle.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Semantics(
              button: true,
              label: 'Search',
              child: AppPressable(
                key: const ValueKey('history-search-button'),
                onTap: onToggleSearch,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(
                          AppSizing.radiusCard,
                        ),
                        border: Border.all(
                          color: searchOpen
                              ? AppColors.goldBorder
                              : AppColors.surfaceVariant,
                        ),
                      ),
                      child: const Icon(
                        Pixel.search,
                        size: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            const HistoryRangeDropdown(),
          ],
        ),
      ),
    );
  }
}
