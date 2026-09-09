/// Calcula el nivel de usuario a partir de XP con un sistema de progresión.
class LevelSystem {
  LevelSystem._();

  static const double _growth = 0.06;

  /// Devuelve la XP total necesaria para alcanzar [level].
  static int xpForLevel(int level) {
    if (level <= 1) return 0;
    return (100 * (level - 1) * (1 + _growth * (level - 1))).round();
  }

  /// Devuelve el nivel correspondiente a una XP acumulada.
  static int levelForXp(int xp) {
    int level = 1;
    while (xpForLevel(level + 1) <= xp) {
      level++;
    }
    return level;
  }

  /// Devuelve el progreso (0-1) dentro del nivel actual.
  static double progressInLevel(int xp) {
    final level = levelForXp(xp);
    final current = xp - xpForLevel(level);
    final next = xpForLevel(level + 1) - xpForLevel(level);
    if (next <= 0) return 1;
    return (current / next).clamp(0.0, 1.0);
  }
}
