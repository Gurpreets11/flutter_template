import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/form_validators.dart';
import '../../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../utils/auth_error_listener.dart';

/// The change-password screen - current/new/confirm password fields
/// wired to [authProvider.changePassword].
class ChangePasswordScreen extends ConsumerStatefulWidget {
  /// Creates a [ChangePasswordScreen].
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final successMessage = AppLocalizations.of(context).passwordUpdated;

    final success = await ref.read(authProvider.notifier).changePassword(
          currentPassword: _currentPasswordController.text,
          newPassword: _newPasswordController.text,
        );

    if (success && mounted) {
      AppSnackbar.showSuccess(context, successMessage);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = AppThemeScope.of(context);
    final authState = ref.watch(authProvider);
    listenForAuthErrors(context, ref);

    return Scaffold(
      appBar: AppCommonBar(title: l10n.changePassword),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(config.spacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l10n.currentPassword,
                  controller: _currentPasswordController,
                  obscureText: true,
                  prefixIcon: Icons.lock_outline,
                  validator: FormValidators.required(l10n),
                ),
                SizedBox(height: config.spacing.sm),
                AppTextField(
                  label: l10n.newPassword,
                  controller: _newPasswordController,
                  obscureText: true,
                  prefixIcon: Icons.lock_reset_outlined,
                  validator: FormValidators.password(l10n),
                ),
                SizedBox(height: config.spacing.sm),
                AppTextField(
                  label: l10n.confirmNewPassword,
                  controller: _confirmPasswordController,
                  obscureText: true,
                  prefixIcon: Icons.lock_reset_outlined,
                  validator: FormValidators.confirmPassword(
                    l10n,
                    () => _newPasswordController.text,
                  ),
                ),
                SizedBox(height: config.spacing.lg),
                AppButton(
                  label: l10n.updatePassword,
                  isLoading: authState.isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
