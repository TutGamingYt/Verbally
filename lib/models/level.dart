/// Representa un nivel del juego y su estado para un usuario concreto.
class Level {
  final String id;
  final int levelNumber;
  final String name;
  final String description;
  final int requiredPercentage;
  final int verbCount; // total acumulado (repaso + nuevos del nivel)
  final int newVerbs; // solo los verbos NUEVOS introducidos en este nivel
  final int? userProgress; // porcentaje 0-100 del usuario (nullable)
  final bool completed;
  final bool unlocked;

  const Level({
    required this.id,
    required this.levelNumber,
    required this.name,
    required this.description,
    this.requiredPercentage = 100,
    this.verbCount = 0,
    this.newVerbs = 0,
    this.userProgress,
    this.completed = false,
    this.unlocked = false,
  });

  factory Level.fromMap(Map<String, dynamic> map) {
    return Level(
      id: map['id']?.toString() ?? '',
      levelNumber: (map['level_number'] as num?)?.toInt() ?? 1,
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      requiredPercentage:
          (map['required_percentage'] as num?)?.toInt() ?? 100,
      verbCount: (map['verb_count'] as num?)?.toInt() ?? 0,
      newVerbs: (map['new_verbs'] as num?)?.toInt() ?? 0,
      userProgress:
          (map['user_progress'] as num?)?.toInt(),
      completed: map['completed'] == true,
      unlocked: map['unlocked'] == true,
    );
  }

  Level copyWith({
    int? userProgress,
    bool? completed,
    bool? unlocked,
  }) {
    return Level(
      id: id,
      levelNumber: levelNumber,
      name: name,
      description: description,
      requiredPercentage: requiredPercentage,
      verbCount: verbCount,
      newVerbs: newVerbs,
      userProgress: userProgress ?? this.userProgress,
      completed: completed ?? this.completed,
      unlocked: unlocked ?? this.unlocked,
    );
  }
}
