import 'package:verb_master/services/database_service.dart';
import 'package:verb_master/services/supabase_service.dart';

/// Repositorio que gestiona el perfil del usuario.
class ProfileRepository {
  final DatabaseService _db;
  ProfileRepository(this._db);

  factory ProfileRepository.fromSupabase() =>
      ProfileRepository(DatabaseService(SupabaseService.client));
}
