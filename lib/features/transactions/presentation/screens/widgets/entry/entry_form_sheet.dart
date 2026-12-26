import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/amount_editing_controller.dart';
import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_confirm_dialog.dart';
import 'package:coinsole/core/widgets/app_numpad.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/core/widgets/app_segmented_filter.dart';
import 'package:coinsole/core/widgets/app_snack_bar.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/domain/system_category.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/capture_screen.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/scan_button.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/entry/amount_editor.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/entry/description_editor.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/entry/entry_choice_chip.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/entry/ledger_row.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';

enum _Editing { none, amount, description, fee }

enum _Result { saved, scan }

/// Sheet `New entry` (mode entri `Form`): transaksi baru lewat ketukan.
class EntryFormSheet extends ConsumerStatefulWidget {
  const EntryFormSheet({super.key, required this.initialDate});

  final DateTime initialDate;

  /// Geser-tutup dimatikan agar isian tidak hilang tanpa konfirmasi.
  static Future<void> show(
    BuildContext context, {
    required DateTime initialDate,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await showAppBottomSheet<_Result>(
      context: context,
      enableDrag: false,
      builder: (_) => EntryFormSheet(initialDate: initialDate),
    );
    if (result == _Result.saved) {
      messenger.showAppSnackBar('Transaction saved');
    }
    if (result == _Result.scan && context.mounted) {
      unawaited(
        context.push(
          AppRoutes.capture,
          extra: CaptureArgs(startDate: initialDate, startScan: true),
        ),
      );
    }
  }

  @override
  ConsumerState<EntryFormSheet> createState() => _EntryFormSheetState();
}

class _EntryFormSheetState extends ConsumerState<EntryFormSheet> {
  final _amountController = AmountEditingController();
  final _feeController = AmountEditingController();
  final _descriptionController = TextEditingController();
  final _feeKey = GlobalKey();

  String _type = 'expense';
  late DateTime _date = widget.initialDate;
  int? _categoryId;

  /// Null = belum dipilih sendiri, jadi mengikuti rekening terakhir dipakai.
  int? _accountId;
  int? _toAccountId;
  _Editing _editing = _Editing.amount;
  String? _error;
  int _savedCount = 0;
  bool _saving = false;

  bool get _isTransfer => _type == 'transfer';

  bool get _dirty =>
      _amountController.amount > 0 ||
      _feeController.amount > 0 ||
      _descriptionController.text.trim().isNotEmpty ||
      _categoryId != null;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_onInput);
    _feeController.addListener(_onInput);
    _descriptionController.addListener(_onInput);
  }

  void _onInput() => setState(() => _error = null);

  @override
  void dispose() {
    _amountController.dispose();
    _feeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<AccountModel> _activeAccounts() => [
    for (final a
        in ref.read(accountsProvider).valueOrNull ?? const <AccountModel>[])
      if (!a.isArchived) a,
  ];

  int? _fromId(List<AccountModel> active) {
    final id =
        _accountId ?? ref.read(lastUsedAccountIdProvider(false)).valueOrNull;
    return active.any((a) => a.id == id) ? id : null;
  }

  void _change(VoidCallback update) => setState(() {
    update();
    _error = null;
  });

  void _setEditing(_Editing mode) {
    _change(() => _editing = mode);
    if (mode != _Editing.fee) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _feeKey.currentContext;
      if (context == null) return;
      Scrollable.ensureVisible(context, duration: Duration.zero);
    });
  }

  void _chooseType(String next) {
    HapticFeedback.lightImpact();
    if (next == _type) return;
    _change(() {
      _type = next;
      _categoryId = null;
      if (_editing == _Editing.fee) _editing = _Editing.none;
    });
  }

  Future<void> _pickDate() async {
    HapticFeedback.lightImpact();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: RangeFilter.entryDateMin,
      lastDate: RangeFilter.entryDateMax,
    );
    if (picked != null && mounted) _change(() => _date = picked);
  }

  String? _validate(List<AccountModel> active, int? fromId) {
    if (_amountController.amount <= 0) return 'Enter a valid amount';
    if (_isTransfer) {
      return fromId == null || _toAccountId == null
          ? 'Please select both accounts first'
          : null;
    }
    if (_categoryId == null) return 'Please select a category first';
    if (active.isNotEmpty && fromId == null) {
      return 'Please select an account first';
    }
    return null;
  }

  Future<void> _submit({required bool addMore}) async {
    if (_saving) return;
    final active = _activeAccounts();
    final fromId = _fromId(active);
    final problem = _validate(active, fromId);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      // Dikunci sebelum simpan: "terakhir dipakai" bisa berubah sesudahnya.
      _accountId = fromId;
    });

    final description = _descriptionController.text.trim();
    final note = description.isEmpty ? null : description;
    final date = DateFormat('yyyy-MM-dd').format(_date);
    final controller = ref.read(transactionsControllerProvider.notifier);
    final ok = _isTransfer
        ? await controller.createTransfer(
            transactionDate: date,
            amount: _amountController.amount,
            fromAccountId: fromId,
            toAccountId: _toAccountId,
            fee: _feeController.amount,
            description: note,
          )
        : await controller.create(
            transactionDate: date,
            transactionType: _type,
            amount: _amountController.amount,
            categoryId: _categoryId,
            accountId: fromId,
            description: note,
          );
    if (!mounted) return;

    if (!ok) {
      final error = ref.read(transactionsControllerProvider).error;
      setState(() {
        _saving = false;
        _error = error is Failure
            ? error.message
            : 'Failed to save transaction';
      });
      return;
    }
    if (!addMore) {
      Navigator.of(context).pop(_Result.saved);
      return;
    }
    _amountController.clear();
    _feeController.clear();
    _descriptionController.clear();
    setState(() {
      _saving = false;
      _categoryId = null;
      _editing = _Editing.amount;
      _savedCount++;
    });
  }

  void _scan() {
    if (_dirty) {
      _confirmClose(_Result.scan);
    } else if (!_saving) {
      Navigator.of(context).pop(_Result.scan);
    }
  }

  Future<void> _confirmClose([_Result? result]) async {
    if (_saving) return;
    final navigator = Navigator.of(context);
    final ok = await showAppConfirm(
      context,
      title: 'Close without saving?',
      message: 'This entry has not been saved.',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
      confirmVariant: AppButtonVariant.danger,
    );
    if (ok && mounted) navigator.pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsProvider);
    final categories =
        ref.watch(categoriesProvider).valueOrNull ?? const <CategoryModel>[];
    ref.watch(lastUsedAccountIdProvider(false));
    // Menahan controller autoDispose tetap hidup selama menyimpan.
    ref.watch(transactionsControllerProvider);
    final active = _activeAccounts();
    final fromId = _fromId(active);

    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmClose();
      },
      child: AppBottomSheetFrame(
        docked: true,
        title: 'New entry',
        trailing: ScanButton(
          alignment: Alignment.centerRight,
          onPressed: _scan,
        ),
        maxHeightFactor: 0.92,
        child: SizedBox(
          height: double.infinity,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    0,
                    AppSpacing.s16,
                    AppSpacing.s16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _typeFilter(active),
                      _hero(),
                      const SizedBox(height: AppSpacing.s16),
                      ..._choices(active, fromId, categories),
                      _rows(),
                    ],
                  ),
                ),
              ),
              _status(),
              _dock(accountsAsync.hasValue),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeFilter(List<AccountModel> active) => AppSegmentedFilter<String>(
    segments: [
      const AppSegment(value: 'expense', label: 'Expense'),
      const AppSegment(value: 'income', label: 'Income'),
      if (active.length >= 2)
        const AppSegment(value: 'transfer', label: 'Transfer'),
    ],
    selected: _type,
    onChanged: _chooseType,
  );

  Widget _hero() {
    final sign = _isTransfer ? '→' : (_type == 'income' ? '+' : '−');
    final amount = _amountController.text.isEmpty
        ? '0'
        : _amountController.text;
    final description = _descriptionController.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s16),
        if (_editing == _Editing.amount)
          AmountEditor(
            key: const ValueKey('amount-editor'),
            prefix: '$sign Rp ',
            controller: _amountController,
            style: AppTextStyles.numericXl,
          )
        else
          AppPressable(
            key: const ValueKey('hero-amount'),
            onTap: () => _setEditing(_Editing.amount),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$sign Rp $amount',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.numericXl,
                ),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.s8),
        if (_editing == _Editing.description)
          DescriptionEditor(
            key: const ValueKey('description-editor'),
            controller: _descriptionController,
            onDone: () => _setEditing(_Editing.none),
          )
        else
          AppPressable(
            key: const ValueKey('hero-description'),
            onTap: () => _setEditing(_Editing.description),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              child: Text(
                description.isEmpty ? 'Add description...' : description,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: description.isEmpty
                    ? AppTextStyles.bodySecondary.copyWith(
                        color: AppColors.textMuted,
                      )
                    : AppTextStyles.bodyPrimary.copyWith(
                        color: AppColors.textSecondary,
                      ),
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _choices(
    List<AccountModel> active,
    int? fromId,
    List<CategoryModel> categories,
  ) {
    Widget accountGroup(
      String label,
      String keyPrefix,
      int? selectedId,
      ValueChanged<int> onPick, {
      int? excluding,
    }) => _ChipGroup(
      label: label,
      children: [
        for (final a in active)
          if (a.id != excluding)
            EntryChoiceChip(
              key: ValueKey('$keyPrefix-chip-${a.id}'),
              label: a.name,
              color: AppColors.fromHex(a.color),
              selected: a.id == selectedId,
              onTap: () => onPick(a.id),
            ),
      ],
    );

    void pickFrom(int id) => _change(() {
      _accountId = id;
      if (_toAccountId == id) _toAccountId = null;
    });

    if (_isTransfer) {
      return [
        accountGroup('FROM', 'from', fromId, pickFrom),
        accountGroup(
          'TO',
          'to',
          _toAccountId,
          (id) => _change(() => _toAccountId = id),
          excluding: fromId,
        ),
      ];
    }
    return [
      if (active.isNotEmpty)
        accountGroup('ACCOUNT', 'account', fromId, pickFrom),
      _ChipGroup(
        label: 'CATEGORY',
        children: [
          for (final c in categories)
            if (!c.isArchived &&
                (c.type == _type || c.type == 'both') &&
                !isSystemCategory(c))
              EntryChoiceChip(
                key: ValueKey('category-chip-${c.id}'),
                label: c.name,
                color: AppColors.fromHex(c.color),
                selected: c.id == _categoryId,
                onTap: () => _change(() => _categoryId = c.id),
              ),
        ],
      ),
    ];
  }

  Widget _rows() => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSizing.radiusCard),
    ),
    child: Column(
      children: [
        if (_isTransfer) ...[
          if (_editing == _Editing.fee)
            KeyedSubtree(
              key: _feeKey,
              child: AmountEditor(
                key: const ValueKey('fee-editor'),
                prefix: 'Rp ',
                label: 'Admin fee',
                controller: _feeController,
                style: AppTextStyles.bodyPrimary,
              ),
            )
          else
            LedgerRow(
              rowKey: 'row-fee',
              label: 'Admin fee',
              onTap: () => _setEditing(_Editing.fee),
              value: Text(
                _feeController.amount > 0 ? 'Rp ${_feeController.text}' : '—',
                style: AppTextStyles.bodyPrimary,
              ),
            ),
          const Divider(
            height: 1,
            thickness: 1,
            indent: AppSpacing.s16,
            endIndent: AppSpacing.s16,
            color: AppColors.surfaceVariant,
          ),
        ],
        LedgerRow(
          rowKey: 'row-date',
          label: 'Date',
          onTap: _pickDate,
          trailingIcon: Pixel.calendar,
          value: Text(
            DateFormat('d MMM yyyy').format(_date),
            style: AppTextStyles.bodyPrimary,
          ),
        ),
      ],
    ),
  );

  /// Galat dan hitungan tersimpan; di dalam sheet karena snackbar tertutup.
  Widget _status() {
    final error = _error;
    if (error == null && _savedCount == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s8,
      ),
      child: Semantics(
        liveRegion: true,
        child: Text(
          error ?? '$_savedCount saved',
          textAlign: TextAlign.center,
          style: AppTextStyles.meta.copyWith(
            color: error == null ? AppColors.income : AppColors.expense,
          ),
        ),
      ),
    );
  }

  Widget _dock(bool ready) {
    if (_editing == _Editing.amount || _editing == _Editing.fee) {
      return AppNumpad(
        key: ValueKey('dock-numpad-${_editing.name}-$_savedCount'),
        controller: _editing == _Editing.amount
            ? _amountController
            : _feeController,
        replaceOnFirstDigit: true,
        onDone: () => _setEditing(_Editing.none),
      );
    }
    final enabled = ready && !_saving;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s12,
        AppSpacing.s16,
        AppSpacing.s16,
      ),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.surfaceVariant)),
      ),
      child: _editing == _Editing.description
          ? AppButton(
              key: const ValueKey('dock-done'),
              label: 'Done',
              uppercase: false,
              isFullWidth: true,
              onPressed: () => _setEditing(_Editing.none),
            )
          : Row(
              children: [
                Expanded(
                  child: AppButton(
                    key: const ValueKey('dock-save-more'),
                    label: 'Save & add more',
                    variant: AppButtonVariant.accent,
                    uppercase: false,
                    isFullWidth: true,
                    onPressed: enabled ? () => _submit(addMore: true) : null,
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: AppButton(
                    key: const ValueKey('dock-save'),
                    label: 'Save',
                    uppercase: false,
                    isFullWidth: true,
                    isLoading: _saving,
                    onPressed: enabled ? () => _submit(addMore: false) : null,
                  ),
                ),
              ],
            ),
    );
  }
}

class _ChipGroup extends StatelessWidget {
  const _ChipGroup({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.micro.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.s8),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: children,
          ),
        ],
      ),
    );
  }
}
