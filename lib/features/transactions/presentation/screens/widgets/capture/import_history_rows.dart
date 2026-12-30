import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/core/widgets/app_segmented_filter.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:coinsole/features/transactions/presentation/controllers/payment_import_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_picker_list.dart';
import 'package:coinsole/features/transactions/presentation/states/payment_import_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pixelarticons/pixel.dart';

String _kindLabel(ImportKind kind) => switch (kind) {
  ImportKind.expense => 'Expense',
  ImportKind.income => 'Income',
  ImportKind.transfer => 'Transfer',
};

/// Nominal bertanda menurut arah yang akan dicatat; tanpa tanda, seperti di
/// gambarnya, selama arahnya belum diputuskan.
String _signedAmount(HistoryItem item) {
  final amount = CurrencyFormatter.input(item.row.amount);
  if (item.isUndecided) return amount;
  final incoming = switch (item.kind) {
    ImportKind.expense => false,
    ImportKind.income => true,
    ImportKind.transfer => item.row.isIncoming,
  };
  return '${incoming ? '+' : '-'}$amount';
}

/// Daftar bercentang untuk satu gambar riwayat.
class ImportHistoryRows extends StatelessWidget {
  const ImportHistoryRows({
    super.key,
    required this.imageId,
    required this.items,
    required this.accounts,
    required this.onToggle,
    required this.onToggleAll,
    required this.onEdit,
  });

  final int imageId;
  final List<HistoryItem> items;
  final List<AccountModel> accounts;
  final void Function(int row, bool selected) onToggle;
  final ValueChanged<bool> onToggleAll;
  final ValueChanged<int> onEdit;

  @override
  Widget build(BuildContext context) {
    final all = items.every((i) => i.selected);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: AppPressable(
            key: ValueKey('import-all-$imageId'),
            onTap: () => onToggleAll(!all),
            child: Container(
              height: AppSizing.touchMd,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              alignment: Alignment.centerRight,
              child: Text(
                all ? 'Clear all' : 'Select all',
                style: AppTextStyles.bodySecondary.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
        for (final (at, item) in items.indexed) _row(at, item),
      ],
    );
  }

  Widget _row(int at, HistoryItem item) => Row(
    children: [
      Semantics(
        checked: item.selected,
        label: 'Select ${item.row.description}',
        child: AppPressable(
          key: ValueKey('import-check-$imageId-$at'),
          onTap: () => onToggle(at, !item.selected),
          child: SizedBox(
            width: AppSizing.touchMd,
            height: AppSizing.touchMd,
            child: Center(child: _CheckBox(checked: item.selected)),
          ),
        ),
      ),
      Expanded(
        child: AppPressable(
          key: ValueKey('import-row-$imageId-$at'),
          onTap: () => onEdit(at),
          child: Opacity(
            opacity: item.selected ? 1 : 0.6,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizing.touchMd),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.row.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyPrimary,
                        ),
                        _detail(item),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Text(
                    _signedAmount(item),
                    maxLines: 1,
                    style: AppTextStyles.bodyPrimary.copyWith(
                      color: item.kind == ImportKind.income && !item.isUndecided
                          ? AppColors.income
                          : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s4),
                  const Icon(
                    Pixel.chevronright,
                    size: AppSizing.iconSm,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.s12),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );

  /// `24 Dec · Expense`; tanda menggantikan jenis, dan transfer menyebut
  /// rekening lawannya. Yang belum diputuskan menampilkan `Check type`.
  Widget _detail(HistoryItem item) {
    final other = accounts
        .where((a) => a.id == item.otherAccountId)
        .firstOrNull;
    final mark = item.mark?.label ?? (item.isUndecided ? 'Check type' : null);
    const alert = TextStyle(color: AppColors.primary);
    return Text.rich(
      TextSpan(
        text: '${DateFormat('d MMM').format(item.row.date)} · ',
        children: [
          mark == null
              ? TextSpan(text: _kindLabel(item.kind))
              : TextSpan(text: mark, style: alert),
          if (item.needsAccount && (mark == null || item.selected))
            const TextSpan(text: ' · Choose account', style: alert)
          else if (item.kind == ImportKind.transfer && other != null)
            TextSpan(text: ' · ${other.name}'),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.meta,
    );
  }
}

class _CheckBox extends StatelessWidget {
  const _CheckBox({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) => Container(
    width: 18,
    height: 18,
    decoration: BoxDecoration(
      color: checked ? AppColors.primary : null,
      border: Border.all(
        color: checked ? AppColors.primary : AppColors.textMuted,
      ),
      borderRadius: BorderRadius.circular(AppSizing.radiusCard),
    ),
    child: checked
        ? const Icon(Pixel.check, size: 14, color: AppColors.textDark)
        : null,
  );
}

/// Mengganti jenis satu baris riwayat dan, untuk transfer, rekening lawannya.
/// Pilihan langsung berlaku; sheet menutup begitu barisnya lengkap.
class ImportRowSheet extends ConsumerWidget {
  const ImportRowSheet({super.key, required this.imageId, required this.row});

  final int imageId;
  final int row;

  static Future<void> show(BuildContext context, int imageId, int row) =>
      showAppBottomSheet<void>(
        context: context,
        builder: (_) => ImportRowSheet(imageId: imageId, row: row),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(paymentImportControllerProvider);
    final ctl = ref.read(paymentImportControllerProvider.notifier);
    final accounts =
        ref.watch(activeAccountsProvider).valueOrNull ?? const <AccountModel>[];
    final item = state.history[imageId]?[row];
    if (item == null) return const SizedBox.shrink();
    final isTransfer = item.kind == ImportKind.transfer;

    return AppBottomSheetFrame(
      docked: true,
      title: 'Edit row',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16,
              AppSpacing.s4,
              AppSpacing.s16,
              AppSpacing.s16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.row.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Text(_signedAmount(item), style: AppTextStyles.bodyPrimary),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                AppSegmentedFilter<ImportKind>(
                  segments: [
                    for (final kind in ImportKind.values)
                      if (kind != ImportKind.transfer || accounts.length > 1)
                        AppSegment(value: kind, label: _kindLabel(kind)),
                  ],
                  selected: item.kind,
                  onChanged: (kind) {
                    ctl.setKind(imageId, row, kind);
                    if (kind != ImportKind.transfer) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
                if (isTransfer) ...[
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    item.row.isIncoming ? 'From account' : 'To account',
                    style: AppTextStyles.meta,
                  ),
                ],
              ],
            ),
          ),
          if (isTransfer)
            Flexible(
              child: Padding(
                // Barisnya sudah berjarak 12 di dalam.
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s4,
                  0,
                  AppSpacing.s4,
                  AppSpacing.s16,
                ),
                child: CapturePickerList(
                  items: [
                    for (final a in accounts)
                      if (a.id != item.accountId)
                        CapturePickerItem(
                          id: a.id,
                          label: a.name,
                          color: AppColors.fromHex(a.color),
                        ),
                  ],
                  selectedId: item.otherAccountId,
                  onPick: (id) {
                    ctl.setOtherAccount(imageId, row, id);
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
