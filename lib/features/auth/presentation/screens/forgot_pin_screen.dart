import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_spacing.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/theme/app_theme.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_card.dart';
import 'package:coinsole/core/widgets/app_field_label.dart';
import 'package:coinsole/features/auth/presentation/controllers/pin_controller.dart';
import 'package:pixelarticons/pixel.dart';

class ForgotPinScreen extends ConsumerStatefulWidget {
  const ForgotPinScreen({super.key, this.onSuccess});

  final VoidCallback? onSuccess;

  @override
  ConsumerState<ForgotPinScreen> createState() => _ForgotPinScreenState();
}

class _ForgotPinScreenState extends ConsumerState<ForgotPinScreen> {
  static const _confirmWord = 'DELETE';

  static const _erasedPoints = [
    'All transactions, accounts, budgets and salary periods on this device',
    'Your PIN, so you can create a new one',
    'Google Sheets backup connection; files already in Drive stay safe',
  ];

  final _controller = TextEditingController();
  bool _submitting = false;
  String? _error;

  bool get _canSubmit => _controller.text == _confirmWord && !_submitting;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(pinControllerProvider.notifier).resetForgottenPin();
      if (!mounted) return;
      widget.onSuccess?.call();
    } catch (e) {
      if (!mounted) return;
      debugPrint('resetForgottenPin failed: $e');
      setState(() => _error = "Couldn't erase your data. Please try again.");
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_submitting,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            style: AppTheme.pressStyle(AppColors.textPrimary),
            icon: const Icon(Pixel.arrowleft),
            onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: AppSpacing.screenAll,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Pixel.warningbox,
                  size: 40,
                  color: AppColors.expense,
                ),
                SizedBox(height: AppSpacing.s16),
                Text(
                  'Erase data & reset PIN?',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.screenTitle,
                ),
                SizedBox(height: AppSpacing.s4),
                Text(
                  'Permanent action · Cannot be undone',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.meta,
                ),
                SizedBox(height: AppSpacing.s20),
                AppCard(
                  padding: AppSpacing.card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'WHAT WILL BE ERASED',
                        style: AppTextStyles.overlineSm.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      SizedBox(height: AppSpacing.s12),
                      for (final point in _erasedPoints) _ErasedPoint(point),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.section),
                const AppFieldLabel('TYPE DELETE TO CONFIRM'),
                TextField(
                  controller: _controller,
                  textCapitalization: TextCapitalization.characters,
                  enabled: !_submitting,
                  onChanged: (_) => setState(() {}),
                ),
                if (_error != null) ...[
                  SizedBox(height: AppSpacing.s8),
                  Text(
                    _error!,
                    style: AppTextStyles.bodyNormal.copyWith(
                      color: AppColors.expense,
                    ),
                  ),
                ],
                SizedBox(height: AppSpacing.section),
                AppButton(
                  label: 'Erase & Reset PIN',
                  variant: AppButtonVariant.danger,
                  isFullWidth: true,
                  isLoading: _submitting,
                  onPressed: _canSubmit ? _submit : null,
                ),
                SizedBox(height: AppSpacing.s12),
                AppButton(
                  label: 'Cancel · Keep my data',
                  variant: AppButtonVariant.secondary,
                  isFullWidth: true,
                  onPressed: _submitting
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErasedPoint extends StatelessWidget {
  const _ErasedPoint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5, right: AppSpacing.s10),
            child: Container(width: 6, height: 6, color: AppColors.expense),
          ),
          Expanded(
            child: Text(text, style: AppTextStyles.bodySecondary),
          ),
        ],
      ),
    );
  }
}
