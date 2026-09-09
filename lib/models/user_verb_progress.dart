/// Progreso individual de un usuario sobre un verbo concreto.
class UserVerbProgress {
  final String userId;
  final String verbId;
  final int attempts;
  final int correctAnswers;
  final int incorrectAnswers;
  final int mastery; // 0-100
  final DateTime? lastPracticed;
  final bool mastered;

  const UserVerbProgress({
    required this.userId,
    required this.verbId,
    this.attempts = 0,
    this.correctAnswers = 0,
    this.incorrectAnswers = 0,
    this.mastery = 0,
    this.lastPracticed,
    this.mastered = false,
  });

  factory UserVerbProgress.fromMap(Map<String, dynamic> map) {
    return UserVerbProgress(
      userId: map['user_id']?.toString() ?? '',
      verbId: map['verb_id']?.toString() ?? '',
      attempts: (map['attempts'] as num?)?.toInt() ?? 0,
      correctAnswers: (map['correct_answers'] as num?)?.toInt() ?? 0,
      incorrectAnswers: (map['incorrect_answers'] as num?)?.toInt() ?? 0,
      mastery: (map['mastery_percentage'] as num?)?.toInt() ?? 0,
      lastPracticed: map['last_practiced'] != null
          ? DateTime.tryParse(map['last_practiced'].toString())
          : null,
      mastered: map['mastered'] == true,
    );
  }

  double get accuracy {
    if (attempts == 0) return 0;
    return (correctAnswers / attempts * 100).clamp(0, 100);
  }

  UserVerbProgress copyWith({
    int? attempts,
    int? correctAnswers,
    int? incorrectAnswers,
    int? mastery,
    DateTime? lastPracticed,
    bool? mastered,
  }) {
    return UserVerbProgress(
      userId: userId,
      verbId: verbId,
      attempts: attempts ?? this.attempts,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      incorrectAnswers: incorrectAnswers ?? this.incorrectAnswers,
      mastery: mastery ?? this.mastery,
      lastPracticed: lastPracticed ?? this.lastPracticed,
      mastered: mastered ?? this.mastered,
    );
  }
}
