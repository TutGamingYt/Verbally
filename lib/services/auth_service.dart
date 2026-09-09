import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:verb_master/services/supabase_service.dart';

/// Errores amigables para la UI (nunca se muestran errores técnicos).s
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
}

/// Servicio de autenticación con Supabase Auth (correo y contraseña).
class AuthService {
  final SupabaseClient _client;

  AuthService(this._client);

  AuthService.fromSupabase() : _client = SupabaseService.client;

  /// Sesión actual (o null).
  Session? get currentSession => _client.auth.currentSession;

  /// Stream de cambios de autenticación.
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  User? get currentUser => _client.auth.currentUser;

  bool get isLoggedIn => _client.auth.currentUser != null;

  String? get userId => _client.auth.currentUser?.id;

  /// Registro con correo y contraseña.
  /// Devuelve el id del usuario creado.
  Future<String> signUpWithEmail({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      // Con confirmación de correo activada, `signUp` no reemplaza la sesión.
      // Si ya hay otra cuenta activa, cerramos esa sesión para no mezclar datos.
      if (isLoggedIn) {
        await signOut();
      }
      final res = await _client.auth.signUp(
        email: email,
        password: password,
        data: name != null ? {'name': name, 'full_name': name} : null,
      );
      if (res.user == null) {
        throw const AuthException(
            'No pudimos crear tu cuenta. Comprueba tu conexión e inténtalo de nuevo.');
      }
      return res.user!.id;
    } on AuthException {
      rethrow;
    } catch (e) {
      final msg = _friendlyAuthError(e);
      throw AuthException(msg);
    }
  }

  /// Inicio de sesión con correo y contraseña.
  Future<void> signInWithEmail(String email, String password) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      throw AuthException(_friendlyAuthError(e));
    }
  }

  /// Comprueba si la sesión sigue activa.
  Future<bool> checkSession() async {
    try {
      final session = _client.auth.currentSession;
      return session != null;
    } catch (_) {
      return false;
    }
  }

  /// Cierra la sesión.
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Envía un correo de recuperación de contraseña.
  Future<void> sendPasswordReset(String email) async {
    try {
      await _client.auth
          .resetPasswordForEmail(email, redirectTo: null);
    } catch (e) {
      throw AuthException(_friendlyAuthError(e));
    }
  }

  /// Traduce errores de Supabase a mensajes amigables.
  String _friendlyAuthError(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('invalid login credentials') ||
        msg.contains('invalid credentials') ||
        msg.contains('password')) {
      return 'Correo o contraseña incorrectos.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Confirma tu correo antes de iniciar sesión.';
    }
    if (msg.contains('user already registered') ||
        msg.contains('already registered') ||
        msg.contains('duplicate') ||
        msg.contains('already exists')) {
      return 'Ya existe una cuenta con este correo.';
    }
    if (msg.contains('email')) {
      return 'Introduce un correo válido.';
    }
    if (msg.contains('network') || msg.contains('socket') || msg.contains('timeout')) {
      return 'Sin conexión. Comprueba tu internet e inténtalo de nuevo.';
    }
    return 'Ha ocurrido un error. Inténtalo de nuevo.';
  }
}

/// Proveedor Riverpod del servicio de autenticación.
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService.fromSupabase();
});

/// Estado de la sesión para la UI.
enum AuthStatus { unknown, signedOut, signedIn }

final authStatusProvider =
    StateNotifierProvider<AuthStatusNotifier, AuthStatus>((ref) {
  final service = ref.watch(authServiceProvider);
  return AuthStatusNotifier(service);
});

class AuthStatusNotifier extends StateNotifier<AuthStatus> {
  final AuthService _service;
  AuthStatusNotifier(this._service) : super(AuthStatus.unknown) {
    _listen();
  }

  void _listen() {
    _service.authStateChanges.listen((authState) {
      final session = authState.session;
      if (session != null) {
        state = AuthStatus.signedIn;
      } else {
        state = AuthStatus.signedOut;
      }
    });
  }
}

/// Sesión actual emitida como estado (null si cerraste sesión).
/// Los providers que dependen de él se reconstruyen al cambiar de cuenta,
/// garantizando que cada usuario vea SOLO sus datos.
final authSessionProvider =
    StateNotifierProvider<AuthSessionNotifier, Session?>((ref) {
  final service = ref.watch(authServiceProvider);
  return AuthSessionNotifier(service);
});

class AuthSessionNotifier extends StateNotifier<Session?> {
  final AuthService _service;
  AuthSessionNotifier(this._service) : super(_service.currentSession) {
    _service.authStateChanges.listen((authState) {
      state = authState.session;
    });
  }
}
