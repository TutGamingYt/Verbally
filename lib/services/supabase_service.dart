import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:verb_master/core/constants/app_config.dart';

/// Punto único de acceso al cliente de Supabase.
class SupabaseService {
  SupabaseService._();

  static SupabaseClient get client => Supabase.instance.client;
  static SupabaseClient? _instance;

  /// Inicializa la conexión con Supabase (se llama en main).
  ///
  /// Usamos [AuthFlowType.pkce] para que el enlace de confirmación de email
  /// (deep link) complete la sesión automáticamente al abrirse en la app.
  static Future<void> init() async {
    if (_instance != null) return;
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        autoRefreshToken: true,
        persistSession: true,
        detectSessionInUri: true,
      ),
    );
    _instance = client;
  }
}
