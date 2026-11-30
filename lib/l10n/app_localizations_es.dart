// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get signUpTitle => 'Crear cuenta';

  @override
  String get signUpSubtitle => 'Únete en unos pocos pasos';

  @override
  String get nameLabel => 'Nombre completo';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get confirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get alreadyHaveAccount => '¿Ya tienes una cuenta?';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get noAccount => '¿Eres nuevo?';

  @override
  String get signUp => 'Regístrate';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get forgotPasswordTitle => 'Restablecer contraseña';

  @override
  String get forgotPasswordSubtitle =>
      'Introduce tu correo y te enviaremos un enlace para restablecerla';

  @override
  String get sendResetLink => 'Enviar enlace';

  @override
  String get resetLinkSent => 'Revisa tu bandeja de entrada';

  @override
  String get resetLinkSentBody =>
      'Si existe una cuenta con ese correo, el enlace va en camino.';

  @override
  String get backToLogin => 'Volver a iniciar sesión';

  @override
  String get errRequired => 'Este campo es obligatorio';

  @override
  String get errInvalidEmail => 'Introduce un correo válido';

  @override
  String get errPasswordMismatch => 'Las contraseñas no coinciden';

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingGetStarted => 'Comenzar';

  @override
  String get onboarding1Title => 'Bienvenido';

  @override
  String get onboarding1Body =>
      'Un punto de partida limpio y listo para tu próxima app.';

  @override
  String get onboarding2Title => 'Siempre al día';

  @override
  String get onboarding2Body =>
      'Tus datos se mantienen actualizados en todas las pantallas y sesiones.';

  @override
  String get onboarding3Title => 'Hazla tuya';

  @override
  String get onboarding3Body =>
      'Elige un tema, ajusta el tamaño del texto y configúrala a tu manera.';

  @override
  String get homeGreeting => 'Hola';

  @override
  String get homeSubtitle => 'Esto es lo que pasa hoy';

  @override
  String get noInternet => 'Sin conexión a internet';

  @override
  String get pressBackAgainToExit => 'Pulsa atrás otra vez para salir';

  @override
  String get logoutTitle => '¿Cerrar sesión?';

  @override
  String get logoutMessage =>
      'Tendrás que iniciar sesión de nuevo para continuar.';

  @override
  String get logoutConfirm => 'Cerrar sesión';

  @override
  String get loginTitle => 'Bienvenido de nuevo';

  @override
  String get loginSubtitle => 'Inicia sesión para continuar';

  @override
  String get accountCreated => 'Cuenta creada. Inicia sesión.';

  @override
  String get notFoundTitle => 'Página no encontrada';

  @override
  String get notFoundMessage =>
      'La página que buscas no existe o se ha movido.';

  @override
  String get goHome => 'Ir al inicio';

  @override
  String get navHome => 'Inicio';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navSettings => 'Ajustes';

  @override
  String errPasswordRules(int minLength) {
    return 'La contraseña debe tener al menos $minLength caracteres e incluir una letra y un número.';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get ok => 'Aceptar';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get sectionAccount => 'Cuenta';

  @override
  String get sectionAppearance => 'Apariencia';

  @override
  String get sectionNotifications => 'Notificaciones';

  @override
  String get sectionSupport => 'Soporte';

  @override
  String get changePassword => 'Cambiar contraseña';

  @override
  String get currentPassword => 'Contraseña actual';

  @override
  String get newPassword => 'Nueva contraseña';

  @override
  String get confirmNewPassword => 'Confirmar nueva contraseña';

  @override
  String get updatePassword => 'Actualizar contraseña';

  @override
  String get passwordUpdated => 'Contraseña actualizada.';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountTitle => '¿Eliminar cuenta?';

  @override
  String get deleteAccountMessage =>
      'Esto elimina tu cuenta y tus datos de forma permanente. No se puede deshacer.';

  @override
  String get deleteAccountConfirm => 'Eliminar';

  @override
  String get themeLabel => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get fontSizeLabel => 'Tamaño de fuente';

  @override
  String get fontSmall => 'Pequeño';

  @override
  String get fontMedium => 'Mediano';

  @override
  String get fontLarge => 'Grande';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageSystem => 'Predeterminado del sistema';

  @override
  String get pushNotifications => 'Notificaciones push';

  @override
  String get contactUs => 'Contáctanos';

  @override
  String contactMessage(String email) {
    return 'Escríbenos a $email para recibir ayuda o enviar comentarios.';
  }

  @override
  String get aboutUs => 'Acerca de nosotros';

  @override
  String aboutTitle(String appName) {
    return 'Acerca de $appName';
  }

  @override
  String versionLabel(String version) {
    return 'Versión $version';
  }

  @override
  String get versionUnavailable => 'Información de versión no disponible.';

  @override
  String appNameVersion(String appName, String version) {
    return '$appName v$version';
  }

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get termsOfService => 'Términos del servicio';

  @override
  String get couldNotOpenLink => 'No se pudo abrir el enlace.';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get noProfileTitle => 'No hay perfil que mostrar';

  @override
  String get noProfileMessage => 'Inicia sesión para ver tu perfil.';

  @override
  String get rateApp => 'Calificar la app';

  @override
  String get sessionExpired => 'Tu sesión expiró. Inicia sesión de nuevo.';
}
