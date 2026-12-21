import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/amount_editing_controller.dart';
import 'package:coinsole/core/utils/readable_on.dart';
import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_confirm_dialog.dart';
import 'package:coinsole/core/widgets/app_numpad.dart';
import 'package:coinsole/core/widgets/app_snack_bar.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/domain/system_category.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_picker_list.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_popover.dart';
import 'package:coinsole/features/transactions/presentation/states/transaction_state.dart';

enum TransactionFormResult { saved, deleted }

enum _Editing { none, amount, description, fee }

const _noAccountId = -1;
const _dimmed = 0.45;
const _headerHeight = 68.0;

class TransactionFormSheet extends ConsumerStatefulWidget {
  const TransactionFormSheet({super.key, required this.existing});

  final TransactionModel existing;

  static Future<TransactionFormResult?> show(
    BuildContext context, {
    required TransactionModel existing,
  }) {
    return showAppBottomSheet<TransactionFormResult>(
      context: context,
      builder: (_) => TransactionFormSheet(existing: existing),
    );
  }

  @override
  ConsumerState<TransactionFormSheet> createState() =>
      _TransactionFormSheetState();
}

class _TransactionFormSheetState extends ConsumerState<TransactionFormSheet> {
  final _dateFormat = DateFormat('yyyy-MM-dd');
  final _shownDate = DateFormat('d MMM yyyy');

  late final AmountEditingController _amountController;
  late final AmountEditingController _feeController;
  late final TextEditingController _descriptionController;

  late String _type;
  late DateTime _date;
  int? _categoryId;
  int? _accountId;
  int? _toAccountId;
  late final bool _allowNoAccount;
  _Editing _editing = _Editing.none;
  final _feeKey = GlobalKey();
  final _typeLink = LayerLink();
  bool _typeOpen = false;

  TransactionModel get _existing => widget.existing;
  bool get _isTransfer => _type == 'transfer';

  @override
  void initState() {
    super.initState();
    final existing = _existing;
    _type = existing.transactionType;
    _date = DateTime.tryParse(existing.transactionDate) ?? _todayFloor();
    _categoryId = existing.categoryId;
    _accountId = existing.accountId;
    _toAccountId = existing.toAccountId;
    _allowNoAccount = !existing.isTransfer && existing.accountId == null;
    _amountController = AmountEditingController(amount: existing.amount);
    _feeController = AmountEditingController(amount: existing.feeAmount ?? 0);
    _descriptionController = TextEditingController(
      text: existing.description ?? '',
    );
  }

  DateTime _todayFloor() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _feeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<AccountModel> _accountOptions(List<AccountModel> all) {
    final keep = {_existing.accountId, _existing.toAccountId};
    return all.where((a) => !a.isArchived || keep.contains(a.id)).toList();
  }

  bool get _accountRequired {
    final all =
        ref.read(accountsProvider).valueOrNull ?? const <AccountModel>[];
    return _accountOptions(all).isNotEmpty && !_allowNoAccount;
  }

  void _setEditing(_Editing mode) {
    setState(() => _editing = mode);
    if (mode != _Editing.fee) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _feeKey.currentContext;
      if (context == null) return;
      Scrollable.ensureVisible(context, duration: Duration.zero);
    });
  }

  Future<int?> _pickFromList(
    String title,
    List<CapturePickerItem> items,
    int? selectedId,
  ) {
    return showAppBottomSheet<int>(
      context: context,
      builder: (ctx) => AppBottomSheetFrame(
        docked: true,
        title: title,
        child: CapturePickerList(
          items: items,
          selectedId: selectedId,
          onPick: (id) => Navigator.of(ctx).pop(id),
        ),
      ),
    );
  }

  void _chooseType(String next) {
    setState(() => _typeOpen = false);
    if (next == _type) return;
    setState(() {
      _type = next;
      _categoryId = null;
    });
  }

  Widget _typeSwatch(String type) => Container(
    width: 8,
    height: 8,
    color: type == 'income' ? AppColors.income : AppColors.expense,
  );

  Widget _typeLabel(String type) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _typeSwatch(type),
      const SizedBox(width: 8),
      Text(
        type == 'income' ? 'Income' : 'Expense',
        style: AppTextStyles.bodyPrimary,
      ),
    ],
  );

  Widget _typeMenu() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final type in const ['expense', 'income'])
          InkWell(
            key: ValueKey('type-option-$type'),
            onTap: () => _chooseType(type),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              color: type == _type ? AppColors.surfaceVariant : null,
              alignment: Alignment.centerLeft,
              child: _typeLabel(type),
            ),
          ),
      ],
    );
  }

  List<CapturePickerItem> _accountItems(
    List<AccountModel> accounts, {
    int? excluding,
    bool withNone = false,
  }) {
    return [
      if (withNone)
        const CapturePickerItem(id: _noAccountId, label: 'No account'),
      for (final a in accounts)
        if (a.id != excluding)
          CapturePickerItem(
            id: a.id,
            label: a.name,
            color: AppColors.fromHex(a.color),
          ),
    ];
  }

  Future<void> _pickAccount({required bool destination}) async {
    final all =
        ref.read(accountsProvider).valueOrNull ?? const <AccountModel>[];
    final options = _accountOptions(all);
    final current = destination ? _toAccountId : _accountId;
    final id = await _pickFromList(
      _isTransfer ? (destination ? 'To' : 'From') : 'Account',
      _accountItems(
        options,
        excluding: destination ? _accountId : null,
        withNone: !_isTransfer && _allowNoAccount,
      ),
      current ?? (!_isTransfer && _allowNoAccount ? _noAccountId : null),
    );
    if (id == null || !mounted) return;
    setState(() {
      if (destination) {
        _toAccountId = id;
      } else {
        _accountId = id == _noAccountId ? null : id;
        if (_toAccountId == id) _toAccountId = null;
      }
    });
  }

  Future<void> _pickCategory() async {
    final all =
        ref.read(categoriesProvider).valueOrNull ?? const <CategoryModel>[];
    final items = [
      for (final c in all)
        if (!c.isArchived &&
            (c.type == _type || c.type == 'both') &&
            !isSystemCategory(c))
          CapturePickerItem(
            id: c.id,
            label: c.name,
            color: AppColors.fromHex(c.color),
          ),
    ];
    final id = await _pickFromList('Category', items, _categoryId);
    if (id == null || !mounted) return;
    setState(() => _categoryId = id);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: RangeFilter.entryDateMin,
      lastDate: RangeFilter.entryDateMax,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    final amount = _amountController.amount;
    if (amount <= 0) {
      _showSnack('Enter a valid amount', isError: true);
      return;
    }
    final description = _descriptionController.text.trim();
    final note = description.isEmpty ? null : description;
    final date = _dateFormat.format(_date);
    final controller = ref.read(transactionsControllerProvider.notifier);

    final bool ok;
    if (_isTransfer) {
      if (_accountId == null || _toAccountId == null) {
        _showSnack('Please select both accounts first', isError: true);
        return;
      }
      ok = await controller.editTransfer(
        id: _existing.id,
        transactionDate: date,
        amount: amount,
        fromAccountId: _accountId,
        toAccountId: _toAccountId,
        fee: _feeController.amount,
        description: note,
      );
    } else {
      if (_categoryId == null) {
        _showSnack('Please select a category first', isError: true);
        return;
      }
      if (_accountRequired && _accountId == null) {
        _showSnack('Please select an account first', isError: true);
        return;
      }
      ok = await controller.edit(
        id: _existing.id,
        transactionDate: date,
        transactionType: _type,
        amount: amount,
        categoryId: _categoryId,
        accountId: _accountId,
        description: note,
      );
    }

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(TransactionFormResult.saved);
    } else {
      _showSnack(_failureMessage('Failed to save transaction'), isError: true);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showAppConfirm(
      context,
      title: 'Delete transaction?',
      message: 'This action cannot be undone.',
      confirmLabel: 'Delete',
      confirmVariant: AppButtonVariant.danger,
      icon: Pixel.trash,
    );
    if (!confirmed || !mounted) return;
    final ok = await ref
        .read(transactionsControllerProvider.notifier)
        .delete(_existing.id);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(TransactionFormResult.deleted);
    } else {
      _showSnack(_failureMessage('Failed to delete'), isError: true);
    }
  }

  String _failureMessage(String fallback) {
    final error = ref.read(transactionsControllerProvider).error;
    return error is Failure ? error.message : fallback;
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showAppSnackBar(message, isError: isError);
  }

  AccountModel? _accountById(List<AccountModel> all, int? id) {
    for (final a in all) {
      if (a.id == id) return a;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final accounts =
        ref.watch(accountsProvider).valueOrNull ?? const <AccountModel>[];
    final categories =
        ref.watch(categoriesProvider).valueOrNull ?? const <CategoryModel>[];
    final isSubmitting = ref.watch(transactionsControllerProvider).isLoading;
    final size = MediaQuery.sizeOf(context);
    final editing = _editing != _Editing.none;

    final account = _accountById(accounts, _accountId);
    final toAccount = _accountById(accounts, _toAccountId);
    CategoryModel? category;
    for (final c in categories) {
      if (c.id == _categoryId) category = c;
    }

    final body = Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _hero(),
                const SizedBox(height: AppSpacing.s24),
                _ledger(
                  account: account,
                  toAccount: toAccount,
                  category: category,
                ),
                const SizedBox(height: AppSpacing.s16),
              ],
            ),
          ),
        ),
        _dock(isSubmitting),
      ],
    );

    return AppBottomSheetFrame(
      docked: true,
      title: _isTransfer ? 'Edit transfer' : 'Edit entry',
      maxHeightFactor: 0.92,
      trailing: AppSheetDeleteAction(onPressed: isSubmitting ? null : _delete),
      child: SizedBox(
        height: editing ? double.infinity : size.height * 0.61 - _headerHeight,
        child: body,
      ),
    );
  }

  Widget _dim({required bool active, required Widget child}) {
    if (_editing == _Editing.none || active) return child;
    return IgnorePointer(
      child: Opacity(opacity: _dimmed, child: child),
    );
  }

  Widget _hero() {
    final sign = _isTransfer ? '→' : (_type == 'income' ? '+' : '−');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s16),
        _dim(
          active: _editing == _Editing.amount,
          child: _editing == _Editing.amount
              ? _AmountEditor(
                  key: const ValueKey('amount-editor'),
                  prefix: '$sign Rp ',
                  controller: _amountController,
                  style: AppTextStyles.numericXl,
                )
              : InkWell(
                  key: const ValueKey('hero-amount'),
                  onTap: () => _setEditing(_Editing.amount),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s8,
                    ),
                    child: ListenableBuilder(
                      listenable: _amountController,
                      builder: (_, _) => FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$sign Rp ${_displayAmount(_amountController)}',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.numericXl,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: AppSpacing.s8),
        _dim(
          active: _editing == _Editing.description,
          child: _editing == _Editing.description
              ? _DescriptionEditor(
                  key: const ValueKey('description-editor'),
                  controller: _descriptionController,
                  onDone: () => _setEditing(_Editing.none),
                )
              : InkWell(
                  key: const ValueKey('hero-description'),
                  onTap: () => _setEditing(_Editing.description),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s8,
                    ),
                    child: ListenableBuilder(
                      listenable: _descriptionController,
                      builder: (_, _) {
                        final text = _descriptionController.text.trim();
                        return Text(
                          text.isEmpty ? 'Add description...' : text,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.isEmpty
                              ? AppTextStyles.bodySecondary.copyWith(
                                  color: AppColors.textMuted,
                                )
                              : AppTextStyles.bodyPrimary.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                        );
                      },
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  String _displayAmount(AmountEditingController c) =>
      c.text.isEmpty ? '0' : c.text;

  Widget _ledger({
    required AccountModel? account,
    required AccountModel? toAccount,
    required CategoryModel? category,
  }) {
    final rows = <Widget>[
      if (_isTransfer) ...[
        _LedgerRow(
          rowKey: 'row-from',
          label: 'From',
          onTap: () => _pickAccount(destination: false),
          value: _chipValue(account?.name, AppColors.fromHex(account?.color)),
        ),
        _LedgerRow(
          rowKey: 'row-to',
          label: '→ To',
          labelColor: AppColors.primary,
          onTap: () => _pickAccount(destination: true),
          value: _chipValue(
            toAccount?.name,
            AppColors.fromHex(toAccount?.color),
          ),
        ),
        _feeRow(),
      ] else ...[
        Column(
          children: [
            CompositedTransformTarget(
              link: _typeLink,
              child: _LedgerRow(
                rowKey: 'row-type',
                label: 'Type',
                onTap: () => setState(() => _typeOpen = true),
                trailingIcon: Pixel.chevrondown,
                iconTurns: _typeOpen ? 0.5 : 0,
                value: _typeLabel(_type),
              ),
            ),
            CapturePopover(
              link: _typeLink,
              open: _typeOpen,
              onClose: () => setState(() => _typeOpen = false),
              width: 160,
              targetAnchor: Alignment.bottomRight,
              followerAnchor: Alignment.topRight,
              offset: const Offset(-AppSpacing.s16, 0),
              child: _typeMenu(),
            ),
          ],
        ),
        _LedgerRow(
          rowKey: 'row-account',
          label: 'Account',
          onTap: () => _pickAccount(destination: false),
          value: account != null
              ? _chipValue(account.name, AppColors.fromHex(account.color))
              : _chipValue(
                  _allowNoAccount ? 'No account' : null,
                  AppColors.textSecondary,
                ),
        ),
        _LedgerRow(
          rowKey: 'row-category',
          label: 'Category',
          onTap: _pickCategory,
          value: _chipValue(
            category?.name,
            AppColors.fromHex(category?.color),
            square: category != null,
          ),
        ),
      ],
      _LedgerRow(
        rowKey: 'row-date',
        label: 'Date',
        onTap: _pickDate,
        trailingIcon: Pixel.calendar,
        value: Text(_shownDate.format(_date), style: AppTextStyles.bodyPrimary),
      ),
    ];

    return _dim(
      active: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizing.radiusCard),
        ),
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: AppSpacing.s16,
                  endIndent: AppSpacing.s16,
                  color: AppColors.surfaceVariant,
                ),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }

  Widget _feeRow() {
    if (_editing == _Editing.fee) {
      return KeyedSubtree(
        key: _feeKey,
        child: _AmountEditor(
          key: const ValueKey('fee-editor'),
          prefix: 'Rp ',
          label: 'Admin fee',
          controller: _feeController,
          style: AppTextStyles.bodyPrimary,
        ),
      );
    }
    return _LedgerRow(
      rowKey: 'row-fee',
      label: 'Admin fee',
      onTap: () => _setEditing(_Editing.fee),
      value: ListenableBuilder(
        listenable: _feeController,
        builder: (_, _) => Text(
          _feeController.amount > 0 ? 'Rp ${_feeController.text}' : '—',
          style: AppTextStyles.bodyPrimary,
        ),
      ),
    );
  }

  Widget _chipValue(String? text, Color color, {bool square = false}) {
    if (text == null) {
      return Text(
        'Select',
        style: AppTextStyles.bodyPrimary.copyWith(color: AppColors.textMuted),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSizing.radiusCard),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (square) ...[
            Container(width: 8, height: 8, color: color),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyPrimary.copyWith(
                color: readableOn(color, AppColors.surface),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dock(bool isSubmitting) {
    final numeric = _editing == _Editing.amount || _editing == _Editing.fee;
    if (numeric) {
      return AppNumpad(
        key: ValueKey('dock-numpad-${_editing.name}'),
        controller: _editing == _Editing.amount
            ? _amountController
            : _feeController,
        replaceOnFirstDigit: true,
        onDone: () => _setEditing(_Editing.none),
      );
    }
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
          : AppButton(
              key: const ValueKey('dock-save'),
              label: 'Save Changes',
              uppercase: false,
              isFullWidth: true,
              isLoading: isSubmitting,
              onPressed: isSubmitting ? null : _submit,
            ),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({
    required this.rowKey,
    required this.label,
    required this.value,
    required this.onTap,
    this.trailingIcon = Pixel.chevronright,
    this.iconTurns = 0,
    this.labelColor = AppColors.textMuted,
  });

  final String rowKey;
  final String label;
  final Widget value;
  final VoidCallback onTap;
  final IconData trailingIcon;
  final double iconTurns;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: ValueKey(rowKey),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizing.touchMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s8,
          ),
          child: Row(
            children: [
              Text(
                label,
                style: AppTextStyles.bodySecondary.copyWith(color: labelColor),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Align(alignment: Alignment.centerRight, child: value),
              ),
              const SizedBox(width: AppSpacing.s8),
              AnimatedRotation(
                key: ValueKey('$rowKey-chevron'),
                turns: iconTurns,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  trailingIcon,
                  size: AppSizing.iconSm,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmountEditor extends StatelessWidget {
  const _AmountEditor({
    super.key,
    required this.prefix,
    required this.controller,
    required this.style,
    this.label,
  });

  final String prefix;
  final String? label;
  final AmountEditingController controller;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final field = Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (_, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$prefix${controller.text.isEmpty ? '0' : controller.text}',
              style: style,
            ),
            const SizedBox(width: 2),
            _BlockCursor(height: (style.fontSize ?? 14) * 1.1),
            if (controller.text.isNotEmpty)
              GestureDetector(
                key: const ValueKey('amount-clear'),
                behavior: HitTestBehavior.opaque,
                onTap: controller.clear,
                child: const Padding(
                  padding: EdgeInsets.only(left: AppSpacing.s8),
                  child: Icon(
                    Pixel.close,
                    size: AppSizing.iconMd,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (label == null) {
      return Center(
        child: FittedBox(fit: BoxFit.scaleDown, child: field),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s8,
      ),
      child: Row(
        children: [
          Text(
            label!,
            style: AppTextStyles.bodySecondary.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: field,
            ),
          ),
        ],
      ),
    );
  }
}

class _BlockCursor extends StatefulWidget {
  const _BlockCursor({required this.height});

  final double height;

  @override
  State<_BlockCursor> createState() => _BlockCursorState();
}

class _BlockCursorState extends State<_BlockCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _blink.stop();
      _blink.value = 0;
    } else if (!_blink.isAnimating) {
      _blink.repeat();
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _blink,
      builder: (_, _) => Opacity(
        opacity: _blink.value < 0.5 ? 1 : 0,
        child: Container(
          key: const ValueKey('block-cursor'),
          width: widget.height * 0.38,
          height: widget.height,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _DescriptionEditor extends StatelessWidget {
  const _DescriptionEditor({
    super.key,
    required this.controller,
    required this.onDone,
  });

  final TextEditingController controller;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      child: TextField(
        controller: controller,
        autofocus: true,
        maxLines: 1,
        textAlign: TextAlign.center,
        textInputAction: TextInputAction.done,
        keyboardAppearance: Brightness.dark,
        inputFormatters: [LengthLimitingTextInputFormatter(200)],
        onSubmitted: (_) => onDone(),
        style: AppTextStyles.bodyPrimary,
        cursorColor: AppColors.primary,
        cursorWidth: 8,
        cursorRadius: Radius.zero,
        decoration: const InputDecoration(
          isDense: true,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: EdgeInsets.symmetric(vertical: 4),
        ),
      ),
    );
  }
}
