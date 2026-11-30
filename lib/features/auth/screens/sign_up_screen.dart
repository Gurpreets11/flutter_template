import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/network_guard.dart';
import '../../../core/utils/form_validators.dart';
import '../../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../utils/auth_error_listener.dart';
import '../widgets/auth_header.dart';

/// The sign-up screen - name/email/password form wired to
/// [authProvider]. On success it returns to the login screen.
class SignUpScreen extends ConsumerStatefulWidget {
  /// Creates a [SignUpScreen].
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!ensureOnline(context, ref)) return;
    final successMessage = AppLocalizations.of(context).accountCreated;

    final success = await ref.read(authProvider.notifier).signUp(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    if (success && mounted) {
      AppSnackbar.showSuccess(context, successMessage);
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = AppThemeScope.of(context);
    final authState = ref.watch(authProvider);
    listenForAuthErrors(context, ref);

    return Scaffold(
      body: AppGradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: AppStaggeredColumn(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/login'),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                const SizedBox(height: 8),
                AuthHeader(
                  icon: Icons.person_add_alt_1_rounded,
                  title: l10n.signUpTitle,
                  subtitle: l10n.signUpSubtitle,
                ),
                const SizedBox(height: 28),
                AppSoftCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          label: l10n.nameLabel,
                          controller: _nameController,
                          prefixIcon: Icons.person_outline_rounded,
                          validator: FormValidators.required(l10n),
                        ),
                        SizedBox(height: config.spacing.sm),
                        AppTextField(
                          label: l10n.emailLabel,
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icons.email_outlined,
                          validator: FormValidators.email(l10n),
                        ),
                        SizedBox(height: config.spacing.sm),
                        AppTextField(
                          label: l10n.passwordLabel,
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          prefixIcon: Icons.lock_outline,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          validator: FormValidators.password(l10n),
                        ),
                        SizedBox(height: config.spacing.sm),
                        AppTextField(
                          label: l10n.confirmPasswordLabel,
                          controller: _confirmController,
                          obscureText: _obscurePassword,
                          prefixIcon: Icons.lock_reset_outlined,
                          validator: FormValidators.confirmPassword(
                            l10n,
                            () => _passwordController.text,
                          ),
                        ),
                        SizedBox(height: config.spacing.lg),
                        AppButton(
                          variant: AppButtonVariant.gradient,
                          label: l10n.createAccount,
                          isLoading: authState.isLoading,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.alreadyHaveAccount,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                SizedBox(height: config.spacing.sm),
                AppButton(
                  label: l10n.signIn,
                  variant: AppButtonVariant.outlined,
                  onPressed: () => context.go('/login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
