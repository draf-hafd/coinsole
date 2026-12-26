import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_color_picker.dart';
import 'package:coinsole/core/widgets/app_field_label.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/core/widgets/app_snack_bar.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/domain/system_category.dart';
import 'package:coinsole/features/categories/presentation/controllers/category_controller.dart';

/// Hasil sheet kategori: `saved` bila tersimpan, `deleted` bila pengguna
/// menekan tombol hapus di header (layar pemanggil menjalankan konfirmasi).
enum CategoryFormResult { saved, deleted }

class CategoryFormSheet extends ConsumerStatefulWidget {
  const CategoryFormSheet({super.key, this.existing});

  final CategoryModel? existing;

  bool get isEditing => existing != null;

  static Future<CategoryFormResult?> show(
    BuildContext context, {
    CategoryModel? existing,
  }) {
    return showAppBottomSheet<CategoryFormResult>(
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
      Navigator.of(context).pop(CategoryFormResult.saved);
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
      docked: true,
      title: widget.isEditing ? 'Edit category' : 'New category',
      trailing: widget.isEditing && !_isSystemLocked
          ? AppSheetDeleteAction(
              onPressed: _saving
                  ? null
                  : () =>
                        Navigator.of(context).pop(CategoryFormResult.deleted),
            )
          : null,
      child: Form(
        key: _formKey,
        child: AppSheetFormBody(
          cta: AppButton(
            label: widget.isEditing ? 'Save changes' : 'Save category',
            uppercase: false,
            isFullWidth: true,
            isLoading: _saving,
            onPressed: _saving ? null : _submit,
          ),
          children: [
            const AppFieldLabel('NAME'),
            TextFormField(
              controller: _nameController,
              autofocus: !widget.isEditing,
              enabled: !_isSystemLocked,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'e.g. Snacks, Gym...',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: AppSpacing.section),
            const AppFieldLabel('TYPE'),
            Row(
              children: [
                _typeSegment(
                  'expense',
                  'Expense',
                  AppColors.expense,
                  AppColors.dangerBg,
                ),
                _typeSegment(
                  'income',
                  'Income',
                  AppColors.income,
                  AppColors.incomeLow,
                ),
                _typeSegment(
                  'both',
                  'Both',
                  AppColors.primary,
                  AppColors.goldBadge,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.section),
            const AppFieldLabel('COLOR'),
            AppColorPicker(
              selected: _color,
              swatchSize: 30,
              onChanged: (hex) => setState(() => _color = hex),
            ),
          ],
        ),
      ),
    );
  }

  /// Satu dari tiga pilihan jenis; yang aktif diberi border dan latar warna
  /// jenisnya.
  Widget _typeSegment(
    String value,
    String label,
    Color accent,
    Color tint,
  ) {
    final selected = _type == value;
    final locked = _isSystemLocked;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: AppPressable(
          onTap: locked ? null : () => setState(() => _type = value),
          child: Container(
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? tint : AppColors.surface,
              border: Border.all(
                color: selected ? accent : AppColors.border,
              ),
              borderRadius: BorderRadius.circular(AppSizing.radiusCard),
            ),
            child: Text(
              label,
              style: AppTextStyles.bodyPrimary.copyWith(
                color: selected
                    ? accent
                    : (locked ? AppColors.textMuted : AppColors.textSecondary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
