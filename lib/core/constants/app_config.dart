/// Configuración central de la aplicación.
///
/// Sustituye [supabaseUrl] y [supabaseAnonKey] con tus credenciales de Supabase.
/// Nunca uses la `service_role` key en el cliente.
class AppConfig {
  AppConfig._();

  static const String appName = 'Verbally';
  static const String appTagline = 'Aprende inglés jugando';

  static const String supabaseUrl = 'https://hrlssznmycuvxougbggf.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_3z_et_2f0E8bNEy_ziuVCw_CgtJFhPD';

  /// Deep link que registra la app para completar el login/confirmación de
  /// email. Debe coincidir con el "Redirect URL" configurado en Supabase
  /// (Authentication > URL Configuration). En web se muestra un aviso
  /// adicional porque el scheme nativo no aplica.
  static const String supabaseDeepLink = 'verbally://login';

  /// true si en Supabase está activada la confirmación de correo
  /// (Authentication > Providers > Email > Confirm email).
  static const bool emailConfirmationEnabled = true;

  static const int totalVerbs = 200;
  static const int xpPerCorrect = 10;
  static const int xpPerRound = 50;
  static const int xpPerLevelCompleted = 200;
  static const int masteryThreshold = 80;
}
