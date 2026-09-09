import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verb_master/core/theme/app_theme.dart';
import 'package:verb_master/core/utils/level_system.dart';
import 'package:verb_master/core/widgets/common.dart';
import 'package:verb_master/providers/dashboard_provider.dart';
import 'package:verb_master/providers/profile_provider.dart';
import 'package:verb_master/services/auth_service.dart';

/// Pantalla Top: ranking global + logros.
class RankingScreen extends ConsumerStatefulWidget {
  const RankingScreen({super.key});

  @override
  ConsumerState<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends ConsumerState<RankingScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  late Future<List<Map<String, dynamic>>> _leaderboard;
  bool _loadingRank = true;
  int _myRank = 0;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _leaderboard = _loadLeaderboard();
    _loadRank();
  }

  Future<List<Map<String, dynamic>>> _loadLeaderboard() async {
    // Mostramos los primeros 100 en la pestaña y el resto en "Ver más".
    return ref.read(databaseServiceProvider).fetchLeaderboard(limit: 100);
  }

  Future<void> _loadRank() async {
    final uid = ref.read(authServiceProvider).userId;
    if (uid == null) return;
    final rank = await ref.read(databaseServiceProvider).fetchUserRank(uid);
    if (mounted) setState(() {
      _myRank = rank;
      _loadingRank = false;
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text('🏆 Top',
                  style: Theme.of(context).textTheme.headlineMedium),
            ),
            TabBar(
              controller: _tab,
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              tabs: const [
                Tab(text: 'Ranking'),
                Tab(text: 'Logros'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tab,
                children: [
                  _RankingTab(
                    future: _leaderboard,
                    myRank: _myRank,
                    loadingRank: _loadingRank,
                    onRefresh: () {
                      setState(() {
                        _leaderboard = _loadLeaderboard();
                        _loadingRank = true;
                      });
                      _loadRank();
                    },
                  ),
                  _AchievementsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankingTab extends ConsumerWidget {
  final Future<List<Map<String, dynamic>>> future;
  final int myRank;
  final bool loadingRank;
  final VoidCallback onRefresh;
  const _RankingTab({
    required this.future,
    required this.myRank,
    required this.loadingRank,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myUid = ref.watch(authServiceProvider).userId;
    final profile = ref.watch(currentUserProvider).value;
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return _ErrorRetry(
              message:
                  'No pudimos cargar el ranking. Comprueba tu conexión.',
              onRetry: onRefresh,
            );
          }
          final list = snap.data!;
          // Límite visible: los primeros 100.
          const visibleLimit = 100;
          final visible = list.length > visibleLimit
              ? list.sublist(0, visibleLimit)
              : list;
          final hasMore = list.length > visibleLimit;
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            // +1 por la tarjeta "Mi posición" + (1 botón "Ver más" si hay más).
            itemCount: visible.length + (myRank > 0 ? 1 : 0) +
                (hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              // Devolver la tarjeta "Mi posición" en el índice 0.
              final headerIndex = myRank > 0 ? 0 : -1;
              if (index == headerIndex) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    color: AppColors.primary.withOpacity(0.12),
                    child: Row(
                      children: [
                        const Icon(Icons.person_pin_circle,
                            color: AppColors.primary, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            loadingRank
                                ? 'Cargando tu posición...'
                                : 'Tu posición: #$myRank',
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16),
                          ),
                        ),
                        if (profile != null)
                          UserAvatar(
                              url: profile.avatarUrl,
                              name: profile.name,
                              size: 40),
                      ],
                    ),
                  ),
                );
              }
              // Si llegamos al botón "Ver más".
              final buttonIndex = visible.length +
                  (myRank > 0 ? 1 : 0);
              if (hasMore && index == buttonIndex) {
                return Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  child: GlassCard(
                    color: AppColors.primary.withOpacity(0.08),
                    padding: const EdgeInsets.all(4),
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const _FullRankingScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.expand_more,
                          color: AppColors.primary),
                      label: const Text(
                        'Ver más',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                );
              }
              // Renglones del ranking.
              final i = myRank > 0 ? index - 1 : index;
              final user = visible[i];
              final isMe = user['id'] == myUid;
              final xp = (user['xp'] as num?)?.toInt() ?? 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _RankRow(
                  position: i + 1,
                  name: user['name']?.toString() ?? 'Jugador',
                  avatarUrl: user['avatar_url']?.toString(),
                  xp: xp,
                  lessonLevel: (user['lesson_level'] as num?)?.toInt() ?? 1,
                  rango:
                      (user['rango'] as num?)?.toInt() ?? LevelSystem.levelForXp(xp),
                  isMe: isMe,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  final int position;
  final String name;
  final String? avatarUrl;
  final int xp;
  final int lessonLevel;
  final int rango;
  final bool isMe;
  const _RankRow({
    required this.position,
    required this.name,
    required this.avatarUrl,
    required this.xp,
    required this.lessonLevel,
    required this.rango,
    required this.isMe,
  });

  String get _medal {
    switch (position) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      color: isMe ? AppColors.primary.withOpacity(0.15) : null,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Text(
              _medal.isNotEmpty ? _medal : '#$position',
              style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 10),
          UserAvatar(url: avatarUrl, name: name, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15)),
                Row(
                  children: [
                    Text('Nivel $lessonLevel',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('Rango $rango',
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$xp XP',
                  style: const TextStyle(
                      color: AppColors.warning, fontWeight: FontWeight.w800)),
              if (isMe)
                const Text('Tú',
                    style: TextStyle(
                        color: AppColors.primary, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pantalla con el ranking global completo (todos los usuarios).
class _FullRankingScreen extends ConsumerStatefulWidget {
  const _FullRankingScreen();
  @override
  ConsumerState<_FullRankingScreen> createState() =>
      _FullRankingScreenState();
}

class _FullRankingScreenState extends ConsumerState<_FullRankingScreen> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(databaseServiceProvider).fetchFullLeaderboard();
  }

  Future<void> _reload() async {
    setState(() {
      _future =
          ref.read(databaseServiceProvider).fetchFullLeaderboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final myUid = ref.watch(authServiceProvider).userId;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Ranking completo'),
      ),
      body: AppBackground(
        child: RefreshIndicator(
          onRefresh: _reload,
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(
                  child: Text(
                    'No pudimos cargar el ranking completo.\nComprueba tu conexión.',
                    textAlign: TextAlign.center,
                    style:
                        const TextStyle(color: AppColors.textSecondary),
                  ),
                );
              }
              final list = snap.data!;
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final user = list[index];
                  final isMe = user['id'] == myUid;
                  final xp = (user['xp'] as num?)?.toInt() ?? 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _RankRow(
                      position: index + 1,
                      name: user['name']?.toString() ?? 'Jugador',
                      avatarUrl: user['avatar_url']?.toString(),
                      xp: xp,
                      lessonLevel:
                          (user['lesson_level'] as num?)?.toInt() ?? 1,
                      rango: (user['rango'] as num?)?.toInt() ??
                          LevelSystem.levelForXp(xp),
                      isMe: isMe,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AchievementsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    return dashboard.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text(
            'No pudimos cargar los logros.\nComprueba tu conexión e inténtalo nuevamente.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary)),
      ),
      data: (data) {
        // Mostramos primero los desbloqueados (los más recientes arriba)
        // y después el resto, para no tener que bajar a verlos.
        final achs = [...data.achievements]..sort((a, b) {
            final aU = a.unlocked ? 0 : 1;
            final bU = b.unlocked ? 0 : 1;
            if (aU != bU) return aU.compareTo(bU);
            if (a.unlocked && b.unlocked) {
              final bDate = b.unlockedAt;
              final aDate = a.unlockedAt;
              if (aDate != null && bDate != null) {
                return bDate.compareTo(aDate);
              }
            }
            return a.name.compareTo(b.name);
          });
        final unlockedCount = achs.where((a) => a.unlocked).length;
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: achs.length + 1, // +1 cabecera de contador
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  '$unlockedCount/${achs.length} logros desbloqueados',
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600),
                ),
              );
            }
            final a = achs[index - 1];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AchievementCard(
                icon: a.icon,
                name: a.name,
                description: a.description,
                unlocked: a.unlocked,
                xpReward: a.xpReward,
                date: a.unlockedAt,
              ),
            );
          },
        );
      },
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final String icon;
  final String name;
  final String description;
  final bool unlocked;
  final int xpReward;
  final DateTime? date;
  const _AchievementCard({
    required this.icon,
    required this.name,
    required this.description,
    required this.unlocked,
    required this.xpReward,
    this.date,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      color: unlocked ? AppColors.success.withOpacity(0.1) : null,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: unlocked
                  ? AppColors.success.withOpacity(0.2)
                  : AppColors.backgroundLight,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: unlocked
                ? Text(icon, style: const TextStyle(fontSize: 26))
                : const Icon(Icons.lock_outline,
                    color: AppColors.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 2),
                Text(description,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
                if (date != null)
                  Text(
                    'Desbloqueado ${date!.day}/${date!.month}/${date!.year}',
                    style: const TextStyle(
                        color: AppColors.success, fontSize: 12),
                  ),
              ],
            ),
          ),
          if (unlocked)
            Text('+$xpReward XP',
                style: const TextStyle(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
        ],
      ),
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorRetry({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}
