import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_chip.dart';
import 'package:coinsole/core/widgets/app_confirm_dialog.dart';
import 'package:coinsole/core/widgets/app_data_card.dart';
import 'package:coinsole/core/widgets/app_error_view.dart';
import 'package:coinsole/core/widgets/app_snack_bar.dart';
import 'package:coinsole/core/widgets/app_sub_view_scaffold.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:coinsole/features/accounts/application/services/account_service.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/accounts/presentation/controllers/account_controller.dart';
import 'package:coinsole/features/accounts/presentation/screens/widgets/account_form_sheet.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSubViewScaffold(
      title: 'Accounts',
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.section,
          AppSpacing.s16,
          AppSpacing.bottomInset(context),
        ),
        children: const [_AccountSection()],
      ),
    );
  }
}

class _AccountSection extends ConsumerWidget {
  const _AccountSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(accountsProvider);
    return AppDataCard(
      label: 'ACCOUNTS',
      addLabel: 'Add Account',
      onAdd: () => _open(context),
      child: async.when(
        loading: () => const AppChipsLoading(),
        error: (e, _) => AppErrorView(
          failure: asFailure(e),
          onRetry: () => ref.invalidate(accountsProvider),
          compact: true,
        ),
        data: (accounts) => accounts.isEmpty
            ? const AppEmptyHint('No accounts yet')
            : _chips(context, ref, accounts),
      ),
    );
  }

  Widget _chips(
    BuildContext context,
    WidgetRef ref,
    List<AccountModel> accounts,
  ) {
    final active = accounts.where((a) => !a.isArchived).toList();
    final archived = accounts.where((a) => a.isArchived).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (active.isNotEmpty)
          _ActiveAccountList(
            accounts: active,
            onOpen: (a) => _open(context, existing: a),
            onRemove: (a) => _remove(context, ref, a),
            onMove: (from, to) => _move(context, ref, active, from, to),
          ),
        if (archived.isNotEmpty) ...[
          if (active.isNotEmpty) const SizedBox(height: AppSpacing.s12),
          const _SectionLabel('ARCHIVED'),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final a in archived)
                Opacity(
                  opacity: 0.5,
                  child: AppChip(
                    label: a.name,
                    leadingColor: AppColors.fromHex(a.color),
                    onTap: () => _unarchive(context, ref, a),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _open(BuildContext context, {AccountModel? existing}) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await AccountFormSheet.show(context, existing: existing);
    if (saved == true) {
      messenger.showAppSnackBar(
        existing == null ? 'Account created' : 'Account updated',
      );
    }
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    AccountModel account,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(accountControllerProvider);
    final used = await controller.hasTransactions(account.id);
    if (!context.mounted) return;
    final confirmed = await showAppConfirm(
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
    if (!confirmed) return;
    try {
      final result = await controller.remove(account.id);
      messenger.showAppSnackBar(
        result == AccountRemoval.archived
            ? 'Account archived'
            : 'Account deleted',
      );
    } catch (_) {
      messenger.showAppSnackBar('Failed to remove account', isError: true);
    }
  }

  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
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

  Future<void> _unarchive(
    BuildContext context,
    WidgetRef ref,
    AccountModel account,
  ) async {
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
    required this.onOpen,
    required this.onRemove,
    required this.onMove,
  });

  final List<AccountModel> accounts;
  final ValueChanged<AccountModel> onOpen;
  final ValueChanged<AccountModel> onRemove;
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
          _AccountRow(
            key: ValueKey(_items[i].id),
            account: _items[i],
            index: i,
            onTap: () => widget.onOpen(_items[i]),
            onRemove: () => widget.onRemove(_items[i]),
          ),
      ],
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    super.key,
    required this.account,
    required this.index,
    required this.onTap,
    required this.onRemove,
  });

  final AccountModel account;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s8,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        color: AppColors.fromHex(account.color),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Expanded(
                        child: Text(
                          account.name,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyNormal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            InkWell(
              onTap: onRemove,
              child: const Padding(
                padding: EdgeInsets.all(AppSpacing.s8),
                child: Icon(
                  Pixel.close,
                  size: AppSizing.iconSm,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            ReorderableDragStartListener(
              index: index,
              child: const Padding(
                padding: EdgeInsets.all(AppSpacing.s8),
                child: Icon(
                  Pixel.menu,
                  size: AppSizing.iconMd,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Text(text, style: AppTextStyles.titleMd),
    );
  }
}
