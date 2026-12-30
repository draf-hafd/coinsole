import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_error_view.dart';
import 'package:coinsole/core/widgets/app_expandable.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/accounts/domain/models/account_balance.dart';
import 'package:coinsole/features/accounts/presentation/screens/widgets/account_amount.dart';
import 'package:coinsole/features/accounts/presentation/screens/widgets/account_form_sheet.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/accounts/presentation/states/accounts_expanded_state.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:pixelarticons/pixel.dart';

class AccountsCard extends ConsumerWidget {
  const AccountsCard({
    super.key,
    this.collapsible = false,
    this.until,
  });

  final bool collapsible;

  /// Tanggal akhir periode lewat (`YYYY-MM-DD`): saldo di akhir tanggal itu
  /// dengan penanda `at 25 Dec`. Null = saldo saat ini.
  final String? until;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(accountBalancesProvider);
    final until = this.until;
    final async = until == null
        ? current
        : ref.watch(accountBalancesUntilProvider(until));
    // Selama saldo akhir periode dimuat, kartunya tetap utuh tetapi nominalnya
    // tertutup, agar saldo hari ini tidak terbaca sebagai saldo tanggal itu.
    final hidden = ref.watch(balanceHiddenProvider) || !async.hasValue;

    if (async.hasError && !async.hasValue) {
      return AppErrorView(
        failure: asFailure(async.error),
        onRetry: () => ref.invalidate(accountBalancesProvider),
        compact: true,
      );
    }
    final items = async.valueOrNull ?? current.valueOrNull;
    if (items == null) {
      return const SizedBox(
        width: double.infinity,
        child: AppCard(
          padding: AppSpacing.card,
          child: LinearProgressIndicator(),
        ),
      );
    }
    final active = items.where((b) => !b.account.isArchived).toList();
    if (active.isEmpty) {
      return _EmptyAccounts(onAdd: () => AccountFormSheet.show(context));
    }
    final total = active.fold<double>(0, (sum, b) => sum + b.balance);
    final expanded = !collapsible || ref.watch(accountsExpandedProvider);

    final rows = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, b) in active.indexed) ...[
          if (index > 0)
            Divider(
              height: 1,
              color: collapsible ? AppColors.surfaceVariant : AppColors.border,
            ),
          _AccountRow(
            name: b.account.name,
            color: AppColors.fromHex(b.account.color),
            balance: b.balance,
            hidden: hidden,
            compact: collapsible,
            onTap: () =>
                context.push(AppRoutes.accountDetailPath(b.account.id)),
          ),
        ],
      ],
    );

    if (collapsible) {
      return SizedBox(
        width: double.infinity,
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SummaryRow(
                count: active.length,
                until: until,
                total: total,
                hidden: hidden,
                expanded: expanded,
                onTap: () =>
                    ref.read(accountsExpandedProvider.notifier).toggle(),
              ),
              AppExpandable(
                expanded: !expanded,
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s12),
                  child: _ChipsRow(active: active),
                ),
              ),
              AppExpandable(
                expanded: expanded,
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s8),
                  child: rows,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: AppCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            rows,
            const Divider(height: 1, color: AppColors.border),
            _AccountRow(
              name: 'Total',
              balance: total,
              hidden: hidden,
              bold: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu chip per rekening aktif; turun baris bila tidak muat.
class _ChipsRow extends StatelessWidget {
  const _ChipsRow({required this.active});

  final List<AccountBalance> active;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => SizedBox(
        width: double.infinity,
        child: Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            for (final b in active)
              _AccountChip(
                name: b.account.name,
                color: AppColors.fromHex(b.account.color),
                maxWidth: c.maxWidth,
              ),
          ],
        ),
      ),
    );
  }
}

class _AccountChip extends StatelessWidget {
  const _AccountChip({
    required this.name,
    required this.color,
    required this.maxWidth,
  });

  final String name;
  final Color color;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Container(
        height: 18,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppSizing.radiusCard),
        ),
        child: Align(
          alignment: Alignment.center,
          widthFactor: 1,
          child: Text(
            name.toLowerCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.meta.copyWith(color: color, height: 1),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.count,
    required this.until,
    required this.total,
    required this.hidden,
    required this.expanded,
    required this.onTap,
  });

  final int count;
  final String? until;
  final double total;
  final bool hidden;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: AppSpacing.s6,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(
                  'Accounts · $count',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySecondary,
                ),
                if (until case final date?)
                  Text(
                    'at ${DateFormat('d MMM').format(DateTime.parse(date))}',
                    maxLines: 1,
                    style: AppTextStyles.micro,
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          AccountAmount(
            value: total,
            hidden: hidden,
            style: AppTextStyles.bodyStrong,
          ),
          const SizedBox(width: AppSpacing.s4),
          AnimatedRotation(
            turns: expanded ? 0.5 : 0,
            duration: AppExpandable.duration,
            curve: Curves.easeOut,
            child: const Icon(
              Pixel.chevrondown,
              size: AppSizing.iconSm,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.name,
    required this.balance,
    required this.hidden,
    this.color,
    this.onTap,
    this.bold = false,
    this.compact = false,
  });

  final String name;
  final double balance;
  final bool hidden;
  final Color? color;
  final VoidCallback? onTap;
  final bool bold;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 0 : AppSpacing.s16,
          vertical: compact ? AppSpacing.s10 : AppSpacing.s12,
        ),
        child: Row(
          children: [
            if (color != null) ...[
              Container(
                width: compact ? 8 : 10,
                height: compact ? 8 : 10,
                color: color,
              ),
              const SizedBox(width: AppSpacing.s8),
            ],
            Expanded(
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: bold ? AppTextStyles.bodyBold : AppTextStyles.bodyNormal,
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            AccountAmount(
              value: balance,
              hidden: hidden,
              style: compact ? AppTextStyles.bodyPrimary : null,
            ),
            if (onTap != null) ...[
              const SizedBox(width: AppSpacing.s4),
              const Icon(
                Pixel.chevronright,
                size: AppSizing.iconSm,
                color: AppColors.textMuted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyAccounts extends StatelessWidget {
  const _EmptyAccounts({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'No accounts yet',
              style: AppTextStyles.bodyNormal.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.section),
            AppButton(
              label: 'ADD ACCOUNT',
              icon: Pixel.plus,
              isFullWidth: true,
              onPressed: onAdd,
            ),
          ],
        ),
      ),
    );
  }
}
