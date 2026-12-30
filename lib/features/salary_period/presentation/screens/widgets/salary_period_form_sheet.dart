import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/amount_editing_controller.dart';
import 'package:coinsole/core/utils/today_provider.dart';
import 'package:coinsole/core/widgets/app_amount_field.dart';
import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_field_label.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/core/widgets/app_snack_bar.dart';
import 'package:coinsole/features/salary_period/domain/active_period.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/controllers/salary_period_controller.dart';
import 'package:pixelarticons/pixel.dart';

/// Hasil sheet periode: `saved` bila tersimpan, `deleted` bila pengguna
/// menekan tombol hapus di header (layar pemanggil menjalankan konfirmasi).
enum SalaryPeriodFormResult { saved, deleted }

class SalaryPeriodFormSheet extends ConsumerStatefulWidget {
  const SalaryPeriodFormSheet({super.key, this.existing});

  final SalaryPeriodModel? existing;

  bool get isEditing => existing != null;

  static Future<SalaryPeriodFormResult?> show(
    BuildContext context, {
    SalaryPeriodModel? existing,
  }) {
    return showAppBottomSheet<SalaryPeriodFormResult>(
      context: context,
      builder: (_) => SalaryPeriodFormSheet(existing: existing),
    );
  }

  @override
  ConsumerState<SalaryPeriodFormSheet> createState() =>
      _SalaryPeriodFormSheetState();
}

class _SalaryPeriodFormSheetState extends ConsumerState<SalaryPeriodFormSheet> {
  final _dateFormat = DateFormat('yyyy-MM-dd');
  final _displayFormat = DateFormat('d MMM yyyy');
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late final AmountEditingController _amountController;

  late DateTime _start;
  late DateTime _end;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final today = _todayFloor();
    _start = existing != null ? DateTime.parse(existing.startDate) : today;
    _end = existing != null ? DateTime.parse(existing.endDate) : today;
    _nameController.text = existing?.name ?? '';
    _amountController = AmountEditingController(amount: existing?.salaryAmount);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  DateTime _todayFloor() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _start : _end,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
        if (_end.isBefore(_start)) _end = _start;
      } else {
        _end = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_end.isBefore(_start)) {
      ScaffoldMessenger.of(
        context,
      ).showAppSnackBar('End date must be after start date');
      return;
    }
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(salaryPeriodControllerProvider);
    final name = _nameController.text.trim();
    final startDate = _dateFormat.format(_start);
    final endDate = _dateFormat.format(_end);
    final salaryAmount = _amountController.amountOrNull;
    try {
      final existing = widget.existing;
      if (existing != null) {
        await controller.update(
          id: existing.id,
          name: name,
          startDate: startDate,
          endDate: endDate,
          salaryAmount: salaryAmount,
        );
      } else {
        await controller.create(
          name: name,
          startDate: startDate,
          endDate: endDate,
          salaryAmount: salaryAmount,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(SalaryPeriodFormResult.saved);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      final message = e is Failure ? e.message : 'Failed to save period';
      messenger.showAppSnackBar(message, isError: true);
    }
  }

  /// Jumlah hari rentang yang sedang dipilih, plus ` · active` (emas) bila
  /// rentang memuat hari ini.
  Widget _daysLabel() {
    final range = SalaryPeriodModel(
      id: 0,
      name: '',
      startDate: _dateFormat.format(_start),
      endDate: _dateFormat.format(_end),
    );
    final days = periodLengthDays(range);
    final active = periodCovers(range, ref.watch(todayProvider));
    final base = AppTextStyles.meta.copyWith(color: AppColors.textMuted);
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: days == 1 ? '1 day' : '$days days'),
          if (active)
            TextSpan(
              text: ' · active',
              style: base.copyWith(color: AppColors.primary),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheetFrame(
      docked: true,
      title: widget.isEditing ? 'Edit salary period' : 'New salary period',
      trailing: widget.isEditing
          ? AppSheetDeleteAction(
              onPressed: _saving
                  ? null
                  : () => Navigator.of(
                      context,
                    ).pop(SalaryPeriodFormResult.deleted),
            )
          : null,
      child: Form(
        key: _formKey,
        child: AppSheetFormBody(
          cta: AppButton(
            label: widget.isEditing ? 'Save changes' : 'Save period',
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
              decoration: const InputDecoration(
                hintText: 'e.g. January 2027',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: AppSpacing.section),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AppFieldLabel('START DATE'),
                      _DateField(
                        value: _displayFormat.format(_start),
                        onTap: () => _pickDate(isStart: true),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AppFieldLabel('END DATE'),
                      _DateField(
                        value: _displayFormat.format(_end),
                        onTap: () => _pickDate(isStart: false),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.section),
            Row(
              children: [
                const Expanded(child: AppFieldLabel('SALARY AMOUNT (OPTIONAL)')),
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                  child: _daysLabel(),
                ),
              ],
            ),
            AppAmountField(controller: _amountController),
          ],
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: InputDecorator(
        decoration: const InputDecoration(
          suffixIcon: Icon(Pixel.calendar, size: 18),
        ),
        child: Text(value),
      ),
    );
  }
}
