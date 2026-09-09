import 'dart:math';

/// Mensajes motivacionales dinámicos para mantener la motivación del usuario.
class Motivation {
  Motivation._();

  static final List<String> _correct = [
    '¡Excelente!',
    '¡Lo tienes!',
    '¡Genial!',
    '¡Impecable!',
    '¡Sigue así!',
    '¡Eres una máquina!',
    '¡Perfecto!',
    '¡Así se hace!',
    '¡Espectacular!',
  ];

  static final List<String> _wrong = [
    '¡Casi!',
    'No te rindas',
    'Sigue intentándolo',
    '¡Una más!',
    'Tú puedes',
    'Ya casi lo tienes',
    '¡Ánimo!',
    'Vas excelente',
  ];

  static final List<String> _encouraging = [
    '¡Vas excelente!',
    '¡Ese verbo ya casi es tuyo!',
    '¡No te rindas!',
    '¡Una más!',
    '¡Lo tienes!',
    '¡Vamos a por más!',
    '¡200 verbos? Vamos por ellos! 🚀',
    '¡Cada paso cuenta!',
  ];

  static final List<String> _streak = [
    '¡Sigue con la racha!',
    '¡No rompas la racha!',
    '¡Un día más, un paso más!',
    '¡Constancia es la clave!',
  ];

  static final List<String> _goal = [
    '¡Te falta poco!',
    '¡Casi lo consigues!',
    '¡El final está cerca!',
    '¡Vamos a cerrar el nivel!',
  ];

  static String correct() => _correct[Random().nextInt(_correct.length)];

  static String wrong() => _wrong[Random().nextInt(_wrong.length)];

  static String encouraging() => _encouraging[Random().nextInt(_encouraging.length)];

  static String streak() => _streak[Random().nextInt(_streak.length)];

  static String goal() => _goal[Random().nextInt(_goal.length)];
}
