import 'package:flutter_template/core/utils/form_validators.dart';
import 'package:flutter_template/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = AppLocalizationsEn();

  group('required', () {
    final validate = FormValidators.required(l10n);

    test('rejects empty and missing values', () {
      expect(validate(null), l10n.errRequired);
      expect(validate(''), l10n.errRequired);
    });

    test('accepts any text', () {
      expect(validate('Jane'), isNull);
    });
  });

  group('email', () {
    final validate = FormValidators.email(l10n);

    test('rejects empty and malformed addresses', () {
      expect(validate(''), l10n.errRequired);
      expect(validate('not-an-email'), l10n.errInvalidEmail);
    });

    test('accepts a valid address', () {
      expect(validate('jane@example.com'), isNull);
    });
  });

  group('password', () {
    final validate = FormValidators.password(l10n);

    test('rejects empty, short and letters-only passwords', () {
      expect(validate(''), l10n.errRequired);
      expect(validate('abc1'), isNotNull);
      expect(validate('abcdefgh'), isNotNull);
    });

    test('accepts letters and numbers of sufficient length', () {
      expect(validate('password1'), isNull);
    });
  });

  group('confirmPassword', () {
    final validate = FormValidators.confirmPassword(l10n, () => 'password1');

    test('rejects a different value', () {
      expect(validate('password2'), l10n.errPasswordMismatch);
    });

    test('accepts the same value', () {
      expect(validate('password1'), isNull);
    });
  });
}
