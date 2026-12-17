import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/amount_editing_controller.dart';
import 'package:coinsole/core/widgets/app_amount_field.dart';
import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_color_picker.dart';
import 'package:coinsole/core/widgets/app_field_label.dart';
import 'package:coinsole/core/widgets/app_snack_bar.dart';
import 'package:coinsole/core/widgets/app_toggle.dart';
import 'package:coinsole/features/accounts/domain/models/account_brand_colors.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/accounts/presentation/controllers/account_controller.dart';

/// Hasil sheet account: `saved` bila tersimpan, `deleted` bila pengguna menekan
/// tombol hapus di header (layar pemanggil menjalankan alur arsip/hapus).
enum AccountFormResult { saved, deleted }

class AccountFormSheet extends ConsumerStatefulWidget {
  const AccountFormSheet({super.key, this.existing});

  final AccountModel? existing;

  bool get isEditing => existing != null;

  static Future<AccountFormResult?> show(
    BuildContext context, {
    AccountModel? existing,
  }) {
    return showAppBottomSheet<AccountFormResult>(
      context: context,
      builder: (_) => AccountFormSheet(existing: existing),
    );
  }

  @override
  ConsumerState<AccountFormSheet> createState() => _AccountFormSheetState();
}

class _AccountFormSheetState extends ConsumerState<AccountFormSheet> {
  static const _palette = [...accountBrandPalette, ...appColorPalette];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late final AmountEditingController _openingController;

  late String _color;
  late bool _colorPicked;
  late bool _isSavings;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController.text = existing?.name ?? '';
    _color = existing?.color ?? appColorPalette.first;
    _colorPicked = existing != null;
    _isSavings = existing?.isSavings ?? false;
    _openingController = AmountEditingController(
      amount: existing?.openingBalance ?? 0,
    );
  }

  void _onNameChanged(String name) {
    if (_colorPicked) return;
    setState(() => _color = brandColorFor(name) ?? appColorPalette.first);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _openingController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(accountControllerProvider);
    final name = _nameController.text.trim();
    final opening = _openingController.amount;
    try {
      final existing = widget.existing;
      if (existing != null) {
        await controller.update(
          id: existing.id,
          name: name,
          color: _color,
          openingBalance: opening,
          isSavings: _isSavings,
        );
      } else {
        await controller.create(
          name: name,
          color: _color,
          openingBalance: opening,
          isSavings: _isSavings,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(AccountFormResult.saved);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      final message = e is Failure ? e.message : 'Failed to save account';
      messenger.showAppSnackBar(message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheetFrame(
      docked: true,
      title: widget.isEditing ? 'Edit account' : 'New account',
      trailing: widget.isEditing
          ? AppSheetDeleteAction(
              onPressed: _saving
                  ? null
                  : () => Navigator.of(context).pop(AccountFormResult.deleted),
            )
          : null,
      child: Form(
        key: _formKey,
        child: AppSheetFormBody(
          cta: AppButton(
            label: widget.isEditing ? 'Save changes' : 'Save account',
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
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'e.g. SeaBank, OVO...'),
              onChanged: _onNameChanged,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: AppSpacing.section),
            const AppFieldLabel('OPENING BALANCE'),
            AppAmountField(
              controller: _openingController,
              allowNegative: true,
            ),
            const SizedBox(height: AppSpacing.section),
            Row(
              children: [
                const Expanded(child: AppFieldLabel('COLOR')),
                if (!widget.isEditing)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                    child: Text(
                      'auto-matched from name',
                      style: AppTextStyles.meta.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
              ],
            ),
            AppColorPicker(
              palette: _palette,
              selected: _color,
              swatchSize: 30,
              onChanged: (hex) => setState(() {
                _color = hex;
                _colorPicked = true;
              }),
            ),
            const SizedBox(height: AppSpacing.section),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s8,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizing.radiusCard),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Savings account',
                          style: AppTextStyles.bodyPrimary,
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          'Excluded from daily allowance',
                          style: AppTextStyles.meta.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppToggle(
                    value: _isSavings,
                    onChanged: (value) => setState(() => _isSavings = value),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
