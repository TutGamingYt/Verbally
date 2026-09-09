import 'dart:math';
import 'package:verb_master/models/exercise.dart';
import 'package:verb_master/models/verb.dart';

/// Genera ejercicios variados para una sesión de práctica.
class ExerciseGenerator {
  final Random _random;

  ExerciseGenerator([Random? random]) : _random = random ?? Random();

  /// Genera una lista de ejercicios a partir de los verbos del nivel.
  /// El nivel es ACUMULATIVO: repasa los verbos de niveles anteriores y
  /// añade los nuevos (los débiles tienen más peso, repaso inteligente).
  List<Exercise> generate({
    required List<Verb> verbs,
    required Set<String> weakVerbIds,
  }) {
    final minExercises = max(12, verbs.length * 4);
    final target = min(minExercises, 24);

    // 1) Aseguramos que cada verbo del nivel aparezca al menos una vez.
    //    Los débiles (los NUEVOS del nivel) van primero para que SIEMPRE entren.
    final weak = verbs.where((v) => weakVerbIds.contains(v.id)).toList()
      ..shuffle(_random);
    final rest = verbs.where((v) => !weakVerbIds.contains(v.id)).toList()
      ..shuffle(_random);
    final coverage = [...weak, ...rest];

    final exercises = <Exercise>[];
    for (final v in coverage) {
      if (exercises.length >= target) break;
      exercises.add(_generateFor(v));
    }

    // 2) Rellenamos con la bolsa ponderada: los verbos débiles (nuevos)
    //    se repiten más veces para reforzarlos.
    final pool = <Verb>[];
    for (final v in verbs) {
      pool.add(v);
      if (weakVerbIds.contains(v.id)) {
        pool.add(v);
        pool.add(v);
      }
    }
    pool.shuffle(_random);
    var i = 0;
    while (exercises.length < target && i < pool.length) {
      exercises.add(_generateFor(pool[i]));
      i++;
    }
    if (exercises.length > 24) {
      exercises.removeRange(24, exercises.length);
    }
    return exercises;
  }

  Exercise _generateFor(Verb verb) {
    // Alternamos los tipos de ejercicio de forma variada.
    final type = ExerciseType.values[_random.nextInt(6)]; // sin 'table'
    switch (type) {
      case ExerciseType.completeBase:
        return _completeBase(verb);
      case ExerciseType.meaning:
        return _meaning(verb);
      case ExerciseType.completeParticiple:
        return _completeParticiple(verb);
      case ExerciseType.enToEs:
        return _enToEs(verb);
      case ExerciseType.esToEn:
        return _esToEn(verb);
      case ExerciseType.writing:
        return _writing(verb);
      case ExerciseType.table:
        return _completeBase(verb);
    }
  }

  Exercise _completeBase(Verb verb) {
    return Exercise(
      type: ExerciseType.completeBase,
      verb: verb,
      question: '___ — ${verb.past} — ${verb.pastParticiple}',
      correctAnswer: verb.baseForm,
      prompt: 'Escribe la forma base (verbo principal).',
    );
  }

  Exercise _meaning(Verb verb) {
    return Exercise(
      type: ExerciseType.meaning,
      verb: verb,
      question: '¿Qué significa "${verb.baseForm.toUpperCase()}"?',
      correctAnswer: verb.spanishMeaning,
      options: _buildMeaningOptions(verb),
      prompt: 'Elige el significado correcto.',
    );
  }

  Exercise _completeParticiple(Verb verb) {
    return Exercise(
      type: ExerciseType.completeParticiple,
      verb: verb,
      question: '${verb.baseForm} — ${verb.past} — ______',
      correctAnswer: verb.pastParticiple,
      prompt: 'Escribe el pasado participio.',
      field: 'participio',
    );
  }

  Exercise _enToEs(Verb verb) {
    return Exercise(
      type: ExerciseType.enToEs,
      verb: verb,
      question: 'What does "${verb.baseForm.toUpperCase()}" mean?',
      correctAnswer: verb.spanishMeaning,
      options: _buildMeaningOptions(verb),
      prompt: 'Selecciona su significado en español.',
    );
  }

  Exercise _esToEn(Verb verb) {
    return Exercise(
      type: ExerciseType.esToEn,
      verb: verb,
      question: capitalize(verb.spanishMeaning),
      correctAnswer: verb.baseForm,
      options: _buildEnglishOptions(verb),
      prompt: '¿A qué verbo en inglés corresponde?',
    );
  }

  Exercise _writing(Verb verb) {
    // Varía: pide pasado o participio.
    final askPast = _random.nextBool();
    return Exercise(
      type: ExerciseType.writing,
      verb: verb,
      question: '${verb.baseForm.toUpperCase()}',
      correctAnswer: askPast ? verb.past : verb.pastParticiple,
      prompt: askPast
          ? 'Escribe el PASADO.'
          : 'Escribe el PASADO PARTICIPIO.',
      field: askPast ? 'past' : 'participle',
    );
  }

  List<String> _buildMeaningOptions(Verb verb) {
    // Opciones con significados en español.
    final correct = verb.spanishMeaning;
    final wrongPool = <String>{
      'comer',
      'ir',
      'ver',
      'tener',
      'hacer',
      'decir',
      'saber',
      'venir',
      'leer',
      'escribir',
      'hablar',
      'correr',
      'beber',
      'dormir',
      'comprar',
      'vender',
    };
    wrongPool.remove(correct);
    final options = <String>{correct};
    final wrong = wrongPool.toList()..shuffle(_random);
    for (final w in wrong) {
      if (options.length >= 4) break;
      options.add(w);
    }
    final list = options.toList()..shuffle(_random);
    return list;
  }

  List<String> _buildEnglishOptions(Verb verb) {
    final correct = verb.baseForm;
    final options = <String>{correct};
    final pool = <String>[
      'go', 'eat', 'see', 'come', 'have', 'make', 'take', 'give',
      'say', 'know', 'get', 'think', 'buy', 'write', 'read', 'run',
    ];
    final shuffled = pool.toList()..shuffle(_random);
    for (final w in shuffled) {
      if (options.length >= 4) break;
      if (w.toLowerCase() != correct.toLowerCase()) options.add(capitalize(w));
    }
    final list = options.toList()..shuffle(_random);
    return list;
  }
}

String capitalize(String s) {
  if (s.isEmpty) return s;
  return s[0].toUpperCase() + s.substring(1);
}
