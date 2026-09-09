import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verb_master/core/theme/app_theme.dart';
import 'package:verb_master/core/utils/level_system.dart';
import 'package:verb_master/core/utils/motivation.dart';
import 'package:verb_master/core/widgets/common.dart';
import 'package:verb_master/models/level.dart';
import 'package:verb_master/providers/dashboard_provider.dart';
import 'package:verb_master/providers/profile_provider.dart';
import 'package:verb_master/screens/learning/learning_screen.dart';
import 'package:verb_master/services/widget_service.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProvider);
    final dashboardAsync = ref.watch(dashboardProvider);

    return AppBackground(
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.refresh(dashboardProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              _BrandHeader(),
              const SizedBox(height: 16),
              profileAsync.when(
                loading: () => const ShimmerBox(height: 70),
                error: (_, __) => const ShimmerBox(height: 70),
                data: (user) => _Header(user: user!),
              ),
              const SizedBox(height: 20),
              dashboardAsync.when(
                loading: () => const Column(
                  children: [
                    ShimmerBox(height: 120),
                    SizedBox(height: 16),
                    ShimmerBox(height: 160),
                  ],
                ),
                error: (e, _) => _HomeError(
                  message: 'No pudimos cargar tu progreso. Comprueba tu conexión e inténtalo nuevamente.',
                  onRetry: () => ref.invalidate(dashboardProvider),
                ),
                data: (data) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SyncWidgetsOnLoad(data: data),
                    _ProgressCard(
                      data: data,
                      onPlay: data.currentLevel != null
                          ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LearningScreen(
                                    levelId: data.currentLevel!.id,
                                    levelNumber:
                                        data.currentLevel!.levelNumber,
                                  ),
                                ),
                              )
                          : null,
                    ),
                    const SizedBox(height: 24),
                    _MotivationalBanner(data: data),
                    const SizedBox(height: 20),
                    Text('Niveles',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text('Completa cada nivel al 100% para desbloquear el siguiente.',
                        style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 14),
                    _LevelsGrid(data: data),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sincroniza los widgets del launcher una sola vez cuando el progreso y el
/// perfil ya están disponibles (al abrir la app).
class _SyncWidgetsOnLoad extends ConsumerStatefulWidget {
  const _SyncWidgetsOnLoad({required this.data});

  final DashboardData data;

  @override
  ConsumerState<_SyncWidgetsOnLoad> createState() => _SyncWidgetsOnLoadState();
}

class _SyncWidgetsOnLoadState extends ConsumerState<_SyncWidgetsOnLoad> {
  bool _synced = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.read(currentUserProvider).valueOrNull;
    if (!_synced && user != null) {
      _synced = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WidgetService.instance.updateWidgets(user: user, data: widget.data);
      });
    }
    return const SizedBox.shrink();
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.asset(
            'assets/logo.png',
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.accentGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.forum_rounded,
                  color: Colors.white, size: 28),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Verbally',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary)),
              Text('Aprende inglés jugando',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final dynamic user;
  const _Header({required this.user});

  @override
  Widget build(BuildContext context) {
    final name = user?.name?.isNotEmpty == true ? user.name : 'Jugador';
    final lvl = LevelSystem.levelForXp(user?.xp ?? 0);
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          UserAvatar(url: user?.avatarUrl, name: name, size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('¡Hola, $name!',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('Rango $lvl',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('${user?.xp ?? 0} XP',
                          style: const TextStyle(
                              color: AppColors.warning,
                              fontSize: 12,
                              fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              _LevelRing(
                level: lvl,
                progress: LevelSystem.progressInLevel(user?.xp ?? 0),
              ),
              const SizedBox(height: 4),
              const Text('Rango',
                  style: TextStyle(
                      color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _LevelRing extends StatelessWidget {
  final int level;
  final double progress;
  const _LevelRing({required this.level, required this.progress});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 54,
      height: 54,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 54,
            height: 54,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 5,
              backgroundColor: AppColors.border,
              color: AppColors.primary,
            ),
          ),
          Text('$level',
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final DashboardData data;
  final VoidCallback? onPlay;
  const _ProgressCard({required this.data, this.onPlay});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tu progreso',
                  style: Theme.of(context).textTheme.titleLarge),
              Text('${data.masteredVerbs} / ${data.totalVerbs}',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 12),
          AppProgressBar(
            value: data.overallPercentage / 100,
            height: 14,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${data.overallPercentage.toStringAsFixed(0)}% dominado',
                  style: const TextStyle(
                      color: AppColors.success, fontWeight: FontWeight.w700)),
              Text('Nivel de lección ${data.currentLevelNumber}',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Progreso del nivel ${data.currentLevelNumber}: '
            '${(data.currentLevel?.userProgress ?? 0).toStringAsFixed(0)}%',
            style: const TextStyle(
                color: AppColors.primary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          if (data.currentLevel != null)
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _MiniStat(
                  icon: Icons.fiber_new_rounded,
                  iconColor: AppColors.accent,
                  text: '${data.currentLevel!.newVerbs} nuevos',
                ),
                _MiniStat(
                  icon: Icons.replay_rounded,
                  iconColor: AppColors.warning,
                  text: '${data.currentLevel!.verbCount - data.currentLevel!.newVerbs} repaso',
                ),
              ],
            ),
          if (data.streak > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_fire_department,
                      color: AppColors.warning),
                  const SizedBox(width: 8),
                  Text('¡Racha de ${data.streak} día${data.streak == 1 ? '' : 's'}!',
                      style: const TextStyle(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: GradientButton(
              label: onPlay != null
                  ? 'Jugar Nivel ${data.currentLevelNumber}'
                  : 'Nivel ${data.currentLevelNumber}',
              icon: Icons.play_arrow_rounded,
              onPressed: onPlay,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelsGrid extends StatelessWidget {
  final DashboardData data;
  const _LevelsGrid({required this.data});

  @override
  Widget build(BuildContext context) {
    final levels = data.levels;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.98,
      ),
      itemCount: levels.length,
      itemBuilder: (_, i) => _LevelCard(level: levels[i]),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final Level level;
  const _LevelCard({required this.level});

  @override
  Widget build(BuildContext context) {
    if (!level.unlocked) {
      return GlassCard(
        color: AppColors.backgroundLight.withOpacity(0.6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline,
                size: 40, color: AppColors.textSecondary),
            const SizedBox(height: 8),
            Text('Nivel ${level.levelNumber}',
                style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      );
    }

    final completed = level.completed;

    return GradientBorderCard(
      gradient: completed ? AppColors.successGradient : AppColors.primaryGradient,
      level: level,
      onTap: completed
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LearningScreen(levelId: level.id,
                      levelNumber: level.levelNumber),
                ),
              );
            },
    );
  }
}

/// Tarjeta de nivel desbloqueado con borde degradado.
class GradientBorderCard extends StatelessWidget {
  final Level level;
  final LinearGradient gradient;
  final VoidCallback? onTap;
  const GradientBorderCard({
    required this.level,
    required this.gradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (level.userProgress ?? 0) / 100;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.card, AppColors.backgroundLight],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 12,
              right: 12,
              child: level.completed
                  ? Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.successGradient,
                      ),
                      child: const Icon(Icons.check,
                          color: Colors.white, size: 18),
                    )
                  : const SizedBox(),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Spacer(),
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: level.completed
                              ? AppColors.successGradient
                              : LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    gradient.colors.first,
                                    gradient.colors.last,
                                  ],
                                ),
                        ),
                        child: Icon(
                          level.completed
                              ? Icons.emoji_events_rounded
                              : Icons.rocket_launch_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Nivel ${level.levelNumber}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(level.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 2,
                    children: [
                      _MiniStat(
                        icon: Icons.fiber_new_rounded,
                        iconColor: AppColors.accent,
                        text: '${level.newVerbs}',
                      ),
                      _MiniStat(
                        icon: Icons.replay_rounded,
                        iconColor: AppColors.warning,
                        text:
                            '${level.verbCount - level.newVerbs}',
                      ),
                      _MiniStat(
                        icon: Icons.menu_book_rounded,
                        iconColor: AppColors.textSecondary,
                        text: '${level.verbCount}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  AppProgressBar(
                    value: progress,
                    height: 8,
                    color: gradient.colors.first,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    level.completed
                        ? '✓ 100%'
                        : '${(progress * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: level.completed
                          ? AppColors.success
                          : AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MotivationalBanner extends StatelessWidget {
  final DashboardData data;
  const _MotivationalBanner({required this.data});
  @override
  Widget build(BuildContext context) {
    final currentLevel = data.currentLevel;
    final levelVerbs = data.verbs
        .where((v) => v.difficulty <= (data.currentLevelNumber))
        .toList();
    final masteredInLevel = levelVerbs
        .where((v) => data.progressMap[v.id]?.mastered == true)
        .length;
    final verbCount = currentLevel?.verbCount ?? levelVerbs.length;
    final remaining = (verbCount - masteredInLevel).clamp(0, verbCount);
    final text = remaining > 0
        ? '🎯 Te faltan $remaining verbos por dominar en este nivel.'
        : Motivation.encouraging();
    return GlassCard(
      color: AppColors.accent.withOpacity(0.12),
      child: Row(
        children: [
          const Icon(Icons.bolt, color: AppColors.accent, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _HomeError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _HomeError({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        children: [
          const Icon(Icons.cloud_off, size: 48, color: AppColors.textSecondary),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          GradientButton(label: 'Reintentar', onPressed: onRetry),
        ],
      ),
    );
  }
}

/// Mini indicador con icono Material + contador para los datos del nivel.
class _MiniStat extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;
  const _MiniStat({
    required this.icon,
    required this.iconColor,
    required this.text,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 14),
        const SizedBox(width: 3),
        Text(text,
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
      ],
    );
  }
}
