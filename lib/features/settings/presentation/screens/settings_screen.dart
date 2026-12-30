import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:coinsole/core/router/app_router.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/today_provider.dart';
import 'package:coinsole/core/widgets/app_bottom_sheet.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_confirm_dialog.dart';
import 'package:coinsole/core/widgets/app_pressable.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/auth/domain/models/auto_lock_option.dart';
import 'package:coinsole/features/auth/presentation/controllers/auth_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/auto_lock_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/pin_controller.dart';
import 'package:coinsole/features/backup/presentation/screens/widgets/backup_section.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/salary_period/presentation/states/salary_period_state.dart';
import 'package:coinsole/features/settings/presentation/screens/widgets/settings_row.dart';
import 'package:coinsole/features/settings/presentation/states/settings_summary.dart';
import 'package:coinsole/features/transactions/domain/models/entry_mode.dart';
import 'package:coinsole/features/transactions/presentation/controllers/entry_mode_controller.dart';
import 'package:pixelarticons/pixel.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      bottom: false,
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.section,
            AppSpacing.s16,
            AppSpacing.bottomInset(context),
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Settings', style: AppTextStyles.screenTitle),
                ),
                Text(
                  'offline',
                  style: AppTextStyles.meta.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.section),
            const _CardLabel('DATA'),
            const _DataCard(),
            const SizedBox(height: AppSpacing.section),
            const _CardLabel('ENTRY'),
            const _EntryCard(),
            const SizedBox(height: AppSpacing.section),
            const _CardLabel('BACKUP'),
            const BackupSection(),
            const SizedBox(height: AppSpacing.section),
            const _CardLabel('SECURITY'),
            const _SecurityCard(),
          ],
        ),
      ),
    );
  }
}

class _CardLabel extends StatelessWidget {
  const _CardLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Text(
        text,
        style: AppTextStyles.micro.copyWith(color: AppColors.textMuted),
      ),
    );
  }
}

class _DataCard extends ConsumerWidget {
  const _DataCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periods = periodsSummary(
      ref.watch(salaryPeriodProvider).valueOrNull,
      ref.watch(todayProvider),
    );
    final categories = categoriesSummary(
      ref.watch(categoriesProvider).valueOrNull,
    );
    final accounts = accountsSummary(ref.watch(accountsProvider).valueOrNull);

    return AppCard(
      child: Column(
        children: [
          SettingsRow(
            icon: Pixel.calendar,
            title: 'Salary Periods',
            sublabel: periods,
            trailing: const _Chevron(),
            onTap: () => context.push(AppRoutes.salaryPeriods),
          ),
          SettingsRow(
            icon: Pixel.label,
            title: 'Categories',
            sublabel: categories,
            trailing: const _Chevron(),
            onTap: () => context.push(AppRoutes.categories),
            showDivider: true,
          ),
          SettingsRow(
            icon: Pixel.wallet,
            title: 'Accounts',
            sublabel: accounts.label,
            trailing: _AccountSwatches(accounts.colors),
            onTap: () => context.push(AppRoutes.accounts),
            showDivider: true,
          ),
        ],
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) =>
      const Icon(Pixel.chevronright, size: 18, color: AppColors.textMuted);
}

class _EntryCard extends ConsumerWidget {
  const _EntryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(entryModeProvider);
    return AppCard(
      child: SettingsRow(
        icon: Pixel.edit,
        title: 'Add transaction',
        trailing: _ValueDropdown(mode.label),
        onTap: () => showAppBottomSheet<void>(
          context: context,
          builder: (_) => const AppBottomSheetFrame(
            docked: true,
            title: 'Add transaction',
            child: _EntryModeOptions(),
          ),
        ),
      ),
    );
  }
}

/// Nilai aktif emas + chevron bawah untuk baris yang membuka pilihan.
class _ValueDropdown extends StatelessWidget {
  const _ValueDropdown(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyles.meta.copyWith(color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.s4),
        const Icon(Pixel.chevrondown, size: 18, color: AppColors.primary),
      ],
    );
  }
}

/// Satu pilihan pada sheet Settings; yang berlaku emas dengan kotak penanda.
class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.selectedKey,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Key selectedKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyPrimary.copyWith(
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ),
            if (selected)
              Container(
                key: selectedKey,
                width: 8,
                height: 8,
                color: AppColors.primary,
              ),
          ],
        ),
      ),
    );
  }
}

/// Pilihan mode entri; memilih langsung menyimpan dan menutup sheet.
class _EntryModeOptions extends ConsumerWidget {
  const _EntryModeOptions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(entryModeProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final mode in EntryMode.values)
          _OptionTile(
            label: mode.label,
            selected: mode == current,
            selectedKey: const Key('entry-mode-selected'),
            onTap: () async {
              final navigator = Navigator.of(context);
              await ref.read(entryModeProvider.notifier).select(mode);
              navigator.pop();
            },
          ),
      ],
    );
  }
}

/// Kotak warna rekening aktif (6x6, maksimal 5) diikuti panah.
class _AccountSwatches extends StatelessWidget {
  const _AccountSwatches(this.colors);
  final List<String?> colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final hex in colors.take(5))
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s4),
            child: Container(
              width: 6,
              height: 6,
              color: AppColors.fromHex(hex),
            ),
          ),
        const SizedBox(width: AppSpacing.s4),
        const _Chevron(),
      ],
    );
  }
}

class _SecurityCard extends ConsumerWidget {
  const _SecurityCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasPin = ref.watch(pinControllerProvider) == true;
    final autoLock = ref.watch(autoLockControllerProvider);
    var first = true;
    SettingsRow row({
      required IconData icon,
      required String title,
      Widget? trailing,
      VoidCallback? onTap,
      bool dimmed = false,
      Color? iconColor,
      Color? titleColor,
    }) {
      final divider = !first;
      first = false;
      return SettingsRow(
        icon: icon,
        title: title,
        trailing: trailing,
        onTap: onTap,
        dimmed: dimmed,
        iconColor: iconColor,
        titleColor: titleColor,
        showDivider: divider,
      );
    }

    return AppCard(
      child: Column(
        children: [
          if (hasPin)
            row(
              icon: Pixel.lock,
              title: 'Lock App',
              iconColor: AppColors.primary,
              trailing: const _Chevron(),
              onTap: () => ref.read(authControllerProvider.notifier).lock(),
            ),
          if (hasPin)
            row(
              icon: Pixel.clock,
              title: 'Auto-lock',
              trailing: _ValueDropdown(autoLock.label),
              onTap: () => _pickAutoLock(context, ref),
            ),
          row(
            icon: Pixel.lock,
            title: 'Reset PIN',
            iconColor: AppColors.expense,
            titleColor: AppColors.expense,
            trailing: const _Chevron(),
            onTap: () => _resetPin(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAutoLock(BuildContext context, WidgetRef ref) {
    return showAppBottomSheet<void>(
      context: context,
      builder: (_) => const AppBottomSheetFrame(
        docked: true,
        title: 'Auto-lock',
        child: _AutoLockOptions(),
      ),
    );
  }

  Future<void> _resetPin(BuildContext context, WidgetRef ref) async {
    final confirmed = await showAppConfirm(
      context,
      title: 'Reset PIN?',
      message:
          'Your current PIN will be removed. '
          'You\'ll be asked to create a new one.',
      confirmLabel: 'Reset',
      confirmVariant: AppButtonVariant.danger,
      icon: Pixel.lock,
    );
    if (!confirmed) return;
    await ref.read(pinControllerProvider.notifier).clearPin();
  }
}

/// Daftar pilihan auto-lock; memilih langsung menyimpan dan menutup sheet.
class _AutoLockOptions extends ConsumerWidget {
  const _AutoLockOptions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(autoLockControllerProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final option in AutoLockOption.values)
          _OptionTile(
            label: option.label,
            selected: option == current,
            selectedKey: const Key('auto-lock-selected'),
            onTap: () async {
              final navigator = Navigator.of(context);
              await ref
                  .read(autoLockControllerProvider.notifier)
                  .select(option);
              navigator.pop();
            },
          ),
      ],
    );
  }
}
