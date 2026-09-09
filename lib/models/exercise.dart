import 'package:verb_master/models/verb.dart';

/// Tipos de ejercicio disponibles en el quiz.
enum ExerciseType {
  completeBase, // ___ — WENT — GONE
  meaning, // ¿Qué significa "EAT"?
  completeParticiple, // SEE — SAW — ____
  enToEs, // What does "DRINK" mean?
  esToEn, // Beber → ?
  writing, // GO → Escribe el pasado
  table, // tabla de escritura completa
}

/// Representa una pregunta concreta dentro de un quiz.
class Exercise {
  final ExerciseType type;
  final Verb verb;
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String? field; // qué campo se pide (past, participle, etc.)
  final String? prompt;

  const Exercise({
    required this.type,
    required this.verb,
    required this.question,
    required this.correctAnswer,
    this.options = const [],
    this.field,
    this.prompt,
  });

  bool checkAnswer(String answer) {
    final normalized = answer.trim().toLowerCase();
    return normalized == correctAnswer.trim().toLowerCase();
  }
}
