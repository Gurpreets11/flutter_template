import 'package:core_package/core_package.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';

/// Shows a snackbar whenever the auth state reports a new error.
/// Call once from the `build` method of any screen that triggers auth
/// operations (login, sign-up, forgot password).
void listenForAuthErrors(BuildContext context, WidgetRef ref) {
  ref.listen<AuthState>(authProvider, (previous, next) {
    final message = next.errorMessage;
    if (message != null && message != previous?.errorMessage) {
      AppSnackbar.showError(context, message);
    }
  });
}
