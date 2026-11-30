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

/// The login screen - email/password form wired to [authProvider].
/// Router redirect handles navigating to `/home` once login succeeds.
class LoginScreen extends ConsumerStatefulWidget {
  /// Creates a [LoginScreen].
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    // If the user was signed out because the session expired, say so once.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(authProvider).sessionExpired) {
        AppSnackbar.showWarning(
          context,
          AppLocalizations.of(context).sessionExpired,
        );
        ref.read(authProvider.notifier).clearSessionExpired();
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!ensureOnline(context, ref)) return;

    await ref.read(authProvider.notifier).login(
          _emailController.text.trim(),
          _passwordController.text,
        );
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
            padding: const EdgeInsets.all(24),
            child: AppStaggeredColumn(
              children: [
                AuthHeader(
                  icon: Icons.lock_rounded,
                  title: l10n.loginTitle,
                  subtitle: l10n.loginSubtitle,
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
                        SizedBox(height: config.spacing.lg),
                        AppButton(
                          variant: AppButtonVariant.gradient,
                          label: l10n.signIn,
                          isLoading: authState.isLoading,
                          onPressed: _submit,
                        ),
                        SizedBox(height: config.spacing.sm),
                        AppButton(
                          label: l10n.forgotPassword,
                          variant: AppButtonVariant.text,
                          onPressed: () => context.push('/forgot-password'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.noAccount,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                SizedBox(height: config.spacing.sm),
                AppButton(
                  label: l10n.signUp,
                  variant: AppButtonVariant.outlined,
                  onPressed: () => context.push('/sign-up'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
