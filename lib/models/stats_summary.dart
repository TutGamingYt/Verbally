/// Estadísticas agregadas de progreso del usuario para la pantalla de estadísticas.
class StatsSummary {
  final int verbsLearned;
  final int verbsPending;
  final double overallPercentage;
  final int currentLevel;
  final int xp;
  final int streak;
  final int correctAnswers;
  final int incorrectAnswers;
  final double accuracy;
  final Duration studyTime;
  final int bestStreak;

  const StatsSummary({
    required this.verbsLearned,
    required this.verbsPending,
    required this.overallPercentage,
    required this.currentLevel,
    required this.xp,
    required this.streak,
    required this.correctAnswers,
    required this.incorrectAnswers,
    required this.accuracy,
    required this.studyTime,
    required this.bestStreak,
  });

  factory StatsSummary.initial() {
    return const StatsSummary(
      verbsLearned: 0,
      verbsPending: 200,
      overallPercentage: 0,
      currentLevel: 1,
      xp: 0,
      streak: 0,
      correctAnswers: 0,
      incorrectAnswers: 0,
      accuracy: 0,
      studyTime: Duration.zero,
      bestStreak: 0,
    );
  }
}
