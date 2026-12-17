import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/widgets/pixel_bottom_sheet.dart';
import 'package:coinsole/core/widgets/pixel_button.dart';
import 'package:coinsole/core/widgets/pixel_color_picker.dart';
import 'package:coinsole/core/widgets/pixel_field_label.dart';
import 'package:coinsole/core/widgets/pixel_snack_bar.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/presentation/controllers/category_controller.dart';

class CategoryFormSheet extends ConsumerStatefulWidget {
  const CategoryFormSheet({super.key, this.existing});

  final CategoryModel? existing;

  bool get isEditing => existing != null;

  static Future<bool?> show(BuildContext context, {CategoryModel? existing}) {
    return showPixelBottomSheet<bool>(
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
    _color = existing?.color ?? pixelColorPalette.first;
    _nameController.text = existing?.name ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(categoryControllerProvider);
    final name = _nameController.text.trim();
    try {
      final existing = widget.existing;
      if (existing != null) {
        await controller.update(
          id: existing.id,
          name: name,
          color: _color,
          type: _type,
        );
      } else {
        await controller.create(name: name, color: _color, type: _type);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      final message = e is Failure ? e.message : 'Failed to save category';
      messenger.showPixelSnackBar(message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PixelBottomSheetFrame(
      title: widget.isEditing ? 'EDIT CATEGORY' : 'NEW CATEGORY',
      child: SingleChildScrollView(
        padding: AppSpacing.form,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PixelFieldLabel('NAME'),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
              ),
              const SizedBox(height: AppSpacing.section),

              const PixelFieldLabel('TYPE'),
              Row(
                children: [
                  _typeButton('expense', 'EXPENSE', PixelButtonVariant.expense),
                  const SizedBox(width: AppSpacing.s8),
                  _typeButton('income', 'INCOME', PixelButtonVariant.income),
                  const SizedBox(width: AppSpacing.s8),
                  _typeButton('both', 'BOTH', PixelButtonVariant.primary),
                ],
              ),
              const SizedBox(height: AppSpacing.section),

              const PixelFieldLabel('COLOR'),
              PixelColorPicker(
                selected: _color,
                onChanged: (hex) => setState(() => _color = hex),
              ),
              const SizedBox(height: AppSpacing.s24),

              PixelButton(
                label: widget.isEditing ? 'SAVE CHANGES' : 'SAVE CATEGORY',
                isFullWidth: true,
                isLoading: _saving,
                onPressed: _saving ? null : _submit,
              ),
              const SizedBox(height: AppSpacing.s12),
              PixelButton(
                label: 'CANCEL',
                variant: PixelButtonVariant.secondary,
                isFullWidth: true,
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeButton(String value, String label, PixelButtonVariant variant) {
    final selected = _type == value;
    return Expanded(
      child: PixelButton(
        label: label,
        isFullWidth: true,
        variant: selected ? variant : PixelButtonVariant.surface,
        pressed: selected,
        onPressed: () => setState(() => _type = value),
      ),
    );
  }
}
