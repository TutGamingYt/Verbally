import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verb_master/core/theme/app_theme.dart';
import 'package:verb_master/core/widgets/common.dart';
import 'package:verb_master/providers/dashboard_provider.dart';
import 'package:verb_master/providers/profile_provider.dart';

/// Pantalla de estadísticas del usuario con gráficos.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProvider).value;
    final dashboard = ref.watch(dashboardProvider);

    final total = dashboard.value?.verbs.length ?? 200;
    final mastered = dashboard.value?.masteredVerbs ?? 0;
    final pending = total - mastered;
    final overall = total == 0 ? 0.0 : (mastered / total * 100);

    final progress = ref.watch(dashboardProvider).value?.progress ?? [];
    final attempts = progress.fold<int>(0, (a, p) => a + p.attempts);
    final correct = progress.fold<int>(0, (a, p) => a + p.correctAnswers);
    final incorrect = progress.fold<int>(0, (a, p) => a + p.incorrectAnswers);
    final accuracy = attempts == 0 ? 0.0 : (correct / attempts * 100);

    return Scaffold(
      appBar: AppBar(title: const Text('Estadísticas')),
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _StatTile(
                      icon: Icons.book,
                      label: 'Verbos aprendidos',
                      value: '$mastered',
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    _StatTile(
                      icon: Icons.menu_book,
                      label: 'Pendientes',
                      value: '$pending',
                      color: AppColors.accent,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _StatTile(
                      icon: Icons.percent,
                      label: 'Progreso general',
                      value: '${overall.toStringAsFixed(1)}%',
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 12),
                    _StatTile(
                      icon: Icons.bolt,
                      label: 'XP',
                      value: '${profile?.xp ?? 0}',
                      color: AppColors.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Progreso general',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                GlassCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _Donut(
                              mastered: mastered,
                              pending: pending,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                _Legend(color: AppColors.success, label: 'Dominados ($mastered)'),
                                const SizedBox(height: 8),
                                _Legend(color: AppColors.accent, label: 'Pendientes ($pending)'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AppProgressBar(value: overall / 100, height: 12),
                      const SizedBox(height: 6),
                      Text('${overall.toStringAsFixed(1)}% del objetivo',
                          style: const TextStyle(
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Precisión',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _MiniStat(label: 'Correctas', value: '$correct', color: AppColors.success),
                          _MiniStat(label: 'Incorrectas', value: '$incorrect', color: AppColors.error),
                          _MiniStat(label: 'Precisión', value: '${accuracy.toStringAsFixed(0)}%', color: AppColors.primary),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _AccuracyBar(value: accuracy),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Niveles completados',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LevelProgressBars(levels: dashboard.value?.levels ?? []),
                      const SizedBox(height: 8),
                      Text('Completa los niveles al 100% para avanzar.',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            Text(value,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w900)),
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12)),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 20, fontWeight: FontWeight.w900)),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

class _Donut extends StatelessWidget {
  final int mastered;
  final int pending;
  const _Donut({required this.mastered, required this.pending});

  @override
  Widget build(BuildContext context) {
    final total = mastered + pending;
    if (total == 0) {
      return Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.backgroundLight,
        ),
        alignment: Alignment.center,
        child: const Text('0%',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      );
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 120,
          height: 120,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 38,
              sections: [
                PieChartSectionData(
                  value: mastered.toDouble(),
                  color: AppColors.success,
                  radius: 24,
                  showTitle: false,
                ),
                PieChartSectionData(
                  value: pending.toDouble(),
                  color: AppColors.accent,
                  radius: 24,
                  showTitle: false,
                ),
              ],
            ),
          ),
        ),
        Text('${(mastered / total * 100).toStringAsFixed(0)}%',
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class _AccuracyBar extends StatelessWidget {
  final double value;
  const _AccuracyBar({required this.value});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Row(
          children: [
            Expanded(
              child: Text(
                'Precisión en respuestas: correctas vs. incorrectas',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AppProgressBar(
          value: value / 100,
          color: AppColors.primary,
        ),
      ],
    );
  }
}

class _LevelProgressBars extends StatelessWidget {
  final List levels;
  const _LevelProgressBars({required this.levels});
  @override
  Widget build(BuildContext context) {
    final shown = levels.length > 10 ? levels.sublist(0, 10) : levels;
    return Column(
      children: [
        for (final l in shown)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 70,
                  child: Text('Nivel ${l.levelNumber}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
                ),
                Expanded(
                  child: AppProgressBar(
                    value: ((l.userProgress ?? 0) / 100).clamp(0.0, 1.0),
                    height: 8,
                    color: l.completed ? AppColors.success : AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 36,
                  child: Text(
                    l.completed
                        ? '✓'
                        : '${(l.userProgress ?? 0).toStringAsFixed(0)}%',
                    style: TextStyle(
                        color: l.completed
                            ? AppColors.success
                            : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
