import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_confirm_dialog.dart';
import 'package:coinsole/core/widgets/app_data_card.dart';
import 'package:coinsole/core/widgets/app_error_view.dart';
import 'package:coinsole/core/widgets/app_fab.dart';
import 'package:coinsole/core/widgets/app_helper_text.dart';
import 'package:coinsole/core/widgets/app_list_card.dart';
import 'package:coinsole/core/widgets/app_list_section.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/core/widgets/app_snack_bar.dart';
import 'package:coinsole/core/widgets/app_sub_view_scaffold.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:coinsole/features/accounts/application/services/account_service.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/accounts/presentation/controllers/account_controller.dart';
import 'package:coinsole/features/accounts/presentation/screens/widgets/account_form_sheet.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';

class AccountsScreen extends ConsumerStatefulWidget {
  const AccountsScreen({super.key});

  @override
  ConsumerState<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends ConsumerState<AccountsScreen> {
  /// Rekening yang baru digeser: disembunyikan segera supaya `Dismissible`
  /// tidak tertinggal di pohon widget sampai data dimuat ulang.
  final Set<int> _dismissedIds = {};

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<AccountModel>>>(accountsProvider, (_, next) {
      final list = next.valueOrNull;
      if (list == null || _dismissedIds.isEmpty) return;
      final active = {
        for (final a in list)
          if (!a.isArchived) a.id,
      };
      _dismissedIds.removeWhere((id) => !active.contains(id));
    });
    final async = ref.watch(accountsProvider);

    return AppSubViewScaffold(
      title: 'Accounts',
      fab: AppFab(onPressed: () => _open(context)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.section,
          AppSpacing.s16,
          AppSubViewScaffold.fabClearance +
              MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          const AppHelperText(
            'Drag ≡ to reorder · tap to edit · swipe to archive',
          ),
          const SizedBox(height: AppSpacing.s12),
          async.when(
            loading: () => const AppChipsLoading(),
            error: (e, _) => AppErrorView(
              failure: asFailure(e),
              onRetry: () => ref.invalidate(accountsProvider),
              compact: true,
            ),
            data: (accounts) => _content(context, accounts),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, List<AccountModel> accounts) {
    final active = accounts
        .where((a) => !a.isArchived && !_dismissedIds.contains(a.id))
        .toList();
    final archived = accounts.where((a) => a.isArchived).toList();
    // Saldo gagal/belum dimuat: baris tetap tampil dengan `--`.
    final balances = <int, double>{
      for (final b in ref.watch(accountBalancesProvider).valueOrNull ?? const [])
        b.account.id: b.balance,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (active.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.section),
            child: AppEmptyHint('No accounts yet'),
          )
        else
          AppListSection(
            label: 'ACTIVE · ${active.length}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: AppCard(
                child: _ActiveAccountList(
                  accounts: active,
                  balances: balances,
                  onOpen: (a) => _open(context, existing: a),
                  confirmRemove: (a) => _confirmRemove(context, a),
                  onDismissed: _dismissAndRemove,
                  onMove: (from, to) => _move(context, active, from, to),
                ),
              ),
            ),
          ),
        if (archived.isNotEmpty)
          AppListSection(
            label: 'ARCHIVED · ${archived.length}',
            child: AppListCard(
              children: [
                for (final a in archived)
                  _ArchivedRow(
                    account: a,
                    onRestore: () => _unarchive(context, a),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _open(BuildContext context, {AccountModel? existing}) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await AccountFormSheet.show(context, existing: existing);
    if (!context.mounted) return;
    switch (result) {
      case AccountFormResult.saved:
        messenger.showAppSnackBar(
          existing == null ? 'Account created' : 'Account updated',
        );
      case AccountFormResult.deleted:
        if (existing != null && await _confirmRemove(context, existing)) {
          await _remove(existing);
        }
      case null:
        break;
    }
  }

  /// Konfirmasi arsip/hapus; `true` bila pengguna setuju.
  Future<bool> _confirmRemove(BuildContext context, AccountModel account) async {
    final used = await ref
        .read(accountControllerProvider)
        .hasTransactions(account.id);
    if (!context.mounted) return false;
    return showAppConfirm(
      context,
      title: used ? 'Archive account?' : 'Delete account?',
      message: used
          ? '"${account.name}" has transactions, so it will be archived '
                'and hidden from new transactions.'
          : '"${account.name}" will be removed.',
      confirmLabel: used ? 'Archive' : 'Delete',
      confirmVariant: AppButtonVariant.danger,
      icon: used ? Pixel.archive : Pixel.trash,
    );
  }

  Future<void> _dismissAndRemove(AccountModel account) {
    setState(() => _dismissedIds.add(account.id));
    return _remove(account);
  }

  Future<void> _remove(AccountModel account) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final result = await ref
          .read(accountControllerProvider)
          .remove(account.id);
      messenger.showAppSnackBar(
        result == AccountRemoval.archived
            ? 'Account archived'
            : 'Account deleted',
      );
    } catch (_) {
      if (mounted) setState(() => _dismissedIds.remove(account.id));
      ref.invalidate(accountsProvider);
      messenger.showAppSnackBar('Failed to remove account', isError: true);
    }
  }

  Future<void> _move(
    BuildContext context,
    List<AccountModel> active,
    int from,
    int to,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(accountControllerProvider)
          .move(ids: [for (final a in active) a.id], from: from, to: to);
    } catch (_) {
      messenger.showAppSnackBar('Failed to reorder accounts', isError: true);
    }
  }

  Future<void> _unarchive(BuildContext context, AccountModel account) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showAppConfirm(
      context,
      title: 'Unarchive account?',
      message: '"${account.name}" will be available for new transactions again.',
      confirmLabel: 'Unarchive',
      icon: Pixel.archive,
    );
    if (!confirmed) return;
    try {
      await ref.read(accountControllerProvider).unarchive(account.id);
      messenger.showAppSnackBar('Account restored');
    } catch (_) {
      messenger.showAppSnackBar('Failed to restore account', isError: true);
    }
  }
}

class _ActiveAccountList extends StatefulWidget {
  const _ActiveAccountList({
    required this.accounts,
    required this.balances,
    required this.onOpen,
    required this.confirmRemove,
    required this.onDismissed,
    required this.onMove,
  });

  final List<AccountModel> accounts;
  final Map<int, double> balances;
  final ValueChanged<AccountModel> onOpen;
  final Future<bool> Function(AccountModel) confirmRemove;
  final Future<void> Function(AccountModel) onDismissed;
  final void Function(int from, int to) onMove;

  @override
  State<_ActiveAccountList> createState() => _ActiveAccountListState();
}

class _ActiveAccountListState extends State<_ActiveAccountList> {
  late List<AccountModel> _items = widget.accounts;

  @override
  void didUpdateWidget(_ActiveAccountList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _items = widget.accounts;
  }

  void _reorder(int from, int to) {
    setState(() {
      final next = [..._items];
      next.insert(to, next.removeAt(from));
      _items = next;
    });
    widget.onMove(from, to);
  }

  @override
  Widget build(BuildContext context) {
    return ReorderableListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      onReorderItem: _reorder,
      children: [
        for (var i = 0; i < _items.length; i++)
          Dismissible(
            key: ValueKey(_items[i].id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: AppColors.expense,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: AppSpacing.s24),
              child: const Icon(Pixel.archive, color: Colors.white),
            ),
            confirmDismiss: (_) => widget.confirmRemove(_items[i]),
            onDismissed: (_) => widget.onDismissed(_items[i]),
            child: _AccountRow(
              account: _items[i],
              balance: widget.balances[_items[i].id],
              index: i,
              showDivider: i < _items.length - 1,
              onTap: () => widget.onOpen(_items[i]),
            ),
          ),
      ],
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.account,
    required this.balance,
    required this.index,
    required this.showDivider,
    required this.onTap,
  });

  final AccountModel account;
  final double? balance;
  final int index;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = balance;
    final balanceText = b == null
        ? '--'
        : '${b < 0 ? '-' : ''}${CurrencyFormatter.format(b)}';
    return ColoredBox(
      color: AppColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: AppPressable(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                      vertical: AppSpacing.s12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          color: AppColors.fromHex(account.color),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: Text(
                            account.name,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyPrimary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Text(
                          balanceText,
                          style: AppTextStyles.bodyPrimary.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ReorderableDragStartListener(
                index: index,
                child: const Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s8,
                    AppSpacing.s12,
                    AppSpacing.s16,
                    AppSpacing.s12,
                  ),
                  child: Icon(
                    Pixel.menu,
                    size: 16,
                    color: AppColors.receiptDash,
                  ),
                ),
              ),
            ],
          ),
          if (showDivider)
            const Divider(
              height: 1,
              thickness: 1,
              indent: AppSpacing.s16,
              endIndent: AppSpacing.s16,
              color: AppColors.surfaceVariant,
            ),
        ],
      ),
    );
  }
}

class _ArchivedRow extends StatelessWidget {
  const _ArchivedRow({required this.account, required this.onRestore});

  final AccountModel account;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Opacity(
              opacity: 0.55,
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    color: AppColors.fromHex(account.color),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          account.name,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyPrimary,
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          'Archived · has transactions',
                          style: AppTextStyles.meta.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          AppPressable(
            onTap: onRestore,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: AppSpacing.s8,
              ),
              child: Text(
                'Restore',
                style: AppTextStyles.bodyPrimary.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
