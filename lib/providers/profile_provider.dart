import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verb_master/models/app_user.dart';
import 'package:verb_master/services/auth_service.dart';
import 'package:verb_master/services/database_service.dart';
import 'package:verb_master/services/supabase_service.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService(SupabaseService.client);
});

/// Estado del perfil: null mientras carga, AppUser si está cargado.
final currentUserProvider =
    AsyncNotifierProvider<CurrentUserNotifier, AppUser?>(CurrentUserNotifier.new);

class CurrentUserNotifier extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    final auth = ref.watch(authServiceProvider);
    // Se reconstruye automáticamente al cambiar de cuenta (login/registro/logout),
    // siempre leyendo el perfil del usuario ACTUAL y no uno cacheado.
    ref.watch(authSessionProvider);
    if (!auth.isLoggedIn) return null;
    final db = ref.watch(databaseServiceProvider);
    final uid = auth.userId!;
    final user = await db.fetchProfile(uid);
    if (user == null) {
      // A veces el trigger no ha creado el perfil todavía; creamos uno por defecto.
      await db.ensureProfile(uid, email: auth.currentUser?.email);
    }
    return await db.fetchProfile(uid);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async => ref.read(currentUserProvider.future));
  }

  Future<void> applyUpdates(Map<String, dynamic> updates) async {
    final current = state.value;
    if (current == null) return;
    final auth = ref.read(authServiceProvider);
    final db = ref.read(databaseServiceProvider);
    await db.updateProfile(auth.userId!, updates);
    state = AsyncData(current.copyWith(
      name: updates['name'] ?? current.name,
      avatarUrl: updates['avatar_url'] ?? current.avatarUrl,
      country: updates['country'] ?? current.country,
      birthDate: updates['birth_date'] ?? current.birthDate,
      xp: updates['xp'] ?? current.xp,
      currentLevel: updates['current_level'] ?? current.currentLevel,
      streak: updates['streak'] ?? current.streak,
      tutorialCompleted:
          updates['tutorial_completed'] ?? current.tutorialCompleted,
    ));
  }
}
