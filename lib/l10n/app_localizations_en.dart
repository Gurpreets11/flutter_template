// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get signUpTitle => 'Create account';

  @override
  String get signUpSubtitle => 'Join us in a few quick steps';

  @override
  String get nameLabel => 'Full name';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get createAccount => 'Create account';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get signIn => 'Sign in';

  @override
  String get noAccount => 'New here?';

  @override
  String get signUp => 'Sign up';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Reset password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email and we\'ll send you a reset link';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get resetLinkSent => 'Check your inbox';

  @override
  String get resetLinkSentBody =>
      'If an account exists for that email, a reset link is on its way.';

  @override
  String get backToLogin => 'Back to sign in';

  @override
  String get errRequired => 'This field is required';

  @override
  String get errInvalidEmail => 'Enter a valid email address';

  @override
  String get errPasswordMismatch => 'Passwords don\'t match';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get onboarding1Title => 'Welcome';

  @override
  String get onboarding1Body =>
      'A clean, ready-to-use starting point for your next app.';

  @override
  String get onboarding2Title => 'Stay in sync';

  @override
  String get onboarding2Body =>
      'Your data stays up to date across every screen and session.';

  @override
  String get onboarding3Title => 'Make it yours';

  @override
  String get onboarding3Body =>
      'Pick a theme, adjust the text size and set things up your way.';

  @override
  String get homeGreeting => 'Hello there';

  @override
  String get homeSubtitle => 'Here\'s what\'s happening today';

  @override
  String get noInternet => 'No internet connection';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get logoutTitle => 'Log out?';

  @override
  String get logoutMessage => 'You\'ll need to sign in again to continue.';

  @override
  String get logoutConfirm => 'Log out';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to continue';

  @override
  String get accountCreated => 'Account created. Please sign in.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage =>
      'The page you\'re looking for doesn\'t exist or has moved.';

  @override
  String get goHome => 'Go home';

  @override
  String get navHome => 'Home';

  @override
  String get navProfile => 'Profile';

  @override
  String get navSettings => 'Settings';

  @override
  String errPasswordRules(int minLength) {
    return 'Password must be at least $minLength characters and include a letter and a number.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionAccount => 'Account';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionNotifications => 'Notifications';

  @override
  String get sectionSupport => 'Support';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get updatePassword => 'Update password';

  @override
  String get passwordUpdated => 'Password updated.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete account?';

  @override
  String get deleteAccountMessage =>
      'This permanently deletes your account and data. This can\'t be undone.';

  @override
  String get deleteAccountConfirm => 'Delete';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get fontSizeLabel => 'Font size';

  @override
  String get fontSmall => 'Small';

  @override
  String get fontMedium => 'Medium';

  @override
  String get fontLarge => 'Large';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get pushNotifications => 'Push notifications';

  @override
  String get contactUs => 'Contact us';

  @override
  String contactMessage(String email) {
    return 'Reach us at $email for help or feedback.';
  }

  @override
  String get aboutUs => 'About us';

  @override
  String aboutTitle(String appName) {
    return 'About $appName';
  }

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get versionUnavailable => 'Version information unavailable.';

  @override
  String appNameVersion(String appName, String version) {
    return '$appName v$version';
  }

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get termsOfService => 'Terms of service';

  @override
  String get couldNotOpenLink => 'Couldn\'t open the link.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get noProfileTitle => 'No profile to show';

  @override
  String get noProfileMessage => 'Sign in to view your profile.';

  @override
  String get rateApp => 'Rate this app';

  @override
  String get sessionExpired => 'Your session expired. Please sign in again.';
}
