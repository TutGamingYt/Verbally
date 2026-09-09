import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verb_master/models/achievement.dart';
import 'package:verb_master/models/level.dart';
import 'package:verb_master/models/user_verb_progress.dart';
import 'package:verb_master/models/verb.dart';
import 'package:verb_master/services/database_service.dart';
import 'package:verb_master/services/achievement_service.dart';
import 'package:verb_master/services/auth_service.dart';
import 'package:verb_master/providers/profile_provider.dart';

/// Datos agregados del dashboard.
class DashboardData {
  final List<Level> levels;
  final List<Verb> verbs;
  final List<UserVerbProgress> progress;
  final List<Achievement> achievements;
  final int masteredVerbs;
  final int streak;

  const DashboardData({
    required this.levels,
    required this.verbs,
    required this.progress,
    required this.achievements,
    required this.masteredVerbs,
    required this.streak,
  });

  int get totalVerbs => verbs.length;

  double get overallPercentage => totalVerbs == 0
      ? 0
      : (masteredVerbs / totalVerbs * 100).clamp(0, 100);

  /// Progreso del nivel más alto desbloqueado y aún sin completar.
  /// Así el botón "Jugar Nivel N" avanza cuando se completa el nivel actual.
  Level? get currentLevel {
    for (final l in levels) {
      if (l.unlocked && !l.completed) return l;
    }
    return levels.isEmpty ? null : levels.first;
  }

  int get currentLevelNumber => currentLevel?.levelNumber ?? 1;

  Map<String, UserVerbProgress> get progressMap => {
        for (final p in progress) p.verbId: p,
      };
}

final dashboardProvider =
    FutureProvider.autoDispose<DashboardData>((ref) async {
  final auth = ref.watch(authServiceProvider);
  // Reconstruir al cambiar de cuenta para no mostrar datos de otro usuario.
  ref.watch(authSessionProvider);
  final db = ref.watch(databaseServiceProvider);
  final uid = auth.userId;
  if (uid == null) {
    throw const DataException('No hay sesión activa.');
  }
  final results = await Future.wait([
    db.fetchLevels(uid),
    db.fetchVerbs(),
    db.fetchUserProgress(uid),
    db.fetchAchievements(uid),
    db.fetchStreak(uid),
  ]);
  final levels = results[0] as List<Level>;
  final verbs = results[1] as List<Verb>;
  final progress = results[2] as List<UserVerbProgress>;
  final achievements = results[3] as List<Achievement>;
  final streak = results[4] as int;
  final mastered =
      progress.where((p) => p.mastered).length;

  final dashboard = DashboardData(
    levels: levels,
    verbs: verbs,
    progress: progress,
    achievements: achievements,
    masteredVerbs: mastered,
    streak: streak,
  );

  // Check retroactivo al entrar a la app: desbloquea logros ya alcanzados
  // (p.ej. niveles completados antes de activar el sistema).
  unawaited(
    checkAndUnlockAchievements(
      db: db,
      uid: uid,
      totalXp: ref.read(currentUserProvider).value?.xp ?? 0,
      dashboard: dashboard,
      newlyMastered: 0,
      levelCompleted: false,
      newLevelNumber: dashboard.currentLevelNumber,
      bestAnswerStreak: 0,
      sessionExercises: 0,
      perfectSession: false,
    ).then((unlocked) {
      if (unlocked.isNotEmpty) {
        ref.invalidate(currentUserProvider);
      }
    }),
  );

  return dashboard;
});
