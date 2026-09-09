import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verb_master/core/constants/app_config.dart';
import 'package:verb_master/core/theme/app_theme.dart';
import 'package:verb_master/core/widgets/common.dart';
import 'package:verb_master/providers/profile_provider.dart';
import 'package:verb_master/screens/home/main_shell.dart';
import 'package:verb_master/services/auth_service.dart';

/// Tutorial interactivo y animado del primer uso.
class TutorialScreen extends ConsumerStatefulWidget {
  final bool firstLaunch;
  const TutorialScreen({super.key, this.firstLaunch = false});

  @override
  ConsumerState<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends ConsumerState<TutorialScreen> {
  final PageController _controller = PageController();
  int _page = 0;
  bool _marking = false;

  static const _total = 6;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _markComplete() async {
    if (_marking) return;
    setState(() => _marking = true);
    // Guardamos el tutorial como completado en segundo plano y navegamos
    // al instante (sin esperar a la red) para que "Comenzar" responda al momento.
    unawaited(_saveAndRefresh());
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  Future<void> _saveAndRefresh() async {
    final uid = ref.read(authServiceProvider).userId;
    if (uid != null) {
      try {
        final db = ref.read(databaseServiceProvider);
        await db.updateProfile(uid, {'tutorial_completed': true});
      } catch (_) {}
    }
    try {
      await ref.read(currentUserProvider.notifier).refresh();
    } catch (_) {}
    if (mounted) setState(() => _marking = false);
  }

  void _next() {
    if (_page < _total - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    } else {
      _markComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Row(
                  children: [
                    Text('Tutorial',
                        style: Theme.of(context).textTheme.titleLarge),
                    const Spacer(),
                    Text('${_page + 1}/$_total',
                        style: const TextStyle(
                            color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _total,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) => _TutorialPage(index: i),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _total,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _page ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _page
                                ? AppColors.primary
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    GradientButton(
                      label: _page == _total - 1 ? '¡Empezar!' : 'Siguiente',
                      icon: _page == _total - 1
                          ? Icons.rocket_launch
                          : Icons.arrow_forward,
                      onPressed: _marking ? null : _next,
                    ),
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

class _TutorialPage extends StatelessWidget {
  final int index;
  const _TutorialPage({required this.index});

  @override
  Widget build(BuildContext context) {
    final data = switch (index) {
      0 => _TutorialData(
          icon: Icons.games_rounded,
          title: 'Aprende inglés jugando',
          body: '${AppConfig.appName} te ayuda a dominar 200 verbos en inglés '
              'de forma divertida, como si fuera un videojuego.\n'
              'Cada nivel te acerca un poco más a ser un maestro de los verbos.',
          color: AppColors.primary,
        ),
      1 => _TutorialData(
          icon: Icons.stairs_rounded,
          title: 'Sistema de niveles',
          body: 'Los 200 verbos están organizados en niveles progresivos.\n'
              'Debes completar un nivel al 100% para desbloquear el siguiente. '
              'Cada nivel repasa los verbos anteriores para reforzar tu memoria.',
          color: AppColors.secondary,
        ),
      2 => _TutorialData(
          icon: Icons.style_rounded,
          title: 'Aprende cada verbo',
          body: 'Antes de practicar verás una tarjeta con el verbo, su pasado, '
              'su participio y un truco para recordarlo fácilmente.',
          color: AppColors.accent,
        ),
      3 => _TutorialData(
          icon: Icons.quiz_rounded,
          title: 'Preguntas variadas',
          body: 'Practica con diferentes ejercicios: completar, elegir '
              'significado, pasar de español a inglés, escribir respuestas... '
              'Así no te aburres nunca.',
          color: AppColors.success,
        ),
      4 => _TutorialData(
          icon: Icons.emoji_events_rounded,
          title: 'Logros y recompensas',
          body: 'Gana XP, mantén tu racha diaria y desbloquea logros por tus '
              'logros. ¡Compita en el ranking con otros jugadores!',
          color: AppColors.warning,
        ),
      _ => _TutorialData(
          icon: Icons.track_changes_rounded,
          title: 'Sigue tu progreso',
          body: 'Consulta tu progreso en cualquier momento: verbos dominados, '
              'precisión, nivel actual y mucho más. ¡Tú decides tu ritmo!',
          color: AppColors.primary,
        ),
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          children: [
            const SizedBox(height: 20),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1.0),
              duration: Duration(milliseconds: 400 + index * 100),
              curve: Curves.elasticOut,
              builder: (_, v, child) =>
                  Transform.scale(scale: v, child: child),
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [data.color, data.color.withOpacity(0.5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: data.color.withOpacity(0.4),
                      blurRadius: 40,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Icon(data.icon, size: 68, color: Colors.white),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              data.title,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            Text(
              data.body,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _TutorialData {
  final IconData icon;
  final String title;
  final String body;
  final Color color;
  const _TutorialData({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
  });
}
