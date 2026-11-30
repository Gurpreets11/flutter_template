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

/// The forgot-password screen - asks for an email, then shows a
/// confirmation state once the reset link has been requested.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  /// Creates a [ForgotPasswordScreen].
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!ensureOnline(context, ref)) return;

    final success = await ref
        .read(authProvider.notifier)
        .sendPasswordReset(email: _emailController.text.trim());

    if (success && mounted) setState(() => _sent = true);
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
                  icon: Icons.lock_reset_rounded,
                  title: l10n.forgotPasswordTitle,
                  subtitle: l10n.forgotPasswordSubtitle,
                ),
                const SizedBox(height: 28),
                AppSoftCard(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _sent
                        ? _SentState(l10n: l10n)
                        : Form(
                            key: _formKey,
                            child: Column(
                              key: const ValueKey('form'),
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AppTextField(
                                  label: l10n.emailLabel,
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  prefixIcon: Icons.email_outlined,
                                  validator: FormValidators.email(l10n),
                                ),
                                SizedBox(height: config.spacing.lg),
                                AppButton(
                                  variant: AppButtonVariant.gradient,
                                  label: l10n.sendResetLink,
                                  isLoading: authState.isLoading,
                                  onPressed: _submit,
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SentState extends StatelessWidget {
  const _SentState({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      key: const ValueKey('sent'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(Icons.mark_email_read_rounded, size: 56, color: scheme.secondary),
        const SizedBox(height: 16),
        Text(
          l10n.resetLinkSent,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.resetLinkSentBody,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        AppButton(
          label: l10n.backToLogin,
          variant: AppButtonVariant.outlined,
          onPressed: () => context.go('/login'),
        ),
      ],
    );
  }
}
