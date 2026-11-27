import 'package:core_package/core_package.dart';

import '../../l10n/app_localizations.dart';
import '../constants/app_constants.dart';

/// Form validators with localized messages. Wraps core_package's
/// [Validators] so every form shows its errors in the user's language.
abstract final class FormValidators {
  static Validator required(AppLocalizations l10n) =>
      Validators.required(message: l10n.errRequired);

  static Validator email(AppLocalizations l10n) => Validators.compose([
        required(l10n),
        Validators.email(message: l10n.errInvalidEmail),
      ]);

  static Validator password(AppLocalizations l10n) => Validators.compose([
        required(l10n),
        Validators.password(
          minLength: AppConstants.minPasswordLength,
          message: l10n.errPasswordRules(AppConstants.minPasswordLength),
        ),
      ]);

  static Validator confirmPassword(
    AppLocalizations l10n,
    String? Function() other,
  ) =>
      Validators.compose([
        required(l10n),
        Validators.matches(other, message: l10n.errPasswordMismatch),
      ]);
}
