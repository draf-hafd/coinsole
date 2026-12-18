import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_error_view.dart';
import 'package:coinsole/features/accounts/presentation/screens/widgets/accounts_card.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/budgets/domain/models/budget_progress.dart';
import 'package:coinsole/features/budgets/domain/models/daily_allowance.dart';
import 'package:coinsole/features/budgets/presentation/screens/widgets/allowance_hero_card.dart';
import 'package:coinsole/features/budgets/presentation/screens/widgets/budget_card.dart';
import 'package:coinsole/features/budgets/presentation/states/budget_state.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:coinsole/features/dashboard/presentation/screens/widgets/period_selector.dart';
import 'package:coinsole/features/dashboard/presentation/screens/widgets/recent_transactions_card.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/salary_period/domain/models/salary_period_model.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:pixelarticons/pixel.dart';

/// Horizontal margin of the Home screen only (other screens keep
/// `AppSpacing.screen`).
const double homeMargin = 22;

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowanceAsync = ref.watch(dailyAllowanceProvider);
    final budgetAsync = ref.watch(budgetProgressProvider);
    final period = ref.watch(effectivePeriodProvider).valueOrNull;
    final recentAsync = ref.watch(recentTransactionsProvider);

    // Every section failed (typically offline): collapse the three inline
    // errors into one centered error with a single retry.
    final allFailed =
        allowanceAsync.hasError &&
        !allowanceAsync.hasValue &&
        budgetAsync.hasError &&
        !budgetAsync.hasValue &&
        recentAsync.hasError &&
        !recentAsync.hasValue;

    return SafeArea(
      bottom: false,
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          child: allFailed
              ? _OfflineBody(
                  failure: asFailure(allowanceAsync.error),
                  onRetry: () => _refresh(ref),
                )
              : ListView(
                  padding: EdgeInsets.only(
                    left: homeMargin,
                    right: homeMargin,
                    top: AppSpacing.section,
                    bottom: AppSpacing.bottomInset(context),
                  ),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const _DashboardHeader(),
                    SizedBox(height: AppSpacing.section),
                    _AllowanceSection(
                      allowanceAsync: allowanceAsync,
                      onRetry: () => _retryAllowance(ref),
                    ),
                    // Mockup: ringkasan hero ke kartu Accounts ~34pt.
                    const SizedBox(height: AppSpacing.section + 10),
                    const AccountsCard(collapsible: true),
                    const SizedBox(height: AppSpacing.section),
                    _BudgetSection(
                      budgetAsync: budgetAsync,
                      period: period,
                      onRetry: () => _retryBudget(ref),
                    ),
                    const SizedBox(height: AppSpacing.section),
                    _RecentTransactionsSection(
                      recentAsync: recentAsync,
                      onRetry: () => ref.invalidate(recentTransactionsProvider),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(todayProvider);
    _retryAllowance(ref);
    _retryBudget(ref);
    ref.invalidate(recentTransactionsProvider);
    ref.invalidate(accountBalancesProvider);
    await ref.read(budgetProgressProvider.future);
  }

  void _retryAllowance(WidgetRef ref) {
    ref.invalidate(salaryPeriodProvider);
    ref.invalidate(dashboardSummaryProvider);
  }

  void _retryBudget(WidgetRef ref) {
    ref.invalidate(salaryPeriodProvider);
    ref.invalidate(categoriesProvider);
    ref.invalidate(expensesByCategoryProvider);
    ref.invalidate(budgetsForPeriodProvider);
  }
}

/// Brand label + open period selector. Shared between the normal and offline
/// layouts so the header stays identical in both. The brand shrinks (never
/// wraps) so the selector keeps its space on narrow screens.
class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  static const brandLabel = '~\$ coinsole.log';

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  brandLabel,
                  maxLines: 1,
                  softWrap: false,
                  style: AppTextStyles.brand,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          const PeriodSelector(),
        ],
      ),
    );
  }
}

/// Shown when every dashboard section failed (typically offline): keeps the
/// header with its period selector, then one centered error with a single
/// retry that refreshes all sections at once.
class _OfflineBody extends StatelessWidget {
  const _OfflineBody({required this.failure, required this.onRetry});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: homeMargin),
      child: Column(
        children: [
          SizedBox(height: AppSpacing.section),
          const _DashboardHeader(),
          Expanded(
            child: AppErrorView(failure: failure, onRetry: onRetry, fill: true),
          ),
        ],
      ),
    );
  }
}

/// Header row ("RECENT" + Show all) plus the recent-transactions list with
/// loading / error / empty states. "Show all" switches to the Transactions tab.
class _RecentTransactionsSection extends StatelessWidget {
  const _RecentTransactionsSection({
    required this.recentAsync,
    required this.onRetry,
  });

  final AsyncValue<List<TransactionModel>> recentAsync;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('RECENT', style: AppTextStyles.bodyNormal),
            InkWell(
              onTap: () => context.go(AppRoutes.transactions),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s4),
                child: Row(
                  children: [
                    Text(
                      'SEE ALL',
                      style: AppTextStyles.overlineLg.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    const Icon(
                      Pixel.chevronright,
                      size: AppSizing.iconSm,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.s8),
        _buildContent(),
      ],
    );
  }

  Widget _buildContent() {
    if (recentAsync.hasError && !recentAsync.hasValue) {
      return AppErrorView(
        failure: asFailure(recentAsync.error),
        onRetry: onRetry,
        compact: true,
      );
    }
    final items = recentAsync.valueOrNull;
    if (recentAsync.isLoading && items == null) {
      return const RecentTransactionsCardSkeleton();
    }
    if (items == null || items.isEmpty) {
      return const _CardMessage('No transactions for this period.');
    }
    return RecentTransactionsCard(items: items);
  }
}

class _AllowanceSection extends StatelessWidget {
  const _AllowanceSection({
    required this.allowanceAsync,
    required this.onRetry,
  });

  final AsyncValue<DailyAllowance> allowanceAsync;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (allowanceAsync.hasError && !allowanceAsync.hasValue) {
      return AppErrorView(
        failure: asFailure(allowanceAsync.error),
        onRetry: onRetry,
        compact: true,
      );
    }
    final allowance = allowanceAsync.valueOrNull;
    if (allowance == null) return const AllowanceHeroSkeleton();
    return AllowanceHeroCard(allowance: allowance);
  }
}

class _BudgetSection extends StatelessWidget {
  const _BudgetSection({
    required this.budgetAsync,
    required this.period,
    required this.onRetry,
  });

  final AsyncValue<List<BudgetProgress>> budgetAsync;
  final SalaryPeriodModel? period;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (budgetAsync.hasError && !budgetAsync.hasValue) {
      return AppErrorView(
        failure: asFailure(budgetAsync.error),
        onRetry: onRetry,
        compact: true,
      );
    }
    final items = budgetAsync.valueOrNull;
    if (items == null) return const BudgetCardSkeleton();
    return BudgetCard(items: items, period: period);
  }
}

/// Empty/error message kept inside a card so the section looks the same whether
/// it has data or not.
class _CardMessage extends StatelessWidget {
  const _CardMessage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: AppSpacing.card,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: AppTextStyles.bodyNormal.copyWith(color: AppColors.textMuted),
        ),
      ),
    );
  }
}
