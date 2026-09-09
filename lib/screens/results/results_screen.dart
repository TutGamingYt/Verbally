import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verb_master/core/theme/app_theme.dart';
import 'package:verb_master/core/widgets/common.dart';
import 'package:verb_master/models/quiz_result.dart';
import 'package:verb_master/screens/home/main_shell.dart';
import 'package:verb_master/services/achievement_service.dart';

/// Pantalla de resultados al terminar una sesión, con celebración animada.
class ResultsScreen extends ConsumerStatefulWidget {
  final QuizResult result;
  const ResultsScreen({super.key, required this.result});

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen>
    with SingleTickerProviderStateMixin {
  late final ConfettiController _confetti;
  late final AnimationController _fade;
  Timer? _watchdog;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 4));
    _fade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    if (widget.result.levelCompleted || widget.result.accuracy >= 90) {
      _confetti.play();
    }
    // Deja ver la pantalla con el guardado al menos unos segundos y
    // garantiza que el botón "Volver al inicio" aparezca SIEMPRE
    // (aunque el guardado en segundo plano se quede pegado en la red).
    _watchdog = Timer(const Duration(seconds: 5), () {
      ref.read(sessionSavingProvider.notifier).state = false;
    });
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    _confetti.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final liveAchievements = ref.watch(recentAchievementsProvider);
    final allAchievements = [
      ...r.newAchievements,
      ...liveAchievements.where((a) =>
          !r.newAchievements.any((existing) => existing.id == a.id)),
    ];
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                emissionFrequency: 0.05,
                numberOfParticles: 12,
                gravity: 0.4,
                colors: [
                  AppColors.primary,
                  AppColors.secondary,
                  AppColors.accent,
                  AppColors.success,
                  AppColors.warning,
                ],
              ),
              FadeTransition(
                opacity: _fade,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const SizedBox(height: 32),
                      _BigEmoji(icon: r.levelCompleted ? '🏆' : '🎉'),
                      const SizedBox(height: 20),
                      Text(
                        r.levelCompleted
                            ? '¡Nivel completado!'
                            : '¡Sesión completada!',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        r.levelCompleted
                            ? 'Domina el nivel al 100% para desbloquear el siguiente.'
                            : 'Sigue practicando para dominar este nivel.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 28),
                      GlassCard(
                        child: Column(
                          children: [
                            _StatRow(
                              icon: Icons.check_circle,
                              label: 'Correctas',
                              value: '${r.correctAnswers}',
                              color: AppColors.success,
                            ),
                            _StatRow(
                              icon: Icons.cancel,
                              label: 'Incorrectas',
                              value: '${r.incorrectAnswers}',
                              color: AppColors.error,
                            ),
                            _StatRow(
                              icon: Icons.gps_fixed,
                              label: 'Precisión',
                              value: '${r.accuracy.toStringAsFixed(0)}%',
                              color: AppColors.primary,
                            ),
                            _StatRow(
                              icon: Icons.bolt,
                              label: 'XP ganado',
                              value: '+${r.xpEarned}',
                              color: AppColors.warning,
                            ),
                            _StatRow(
                              icon: Icons.new_releases,
                              label: 'Verbos dominados',
                              value: '+${r.newMasteredVerbs}',
                              color: AppColors.accent,
                            ),
                            if (r.streak > 0)
                              _StatRow(
                                icon: Icons.local_fire_department,
                                label: 'Racha',
                                value: '${r.streak} días',
                                color: AppColors.warning,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Progreso del nivel',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                                Text(
                                    '${r.levelProgress.toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w800)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            AppProgressBar(
                              value: (r.levelProgress / 100).clamp(0.0, 1.0),
                              height: 14,
                            ),
                          ],
                        ),
                      ),
                      if (r.levelCompleted) ...[
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: AppColors.successGradient,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.lock_open,
                                  color: Colors.white, size: 32),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '🔓 ¡Siguiente nivel desbloqueado!',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (allAchievements.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: AppColors.accentGradient,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.emoji_events,
                                      color: Colors.white, size: 26),
                                  SizedBox(width: 10),
                                  Text(
                                    '¡Logros desbloqueados!',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              for (final a in allAchievements)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    children: [
                                      Text(a.icon,
                                          style: const TextStyle(
                                              fontSize: 22)),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(a.name,
                                                style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight:
                                                        FontWeight.w700)),
                                            Text(a.description,
                                                style: const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 12)),
                                          ],
                                        ),
                                      ),
                                      Text('+${a.xpReward} XP',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13)),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 28),
                      _buildBackButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    final saving = ref.watch(sessionSavingProvider);
    if (saving) {
      // Pequeña espera activa: se reemplaza por el botón en cuanto el
      // guardado termina (o a los 5 s, lo que ocurra primero).
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: AppColors.accentGradient,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  strokeWidth: 2.5, color: Colors.white),
            ),
            SizedBox(width: 12),
            Text('Guardando tu progreso...',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w800)),
          ],
        ),
      );
    }
    return GradientButton(
      label: 'Volver al inicio',
      icon: Icons.home,
      onPressed: () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainShell()),
          (route) => false,
        );
      },
    );
  }
}

class _BigEmoji extends StatelessWidget {
  final String icon;
  const _BigEmoji({required this.icon});
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1.0),
      duration: const Duration(milliseconds: 900),
      curve: Curves.elasticOut,
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: Text(icon,
          style: const TextStyle(fontSize: 90, color: Colors.white)),
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 15)),
          ),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 16)),
        ],
      ),
    );
  }
}
