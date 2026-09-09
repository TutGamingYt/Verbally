import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verb_master/core/utils/level_system.dart';
import 'package:verb_master/models/achievement.dart';
import 'package:verb_master/providers/dashboard_provider.dart';
import 'package:verb_master/services/database_service.dart';

/// Evalúa y desbloquea los logros pendientes según el progreso actual,
/// devolviendo la lista de logros recién desbloqueados.
///
/// Se usa tanto al terminar un quiz (con datos de la sesión) como al
/// entrar a la app (check retroactivo con el progreso ya guardado).
Future<List<Achievement>> checkAndUnlockAchievements({
  required DatabaseService db,
  required String uid,
  required int totalXp,
  required DashboardData dashboard,
  required int newlyMastered,
  required bool levelCompleted,
  required int newLevelNumber,
  required int bestAnswerStreak,
  required int sessionExercises,
  required bool perfectSession,
}) async {
  final unlocked = <Achievement>[];
  try {
    final achievements = await db.fetchAchievements(uid);
    final mastered = dashboard.masteredVerbs;
    final streak = dashboard.streak;
    final completedLevels = dashboard.levels
        .where((l) => l.completed)
        .map((l) => l.levelNumber)
        .toSet();
    final exercisesTotal =
        dashboard.progress.fold<int>(0, (a, p) => a + p.attempts) +
            sessionExercises;

    for (final ach in achievements) {
      if (ach.unlocked) continue;
      var studyDays = 0;
      if (ach.requirement.startsWith('days:')) {
        studyDays = await db.fetchStudyDays(uid);
      }
      final triggered = achievementTriggered(
        requirement: ach.requirement,
        levelCompleted: levelCompleted,
        newLevelNumber: newLevelNumber,
        completedLevels: completedLevels,
        masteredTotal: mastered + newlyMastered,
        totalXp: totalXp,
        streak: streak,
        bestAnswerStreak: bestAnswerStreak,
        exercisesTotal: exercisesTotal,
        studyDays: studyDays,
        perfectSession: perfectSession,
      );
      if (triggered) {
        await db.unlockAchievement(userId: uid, achievementId: ach.id);
        final xp = totalXp + ach.xpReward;
        await db.updateProfile(uid, {
          'xp': xp,
          'current_level': LevelSystem.levelForXp(xp),
        });
        unlocked.add(ach);
      }
    }
  } catch (_) {}
  return unlocked;
}

/// Evalúa una condición de logro según su tipo (p.ej. 'level:5',
/// 'verbs:50', 'xp:1000', 'answer_streak:10', 'first_exercise').
/// Acepta también el formato heredado 'level_1'/'verbs_50'/'streak_7'.
bool achievementTriggered({
  required String requirement,
  required bool levelCompleted,
  required int newLevelNumber,
  required Set<int> completedLevels,
  required int masteredTotal,
  required int totalXp,
  required int streak,
  required int bestAnswerStreak,
  required int exercisesTotal,
  required int studyDays,
  required bool perfectSession,
}) {
  String type;
  var n = 0;
  final colon = requirement.indexOf(':');
  if (colon >= 0) {
    type = requirement.substring(0, colon);
    n = int.tryParse(requirement.substring(colon + 1)) ?? 0;
  } else {
    // Formato heredado: 'answer_streak_20' -> type 'answer_streak', n 20.
    final parts = requirement.split('_');
    final lastN = int.tryParse(parts.last);
    if (lastN != null) {
      type = parts.sublist(0, parts.length - 1).join('_');
      n = lastN;
    } else {
      type = requirement;
    }
  }
  switch (type) {
    case 'first_exercise':
      return true;
    case 'perfect_level':
      return perfectSession && levelCompleted;
    case 'level':
      return (levelCompleted && newLevelNumber == n) ||
          completedLevels.contains(n);
    default:
      final limit = n;
      switch (type) {
        case 'verbs':
          return masteredTotal >= limit;
        case 'xp':
          return totalXp >= limit;
        case 'streak':
          return streak >= limit;
        case 'answer_streak':
          return bestAnswerStreak >= limit;
        case 'exercises':
          return exercisesTotal >= limit;
        case 'days':
          return studyDays >= limit;
      }
      return false;
  }
}

/// Logros desbloqueados en la última sesión. La pantalla de resultados lo
/// observa para mostrar las insignias SIN bloquear la navegación al guardar.
final recentAchievementsProvider =
    StateProvider<List<Achievement>>((ref) => const []);

/// Indica si la sesión está guardando aún su resultado en segundo plano.
/// La pantalla de resultados espera a que sea false antes de dejar volver al
/// home, para que el progreso/desbloqueos lleguen siempre guardados.
final sessionSavingProvider = StateProvider<bool>((ref) => false);