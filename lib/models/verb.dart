/// Representa un verbo en inglés con sus formas y contenido pedagógico.
class Verb {
  final String id;
  final String baseForm;
  final String past;
  final String pastParticiple;
  final String spanishMeaning;
  final String? pronunciation;
  final String? memoryTip;
  final String? examplePresent;
  final String? examplePast;
  final String? exampleParticiple;
  final int difficulty;
  final int levelNumber;

  const Verb({
    required this.id,
    required this.baseForm,
    required this.past,
    required this.pastParticiple,
    required this.spanishMeaning,
    this.pronunciation,
    this.memoryTip,
    this.examplePresent,
    this.examplePast,
    this.exampleParticiple,
    this.difficulty = 1,
    this.levelNumber = 1,
  });

  factory Verb.fromMap(Map<String, dynamic> map) {
    return Verb(
      id: map['id']?.toString() ?? '',
      baseForm: map['base_form']?.toString() ?? '',
      past: map['past']?.toString() ?? '',
      pastParticiple: map['past_participle']?.toString() ?? '',
      spanishMeaning: map['spanish_meaning']?.toString() ?? '',
      pronunciation: map['pronunciation']?.toString(),
      memoryTip: map['memory_tip']?.toString(),
      examplePresent: map['example_present']?.toString(),
      examplePast: map['example_past']?.toString(),
      exampleParticiple: map['example_participle']?.toString(),
      difficulty: map['difficulty'] is int
          ? map['difficulty']
          : int.tryParse(map['difficulty'].toString()) ?? 1,
      levelNumber: map['level_number'] is int
          ? map['level_number']
          : int.tryParse(map['level_number'].toString()) ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'base_form': baseForm,
      'past': past,
      'past_participle': pastParticiple,
      'spanish_meaning': spanishMeaning,
      'pronunciation': pronunciation,
      'memory_tip': memoryTip,
      'example_present': examplePresent,
      'example_past': examplePast,
      'example_participle': exampleParticiple,
      'difficulty': difficulty,
    };
  }

  List<String> get allForms => [baseForm, past, pastParticiple];
}
