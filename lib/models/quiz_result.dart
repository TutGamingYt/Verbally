import 'achievement.dart';

/// Resultado de una sesión de quiz para la pantalla de resultados.
class QuizResult {
  final int totalQuestions;
  final int correctAnswers;
  final int incorrectAnswers;
  final int xpEarned;
  final int newMasteredVerbs;
  final int streak;
  final double levelProgress; // 0-100
  final bool levelCompleted;
  final bool newLevelUnlocked;
  final int nextLevelNumber;
  final List<Achievement> newAchievements;

  const QuizResult({
    required this.totalQuestions,
    required this.correctAnswers,
    required this.incorrectAnswers,
    required this.xpEarned,
    required this.newMasteredVerbs,
    required this.streak,
    required this.levelProgress,
    required this.levelCompleted,
    required this.newLevelUnlocked,
    required this.nextLevelNumber,
    this.newAchievements = const [],
  });

  double get accuracy {
    if (totalQuestions == 0) return 0;
    return (correctAnswers / totalQuestions * 100).clamp(0, 100);
  }
}
