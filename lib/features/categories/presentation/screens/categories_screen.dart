import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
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
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/presentation/controllers/category_controller.dart';
import 'package:coinsole/features/categories/presentation/screens/widgets/category_form_sheet.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSubViewScaffold(
      title: 'Categories',
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.section,
          AppSpacing.s16,
          AppSpacing.bottomInset(context),
        ),
        children: const [_CategorySection()],
      ),
    );
  }
}

class _CategorySection extends ConsumerWidget {
  const _CategorySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(categoriesProvider);
    return AppDataCard(
      label: 'CATEGORIES',
      addLabel: 'Add Category',
      onAdd: () => _open(context),
      child: async.when(
        loading: () => const AppChipsLoading(),
        error: (e, _) => AppErrorView(
          failure: asFailure(e),
          onRetry: () => ref.invalidate(categoriesProvider),
          compact: true,
        ),
        data: (categories) => categories.isEmpty
            ? const AppEmptyHint('No categories yet')
            : _grouped(context, ref, categories),
      ),
    );
  }

  Widget _grouped(
    BuildContext context,
    WidgetRef ref,
    List<CategoryModel> categories,
  ) {
    const groups = [
      ('expense', 'EXPENSE'),
      ('income', 'INCOME'),
      ('both', 'BOTH'),
    ];
    final sections = <Widget>[];
    for (final (type, label) in groups) {
      final items = categories.where((c) => c.type == type).toList();
      if (items.isEmpty) continue;
      if (sections.isNotEmpty) {
        sections.add(const SizedBox(height: AppSpacing.s12));
      }
      sections.add(_SectionLabel(label));
      sections.add(
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            for (final c in items)
              AppChip(
                label: c.name,
                leadingColor: AppColors.fromHex(c.color),
                onTap: () => _open(context, existing: c),
                onDelete: () => _delete(context, ref, c),
              ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sections,
    );
  }

  Future<void> _open(BuildContext context, {CategoryModel? existing}) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await CategoryFormSheet.show(context, existing: existing);
    if (saved == true) {
      messenger.showAppSnackBar(
        existing == null ? 'Category created' : 'Category updated',
      );
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    CategoryModel category,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showAppConfirm(
      context,
      title: 'Delete category?',
      message: '"${category.name}" will be removed.',
      confirmLabel: 'Delete',
      confirmVariant: AppButtonVariant.danger,
      icon: Pixel.trash,
    );
    if (!confirmed) return;
    try {
      await ref.read(categoryControllerProvider).delete(category.id);
      messenger.showAppSnackBar('Category deleted');
    } catch (_) {
      messenger.showAppSnackBar('Failed to delete', isError: true);
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Text(text, style: AppTextStyles.titleMd),
    );
  }
}
