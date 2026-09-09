/// Logro definido en la base de datos y su estado para un usuario.
class Achievement {
  final String id;
  final String name;
  final String description;
  final String icon;
  final String requirement;
  final int xpReward;
  final bool unlocked;
  final DateTime? unlockedAt;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.requirement,
    this.xpReward = 0,
    this.unlocked = false,
    this.unlockedAt,
  });

  factory Achievement.fromMap(Map<String, dynamic> map) {
    return Achievement(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      icon: map['icon']?.toString() ?? '🏆',
      requirement: map['requirement']?.toString() ?? '',
      xpReward: (map['xp_reward'] as num?)?.toInt() ?? 0,
      unlocked: map['unlocked'] == true,
      unlockedAt: map['unlocked_at'] != null
          ? DateTime.tryParse(map['unlocked_at'].toString())
          : null,
    );
  }
}
