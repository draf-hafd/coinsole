import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_color_picker.dart';
import 'package:coinsole/core/widgets/app_field_label.dart';
import 'package:coinsole/core/widgets/app_snack_bar.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/domain/system_category.dart';
import 'package:coinsole/features/categories/presentation/controllers/category_controller.dart';

class CategoryFormSheet extends ConsumerStatefulWidget {
  const CategoryFormSheet({super.key, this.existing});

  final CategoryModel? existing;

  bool get isEditing => existing != null;

  static Future<bool?> show(BuildContext context, {CategoryModel? existing}) {
    return showAppBottomSheet<bool>(
      context: context,
      builder: (_) => CategoryFormSheet(existing: existing),
    );
  }

  @override
  ConsumerState<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends ConsumerState<CategoryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  late String _type;
  late String _color;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _type = existing?.type ?? 'expense';
    _color = existing?.color ?? appColorPalette.first;
    _nameController.text = existing?.name ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _isSystemLocked =>
      widget.existing != null && isSystemCategory(widget.existing!);

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(categoryControllerProvider);
    final existing = widget.existing;
    final locked = _isSystemLocked;
    final name = locked ? existing!.name : _nameController.text.trim();
    final type = locked ? existing!.type : _type;
    try {
      if (existing != null) {
        await controller.update(
          id: existing.id,
          name: name,
          color: _color,
          type: type,
        );
      } else {
        await controller.create(name: name, color: _color, type: type);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      final message = e is Failure ? e.message : 'Failed to save category';
      messenger.showAppSnackBar(message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheetFrame(
      title: widget.isEditing ? 'EDIT CATEGORY' : 'NEW CATEGORY',
      child: SingleChildScrollView(
        padding: AppSpacing.form,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppFieldLabel('NAME'),
              TextFormField(
                controller: _nameController,
                enabled: !_isSystemLocked,
                textCapitalization: TextCapitalization.words,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
              ),
              const SizedBox(height: AppSpacing.section),

              const AppFieldLabel('TYPE'),
              Row(
                children: [
                  _typeButton('expense', 'EXPENSE', AppButtonVariant.expense),
                  const SizedBox(width: AppSpacing.s8),
                  _typeButton('income', 'INCOME', AppButtonVariant.income),
                  const SizedBox(width: AppSpacing.s8),
                  _typeButton('both', 'BOTH', AppButtonVariant.primary),
                ],
              ),
              const SizedBox(height: AppSpacing.section),

              const AppFieldLabel('COLOR'),
              AppColorPicker(
                selected: _color,
                onChanged: (hex) => setState(() => _color = hex),
              ),
              const SizedBox(height: AppSpacing.s24),

              AppButton(
                label: widget.isEditing ? 'SAVE CHANGES' : 'SAVE CATEGORY',
                isFullWidth: true,
                isLoading: _saving,
                onPressed: _saving ? null : _submit,
              ),
              const SizedBox(height: AppSpacing.s12),
              AppButton(
                label: 'CANCEL',
                variant: AppButtonVariant.secondary,
                isFullWidth: true,
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeButton(String value, String label, AppButtonVariant variant) {
    final selected = _type == value;
    return Expanded(
      child: AppButton(
        label: label,
        isFullWidth: true,
        variant: selected ? variant : AppButtonVariant.surface,
        pressed: selected,
        onPressed: _isSystemLocked ? null : () => setState(() => _type = value),
      ),
    );
  }
}
