import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:verb_master/models/achievement.dart';
import 'package:verb_master/models/app_user.dart';
import 'package:verb_master/models/level.dart';
import 'package:verb_master/models/user_verb_progress.dart';
import 'package:verb_master/models/verb.dart';

/// Errores amigables para la capa de datos.
class DataException implements Exception {
  final String message;
  const DataException(this.message);

  @override
  String toString() => message;
}

/// Acceso a la base de datos (repositorios consultan Supabase aquí).
class DatabaseService {
  final SupabaseClient _client;

  DatabaseService(this._client);

  // ===================== PERFIL =====================

  Future<AppUser?> fetchProfile(String userId) async {
    try {
      final res = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (res == null) return null;
      return AppUser.fromMap(res);
    } catch (e) {
      throw DataException(
          'No pudimos cargar tu perfil. Detalle: ${e.toString()}');
    }
  }

  /// Garantiza que el perfil exista (fallback si el trigger aún no corrió).
  Future<void> ensureProfile(String userId, {String? email}) async {
    try {
      final existing =
          await _client.from('profiles').select('id').eq('id', userId).maybeSingle();
      if (existing != null) return;
      await _client.from('profiles').insert({
        'id': userId,
        'name': '',
        'email': email,
        'xp': 0,
        'current_level': 1,
        'streak': 0,
        'tutorial_completed': false,
      });
    } catch (_) {
      // Si falla, el trigger se encargará o se reintentará más adelante.
    }
  }

  Future<void> updateProfile(String userId, Map<String, dynamic> updates) async {
    try {
      await _client.from('profiles').update(updates).eq('id', userId);
    } catch (_) {
      throw const DataException('No pudimos guardar los cambios.');
    }
  }

  // ===================== VERBOS =====================

  Future<List<Verb>> fetchVerbs() async {
    try {
      final res = await _client
          .from('verbs')
          .select()
          .order('difficulty', ascending: true);
      return (res as List)
          .map((e) => Verb.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      throw const DataException(
          'No pudimos cargar los verbos. Comprueba tu conexión.');
    }
  }

  // ===================== NIVELES =====================

  Future<List<Level>> fetchLevels(String userId) async {
    try {
      // Todos los niveles (LEFT JOIN efectivo: se devuelven aunque el usuario
      // no tenga registro en user_levels, para que un usuario nuevo vea el
      // Nivel 1 desbloqueado y pueda empezar a jugar).
      final allLevels = (await _client.from('levels').select('*')) as List;

      // Progreso del usuario por nivel (puede estar vacío para usuarios nuevos).
      final userLevels = (await _client
          .from('user_levels')
          .select('level_id, progress, completed')
          .eq('user_id', userId)) as List;
      final userLevelById = <String, Map<String, dynamic>>{
        for (final r in userLevels)
          r['level_id'].toString(): Map<String, dynamic>.from(r),
      };

      // Conteo de verbos por nivel (acumulativo).
      final levelCondition = (await _client
              .from('level_verbs')
              .select('level_id, verbs!inner(id)'))
          as List;

      final countByLevel = <String, int>{};
      for (final r in levelCondition) {
        final levelId = r['level_id'].toString();
        countByLevel[levelId] = (countByLevel[levelId] ?? 0) + 1;
      }

      // Cuántos verbos NUEVOS introduce cada nivel (difficulty == level_number).
      final difficultyRows = (await _client
              .from('verbs')
              .select('difficulty'))
          as List;
      final newByDifficulty = <int, int>{};
      for (final r in difficultyRows) {
        final d = (r['difficulty'] as num?)?.toInt() ?? 0;
        newByDifficulty[d] = (newByDifficulty[d] ?? 0) + 1;
      }

      final levels = <Level>[];
      bool prevCompleted = false;
      final sorted = allLevels.toList()
        ..sort((a, b) => ((a['level_number'] as num?)?.toInt() ?? 0)
            .compareTo((b['level_number'] as num?)?.toInt() ?? 0));

      for (final r in sorted) {
        final map = Map<String, dynamic>.from(r);
        final userLevel = userLevelById[map['id'].toString()];
        final completed = userLevel?['completed'] == true;
        final progress = (userLevel?['progress'] as num?)?.toInt() ?? 0;
        final lv = (map['level_number'] as num? ?? 0).toInt();

        // Desbloqueado si es el nivel 1, o si el nivel ANTERIOR está
        // completado. Solo desbloquea un nivel a la vez.
        final unlocked = (lv == 1) || prevCompleted;

        levels.add(Level(
          id: map['id'].toString(),
          levelNumber: lv,
          name: map['name']?.toString() ?? '',
          description: map['description']?.toString() ?? '',
          requiredPercentage:
              (map['required_percentage'] as num?)?.toInt() ?? 100,
          verbCount: countByLevel[map['id'].toString()] ?? 0,
          newVerbs: newByDifficulty[lv] ?? 0,
          userProgress: progress,
          completed: completed,
          unlocked: unlocked,
        ));
        prevCompleted = completed;
      }
      return levels;
    } catch (_) {
      throw const DataException(
          'No pudimos cargar los niveles. Comprueba tu conexión.');
    }
  }

  /// Verbos del nivel N (ACUMULATIVO: difficulty <= N).
  /// El nivel N repasa todos los verbos de niveles anteriores y añade
  /// sus 3 verbos nuevos (los de difficulty == N).
  Future<List<Verb>> fetchVerbsForLevel(int levelNumber) async {
    try {
      final res = await _client
          .from('verbs')
          .select()
          .lte('difficulty', levelNumber)
          .order('difficulty', ascending: true);
      return (res as List)
          .map((e) => Verb.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      throw const DataException(
          'No pudimos cargar los verbos de este nivel.');
    }
  }

  // ===================== PROGRESO DEL USUARIO =====================

  Future<List<UserVerbProgress>> fetchUserProgress(String userId) async {
    try {
      final res = await _client
          .from('user_progress')
          .select()
          .eq('user_id', userId);
      return (res as List)
          .map((e) => UserVerbProgress.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      throw const DataException('No pudimos cargar tu progreso.');
    }
  }

  Future<void> upsertUserProgress(UserVerbProgress progress) async {
    try {
      await _client.from('user_progress').upsert({
        'user_id': progress.userId,
        'verb_id': progress.verbId,
        'attempts': progress.attempts,
        'correct_answers': progress.correctAnswers,
        'incorrect_answers': progress.incorrectAnswers,
        'mastery_percentage': progress.mastery,
        'last_practiced': progress.lastPracticed?.toIso8601String(),
        'mastered': progress.mastered,
      }, onConflict: 'user_id,verb_id');
    } catch (_) {
      throw const DataException('No pudimos guardar tu progreso.');
    }
  }

  // ===================== NIVELES DEL USUARIO =====================

  Future<void> upsertUserLevel({
    required String userId,
    required String levelId,
    required int progress,
    required bool completed,
  }) async {
    try {
      await _client.from('user_levels').upsert({
        'user_id': userId,
        'level_id': levelId,
        'progress': progress,
        'completed': completed,
        'completed_at': completed
            ? DateTime.now().toIso8601String()
            : null,
      }, onConflict: 'user_id,level_id');
    } catch (_) {
      throw const DataException('No pudimos guardar el nivel.');
    }
  }

  // ===================== LOGROS =====================

  Future<List<Achievement>> fetchAchievements(String userId) async {
    try {
      final res = await _client
          .from('achievements')
          .select('*, user_achievements!left(achievement_id, unlocked_at)')
          .eq('user_achievements.user_id', userId);
      return (res as List).map((e) {
        final map = Map<String, dynamic>.from(e);
        final ua = map['user_achievements'] as List?;
        final unlocked = ua != null && ua.isNotEmpty;
        return Achievement.fromMap({
          ...map,
          'unlocked': unlocked,
          'unlocked_at': unlocked && ua.isNotEmpty
              ? (ua.first as Map)['unlocked_at']
              : null,
        });
      }).toList();
    } catch (_) {
      throw const DataException('No pudimos cargar los logros.');
    }
  }

  Future<void> unlockAchievement({
    required String userId,
    required String achievementId,
  }) async {
    try {
      // upsert con ignoreDuplicates -> ON CONFLICT DO NOTHING.
      // Solo exige permiso/política INSERT (ya existentes); el upsert normal
      // (merge) requería además UPDATE, y con RLS activo fallaba en silencio.
      await _client.from('user_achievements').upsert({
        'user_id': userId,
        'achievement_id': achievementId,
        'unlocked_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id,achievement_id', ignoreDuplicates: true);
    } catch (_) {
      throw const DataException('No pudimos guardar el logro.');
    }
  }

  // ===================== RANKING =====================

  Future<List<Map<String, dynamic>>> fetchLeaderboard({int limit = 50}) async {
    try {
      final res = await _client
          .rpc('get_leaderboard', params: {'limit_rows': limit});
      return (res as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      throw const DataException(
          'No pudimos cargar el ranking. Comprueba tu conexión.');
    }
  }

  /// Leaderboard completo (todos los usuarios ordenados por XP).
  ///
  /// Trae la misma información que [fetchLeaderboard] pero sin límite, para
  /// mostrar el ranking global completo en la pantalla "Ver más".
  Future<List<Map<String, dynamic>>> fetchFullLeaderboard() async {
    try {
      final res = await _client.rpc('get_leaderboard', params: {
        'limit_rows': 10000,
      });
      return (res as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      throw const DataException(
          'No pudimos cargar el ranking. Comprueba tu conexión.');
    }
  }

  /// Posición del usuario en el ranking global.
  Future<int> fetchUserRank(String userId) async {
    try {
      final all = await _client
          .from('profiles')
          .select('id, xp')
          .order('xp', ascending: false);
      final list = all as List;
      for (final (i, r) in list.indexed) {
        if (Map<String, dynamic>.from(r)['id'] == userId) return i + 1;
      }
      return list.length + 1;
    } catch (_) {
      return 0;
    }
  }

  // ===================== ACTIVIDAD DIARIA =====================

  Future<void> recordDailyActivity({
    required String userId,
    required int xpEarned,
    required int exercisesCompleted,
    required int studySeconds,
  }) async {
    try {
      final today = DateTime.now();
      final dateStr =
          '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      await _client.rpc('increment_daily_activity', params: {
        'p_user_id': userId,
        'p_date': dateStr,
        'p_xp': xpEarned,
        'p_exercises': exercisesCompleted,
        'p_seconds': studySeconds,
      });
    } catch (_) {
      // fallback: insert directo si la función no existe
      try {
        final today = DateTime.now();
        final dateStr =
            '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
        final existing = await _client
            .from('daily_activity')
            .select('id, xp_earned, exercises_completed, study_seconds')
            .eq('user_id', userId)
            .eq('activity_date', dateStr)
            .maybeSingle();
        if (existing == null) {
          await _client.from('daily_activity').insert({
            'user_id': userId,
            'activity_date': dateStr,
            'xp_earned': xpEarned,
            'exercises_completed': exercisesCompleted,
            'study_seconds': studySeconds,
          });
        } else {
          await _client.from('daily_activity').update({
            'xp_earned': ((existing['xp_earned'] as num?)?.toInt() ?? 0) +
                xpEarned,
            'exercises_completed':
                ((existing['exercises_completed'] as num?)?.toInt() ?? 0) +
                    exercisesCompleted,
            'study_seconds':
                ((existing['study_seconds'] as num?)?.toInt() ?? 0) + studySeconds,
          }).eq('id', existing['id']);
        }
      } catch (_) {}
    }
  }

  /// Días consecutivos de actividad (racha).
  Future<int> fetchStreak(String userId) async {
    try {
      final res = await _client
          .from('daily_activity')
          .select('activity_date')
          .eq('user_id', userId)
          .order('activity_date', ascending: false)
          .limit(30);
      final dates = (res as List)
          .map((e) => DateTime.parse(e['activity_date'].toString()))
          .toList();
      return _computeStreak(dates);
    } catch (_) {
      return 0;
    }
  }

  /// Días distintos en total en los que el usuario ha estudiado.
  Future<int> fetchStudyDays(String userId) async {
    try {
      final res = await _client
          .from('daily_activity')
          .select('activity_date')
          .eq('user_id', userId);
      final days = (res as List)
          .map((e) => e['activity_date'].toString().substring(0, 10))
          .toSet();
      return days.length;
    } catch (_) {
      return 0;
    }
  }

  int _computeStreak(List<DateTime> dates) {
    if (dates.isEmpty) return 0;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    // Si no hay actividad hoy ni ayer, la racha es 0 (o solo cuenta días pasados).
    final set = dates.map((d) => DateTime(d.year, d.month, d.day)).toSet();
    int streak = 0;
    var day = todayDate;
    if (!set.contains(day)) {
      // Una racha "activa" requiere actividad hoy; si no, miramos ayer.
      day = todayDate.subtract(const Duration(days: 1));
    }
    while (set.contains(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  // ===================== RESET =====================

  Future<void> resetProgress(String userId) async {
    try {
      // Usa la función RPC 'reset_user_progress' (creada en Supabase),
      // que tiene permisos para borrar las filas del usuario con seguridad.
      await _client.rpc('reset_user_progress', params: {
        'p_user_id': userId,
      });
      await _client.from('profiles').update({
        'xp': 0,
        'current_level': 1,
        'streak': 0,
        'tutorial_completed': false,
      }).eq('id', userId);
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('should be declared') ||
          msg.contains('not found') ||
          msg.contains('pgrst')) {
        throw const DataException(
            'La función de reinicio no está lista. Reinicia la app o actualiza Supabase.');
      }
      throw const DataException('No pudimos reiniciar tu progreso.');
    }
  }
}
