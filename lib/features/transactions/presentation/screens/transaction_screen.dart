import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_header.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_heatmap_card.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_list.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_nav_row.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_search_bar.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_search_summary.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/history/history_type_chips.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';

class TransactionScreen extends ConsumerWidget {
  const TransactionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(categoriesProvider);
    final searchOpen = ref.watch(historySearchOpenProvider);
    final query = ref.watch(transactionSearchProvider).trim();
    final type = ref.watch(historyTypeFilterProvider);
    final searching =
        searchOpen && (query.isNotEmpty || type != HistoryTypeFilter.all);

    return SafeArea(
      bottom: false,
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HistoryHeader(onToggleSearch: () => toggleHistorySearch(ref)),
            SizedBox(
              key: const ValueKey('history-heatmap-slot'),
              child: searchOpen ? null : const HistoryHeatmapCard(),
            ),
            if (searchOpen) ...[
              const HistorySearchBar(),
              const HistoryTypeChips(),
            ],
            if (searching)
              const HistorySearchSummary()
            else
              const HistoryNavRow(),
            const Expanded(child: HistoryList()),
          ],
        ),
      ),
    );
  }
}
