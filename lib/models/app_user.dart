/// Perfil del usuario almacenado en la tabla `profiles`.
class AppUser {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final String? birthDate;
  final String? country;
  final int xp;
  final int currentLevel;
  final int streak;
  final bool tutorialCompleted;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.birthDate,
    this.country,
    this.xp = 0,
    this.currentLevel = 1,
    this.streak = 0,
    this.tutorialCompleted = false,
    this.createdAt,
    this.updatedAt,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      avatarUrl: map['avatar_url']?.toString(),
      birthDate: map['birth_date']?.toString(),
      country: map['country']?.toString(),
      xp: (map['xp'] as num?)?.toInt() ?? 0,
      currentLevel: (map['current_level'] as num?)?.toInt() ?? 1,
      streak: (map['streak'] as num?)?.toInt() ?? 0,
      tutorialCompleted: map['tutorial_completed'] == true,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar_url': avatarUrl,
      'birth_date': birthDate,
      'country': country,
      'xp': xp,
      'current_level': currentLevel,
      'streak': streak,
      'tutorial_completed': tutorialCompleted,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  AppUser copyWith({
    String? name,
    String? email,
    String? avatarUrl,
    String? birthDate,
    String? country,
    int? xp,
    int? currentLevel,
    int? streak,
    bool? tutorialCompleted,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      birthDate: birthDate ?? this.birthDate,
      country: country ?? this.country,
      xp: xp ?? this.xp,
      currentLevel: currentLevel ?? this.currentLevel,
      streak: streak ?? this.streak,
      tutorialCompleted: tutorialCompleted ?? this.tutorialCompleted,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
