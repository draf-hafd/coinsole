import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_confirm_dialog.dart';
import 'package:coinsole/core/widgets/app_data_card.dart';
import 'package:coinsole/core/widgets/app_error_view.dart';
import 'package:coinsole/core/widgets/app_fab.dart';
import 'package:coinsole/core/widgets/app_helper_text.dart';
import 'package:coinsole/core/widgets/app_list_card.dart';
import 'package:coinsole/core/widgets/app_list_section.dart';
import 'package:coinsole/core/widgets/app_segmented_filter.dart';
import 'package:coinsole/core/widgets/app_snack_bar.dart';
import 'package:coinsole/core/widgets/app_sub_view_scaffold.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/domain/system_category.dart';
import 'package:coinsole/features/categories/presentation/controllers/category_controller.dart';
import 'package:coinsole/features/categories/presentation/screens/widgets/category_form_sheet.dart';
import 'package:coinsole/features/categories/presentation/screens/widgets/category_row.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/categories/presentation/states/category_view.dart';
import 'package:pixelarticons/pixel.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  CategoryFilter _filter = CategoryFilter.all;
  final Set<int> _dismissedIds = {};

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<CategoryModel>>>(categoriesProvider, (_, next) {
      final list = next.valueOrNull;
      if (list == null || _dismissedIds.isEmpty) return;
      final remaining = list.map((c) => c.id).toSet();
      _dismissedIds.removeWhere((id) => !remaining.contains(id));
    });
    final async = ref.watch(categoriesProvider);

    return AppSubViewScaffold(
      title: 'Categories',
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
              onRetry: () => ref.invalidate(categoriesProvider),
              compact: true,
            ),
            data: (rawCategories) {
              final categories = rawCategories
                  .where((c) => !_dismissedIds.contains(c.id))
                  .toList();
              if (categories.isEmpty) {
                return const AppEmptyHint('No categories yet');
              }
              return _buildContent(context, categories);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<CategoryModel> categories) {
    final counts = categoryCounts(categories);
    final groups = visibleGroups(categories, _filter);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSegmentedFilter<CategoryFilter>(
          segments: [
            AppSegment(
              value: CategoryFilter.all,
              label: 'All (${counts.all})',
            ),
            AppSegment(
              value: CategoryFilter.expense,
              label: 'Expense (${counts.expense})',
            ),
            AppSegment(
              value: CategoryFilter.income,
              label: 'Income (${counts.income})',
            ),
          ],
          selected: _filter,
          onChanged: (value) => setState(() => _filter = value),
        ),
        const SizedBox(height: AppSpacing.section),
        for (final group in groups)
          AppListSection(
            label: group.label,
            child: AppListCard(
              children: [
                for (final category in group.items)
                  _buildRow(context, category),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, CategoryModel category) {
    final system = isSystemCategory(category);
    final row = CategoryRow(
      category: category,
      isSystem: system,
      onTap: () => _open(context, existing: category),
    );
    if (system) return row;

    return Dismissible(
      key: ValueKey('category-${category.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppColors.expense,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.s24),
        child: const Icon(Pixel.trash, color: Colors.white),
      ),
      confirmDismiss: (_) => _confirmDelete(context, category),
      onDismissed: (_) => _delete(category),
      child: row,
    );
  }

  Future<void> _open(BuildContext context, {CategoryModel? existing}) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await CategoryFormSheet.show(context, existing: existing);
    if (!context.mounted) return;
    switch (result) {
      case CategoryFormResult.saved:
        messenger.showAppSnackBar(
          existing == null ? 'Category created' : 'Category updated',
        );
      case CategoryFormResult.deleted:
        if (existing != null && await _confirmDelete(context, existing)) {
          await _delete(existing);
        }
      case null:
        break;
    }
  }

  Future<bool> _confirmDelete(BuildContext context, CategoryModel category) {
    return showAppConfirm(
      context,
      title: 'Delete category?',
      message: '"${category.name}" will be removed.',
      confirmLabel: 'Delete',
      confirmVariant: AppButtonVariant.danger,
      icon: Pixel.trash,
    );
  }

  Future<void> _delete(CategoryModel category) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _dismissedIds.add(category.id));
    try {
      await ref.read(categoryControllerProvider).delete(category.id);
      messenger.showAppSnackBar('Category deleted');
    } catch (_) {
      if (mounted) {
        setState(() => _dismissedIds.remove(category.id));
      }
      ref.invalidate(categoriesProvider);
      messenger.showAppSnackBar('Failed to delete', isError: true);
    }
  }
}
