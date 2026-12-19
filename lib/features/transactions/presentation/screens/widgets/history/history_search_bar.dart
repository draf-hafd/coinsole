import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_header.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';
import 'package:pixelarticons/pixel.dart';

void toggleHistorySearch(WidgetRef ref) {
  final open = ref.read(historySearchOpenProvider);
  if (open) {
    ref.read(transactionSearchProvider.notifier).state = '';
    ref.read(historyTypeFilterProvider.notifier).state = HistoryTypeFilter.all;
  }
  ref.read(historySearchOpenProvider.notifier).state = !open;
}

class HistorySearchBar extends ConsumerStatefulWidget {
  const HistorySearchBar({super.key});

  @override
  ConsumerState<HistorySearchBar> createState() => _HistorySearchBarState();
}

class _HistorySearchBarState extends ConsumerState<HistorySearchBar> {
  static const _debounce = Duration(milliseconds: 300);

  final _controller = TextEditingController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.text = ref.read(transactionSearchProvider);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      ref.read(transactionSearchProvider.notifier).state = value.trim();
    });
  }

  void _clear() {
    _timer?.cancel();
    _controller.clear();
    ref.read(transactionSearchProvider.notifier).state = '';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(historyMargin, 4, historyMargin, 0),
      child: Container(
        height: 44,
        padding: const EdgeInsets.only(left: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizing.radiusCard),
          border: Border.all(color: AppColors.primary, width: 1.5),
        ),
        child: Row(
          children: [
            Text(
              r'$',
              style: AppTextStyles.screenTitle.copyWith(
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                key: const ValueKey('history-search-field'),
                controller: _controller,
                autofocus: true,
                onChanged: _onChanged,
                textInputAction: TextInputAction.search,
                cursorColor: AppColors.primary,
                cursorWidth: 8,
                cursorHeight: 16,
                cursorRadius: Radius.zero,
                style: AppTextStyles.screenTitle.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            Semantics(
              button: true,
              label: 'Clear search',
              child: InkWell(
                key: const ValueKey('history-search-clear'),
                onTap: _clear,
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Pixel.close,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
