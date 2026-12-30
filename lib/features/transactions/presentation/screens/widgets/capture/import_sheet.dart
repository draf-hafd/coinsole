import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/core/widgets/app_toggle.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/transactions/application/services/payment_image_service.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:coinsole/features/transactions/presentation/controllers/payment_import_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_picker_list.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/import_history_rows.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/import_image_view.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/entry/ledger_row.dart';
import 'package:coinsole/features/transactions/presentation/states/payment_import_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pixelarticons/pixel.dart';

/// Hasil scan untuk diperiksa. Mengembalikan baris yang diterima, atau null
/// bila ditutup tanpa menambahkan apa pun.
class ImportSheet extends ConsumerStatefulWidget {
  const ImportSheet({super.key});

  static Future<List<ImportLine>?> show(BuildContext context) =>
      showAppBottomSheet<List<ImportLine>>(
        context: context,
        builder: (_) => const ImportSheet(),
      );

  @override
  ConsumerState<ImportSheet> createState() => _ImportSheetState();
}

class _ImportSheetState extends ConsumerState<ImportSheet> {
  bool _adding = false;
  late final PaymentImportController _ctl;
  late final int _scanId;

  @override
  void initState() {
    super.initState();
    _ctl = ref.read(paymentImportControllerProvider.notifier);
    _scanId = _ctl.scanId;
  }

  /// Baru berjalan setelah animasi tutup selesai, sehingga gambar tidak hilang
  /// selagi sheet masih terlihat.
  @override
  void dispose() {
    _ctl.finish(_scanId);
    super.dispose();
  }

  Future<void> _add() async {
    if (_adding) return;
    setState(() => _adding = true);
    final lines = await _ctl.compose();
    if (mounted) Navigator.of(context).pop(lines);
  }

  Future<void> _pickAccount(
    ImportImage image,
    List<AccountModel> accounts,
  ) async {
    final id = await showAppBottomSheet<int>(
      context: context,
      builder: (ctx) => AppBottomSheetFrame(
        docked: true,
        title: 'Account',
        child: CapturePickerList(
          items: [
            for (final a in accounts)
              CapturePickerItem(
                id: a.id,
                label: a.name,
                color: AppColors.fromHex(a.color),
              ),
          ],
          selectedId: image.accountId,
          onPick: (id) => Navigator.of(ctx).pop(id),
        ),
      ),
    );
    if (id != null && mounted) _ctl.setAccount(image.id, id);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paymentImportControllerProvider);
    final accounts =
        ref.watch(activeAccountsProvider).valueOrNull ?? const <AccountModel>[];
    final images = state.images;
    final duplicates = state.duplicateIds;
    final history = state.history;
    final count = state.lineCount;

    return AppBottomSheetFrame(
      docked: true,
      title: 'Scan results',
      maxHeightFactor: 0.92,
      child: images == null
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s32),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  'Reading ${state.current} of ${state.total}...',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySecondary,
                ),
              ),
            )
          : AppSheetFormBody(
              cta: AppButton(
                key: const ValueKey('import-add'),
                label: 'Add $count ${count == 1 ? 'line' : 'lines'}',
                uppercase: false,
                isFullWidth: true,
                isLoading: _adding,
                onPressed: !state.canAdd || _adding ? null : _add,
              ),
              children: [
                for (final image in images)
                  Padding(
                    key: ValueKey('import-image-${image.id}'),
                    padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                    child: _ImageCard(
                      image: image,
                      today: state.today,
                      account: accounts
                          .where((a) => a.id == image.accountId)
                          .firstOrNull,
                      duplicate: duplicates.contains(image.id),
                      history: history[image.id],
                      historyRows: history[image.id] == null
                          ? null
                          : ImportHistoryRows(
                              imageId: image.id,
                              items: history[image.id]!,
                              accounts: accounts,
                              onToggle: (row, value) =>
                                  _ctl.setSelected(image.id, row, value),
                              onToggleAll: (value) =>
                                  _ctl.setAllSelected(image.id, value),
                              onEdit: (row) =>
                                  ImportRowSheet.show(context, image.id, row),
                            ),
                      onRemove: () => _ctl.remove(image.id),
                      onPickAccount: () => _pickAccount(image, accounts),
                      onTotalOnly: (v) => _ctl.setTotalOnly(image.id, v),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _ImageCard extends StatelessWidget {
  const _ImageCard({
    required this.image,
    required this.today,
    required this.account,
    required this.duplicate,
    required this.history,
    required this.historyRows,
    required this.onRemove,
    required this.onPickAccount,
    required this.onTotalOnly,
  });

  final ImportImage image;
  final DateTime today;
  final AccountModel? account;
  final bool duplicate;

  /// Hanya untuk gambar riwayat.
  final List<HistoryItem>? history;
  final Widget? historyRows;
  final VoidCallback onRemove;
  final VoidCallback onPickAccount;
  final ValueChanged<bool> onTotalOnly;

  @override
  Widget build(BuildContext context) {
    final result = image.result;
    final entries = image.entries;
    final hasLines = entries.isNotEmpty || history != null;
    final warnings = [
      ...readWarnings(result),
      if (duplicate) 'Possible duplicate',
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(result),
          ?historyRows,
          for (final entry in entries) _entryRow(entry),
          for (final warning in warnings) _warningRow(warning),
          if (!hasLines) const SizedBox(height: AppSpacing.s4),
          if (hasLines) ...[
            const SizedBox(height: AppSpacing.s8),
            const Divider(
              height: 1,
              thickness: 1,
              indent: AppSpacing.s16,
              endIndent: AppSpacing.s16,
              color: AppColors.surfaceVariant,
            ),
            if (result is ReceiptRead && result.total != null) _totalOnlyRow(),
            LedgerRow(
              rowKey: 'import-account-${image.id}',
              label: 'Account',
              onTap: onPickAccount,
              value: _accountValue(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _header(ImageReadResult result) {
    final title = switch (result) {
      PaymentRead(source: SourceApp.jago) => 'Bank Jago',
      PaymentRead() => 'Payment',
      ReceiptRead() => 'Alfamart',
      HistoryRead() => 'Bank Jago history',
      UnreadableImage() => "Couldn't read this image",
      IncompletePayment() => 'Payment not completed',
    };
    final subtitle = switch (history) {
      final items? =>
        '${items.length} found · '
            '${items.where((i) => i.selected).length} selected',
      _ when image.entries.isNotEmpty => DateFormat(
        'd MMM yyyy',
      ).format(result.date ?? today),
      _ => null,
    };
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.s16,
        top: AppSpacing.s12,
        bottom: AppSpacing.s8,
      ),
      child: Row(
        children: [
          ImportThumbnail(
            key: ValueKey('import-thumb-${image.id}'),
            path: image.path,
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyStrong,
                ),
                if (subtitle != null)
                  Text(subtitle, style: AppTextStyles.meta),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Remove',
            child: AppPressable(
              key: ValueKey('import-remove-${image.id}'),
              onTap: onRemove,
              child: const SizedBox(
                width: AppSizing.touchMd,
                height: AppSizing.touchMd,
                child: Icon(
                  Pixel.close,
                  size: AppSizing.iconMd,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _entryRow(ImportedItem entry) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s16,
      vertical: AppSpacing.s4,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            entry.description.isEmpty ? 'No description' : entry.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: entry.description.isEmpty
                ? AppTextStyles.bodyPrimary.copyWith(color: AppColors.textMuted)
                : AppTextStyles.bodyPrimary,
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Text(
          CurrencyFormatter.format(entry.amount),
          style: AppTextStyles.bodyPrimary,
        ),
      ],
    ),
  );

  Widget _warningRow(String text) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s16,
      vertical: AppSpacing.s2,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Pixel.warningbox,
          size: AppSizing.iconSm,
          color: AppColors.primary,
        ),
        const SizedBox(width: AppSpacing.s6),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.meta.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    ),
  );

  Widget _totalOnlyRow() => Padding(
    padding: const EdgeInsets.only(left: AppSpacing.s16, right: AppSpacing.s10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'Total only',
            style: AppTextStyles.bodySecondary.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ),
        Semantics(
          label: 'Total only',
          child: AppToggle(
            key: ValueKey('import-total-${image.id}'),
            value: image.totalOnly,
            onChanged: onTotalOnly,
          ),
        ),
      ],
    ),
  );

  Widget _accountValue() {
    final account = this.account;
    if (account == null) {
      return Text(
        'Choose account',
        style: AppTextStyles.bodyPrimary.copyWith(color: AppColors.textMuted),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSizing.dotMd,
          height: AppSizing.dotMd,
          color: AppColors.fromHex(account.color),
        ),
        const SizedBox(width: AppSpacing.s6),
        Flexible(
          child: Text(
            account.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyPrimary,
          ),
        ),
      ],
    );
  }
}
