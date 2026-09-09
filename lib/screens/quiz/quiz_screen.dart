import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verb_master/core/constants/app_config.dart';
import 'package:verb_master/core/theme/app_theme.dart';
import 'package:verb_master/core/utils/motivation.dart';
import 'package:verb_master/core/utils/level_system.dart';
import 'package:verb_master/core/widgets/common.dart';
import 'package:verb_master/models/achievement.dart';
import 'package:verb_master/models/exercise.dart';
import 'package:verb_master/models/quiz_result.dart';
import 'package:verb_master/models/user_verb_progress.dart';
import 'package:verb_master/models/verb.dart';
import 'package:verb_master/providers/dashboard_provider.dart';
import 'package:verb_master/providers/profile_provider.dart';
import 'package:verb_master/screens/results/results_screen.dart';
import 'package:verb_master/services/auth_service.dart';
import 'package:verb_master/services/achievement_service.dart';
import 'package:verb_master/services/database_service.dart';
import 'package:verb_master/services/exercise_generator.dart';
import 'package:verb_master/services/notification_service.dart';

/// Registro de aciertos/fallos de un verbo en la sesión.
class _VerbSession {
  final Verb verb;
  int correct = 0;
  int incorrect = 0;
  _VerbSession(this.verb);
  int attempts() => correct + incorrect;
}

class QuizScreen extends ConsumerStatefulWidget {
  final String levelId;
  final int levelNumber;
  final List<Verb> verbs;
  const QuizScreen({
    super.key,
    required this.levelId,
    required this.levelNumber,
    required this.verbs,
  });

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  late List<Exercise> _exercises;
  int _index = 0;

  int _correct = 0;
  int _incorrect = 0;
  int _answerStreak = 0;
  int _bestAnswerStreak = 0;
  bool _correctLast = false;
  bool _answeredFlag = false;
  bool _saving = false;

  final Map<String, _VerbSession> _verbSessions = {};
  int? _selectedOption;
  final Map<int, TextEditingController> _controllers = {};

  Exercise? get _current =>
      _index < _exercises.length ? _exercises[_index] : null;

  @override
  void initState() {
    super.initState();
    final weak = _loadWeakVerbs();
    _exercises = ExerciseGenerator().generate(
      verbs: widget.verbs,
      weakVerbIds: weak,
    );
    for (final v in widget.verbs) {
      _verbSessions[v.id] = _VerbSession(v);
    }
  }

  Set<String> _loadWeakVerbs() {
    final progress = ref.read(dashboardProvider).value?.progress ?? [];
    final byVerb = {for (final p in progress) p.verbId: p};
    // Débiles: verbos del nivel sin dominio (los NUEVOS del nivel aún no
    // tienen progreso) o con baja precisión. Así se repasan más.
    return widget.verbs
        .where((v) {
          final p = byVerb[v.id];
          return p == null || !p.mastered || p.accuracy < 60;
        })
        .map((v) => v.id)
        .toSet();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _submitAnswer(String answer, {int? optionIndex}) {
    final ex = _current;
    if (ex == null || _answeredFlag || _saving) return;
    setState(() {
      _answeredFlag = true;
      if (optionIndex != null) _selectedOption = optionIndex;
      final ok = ex.checkAnswer(answer);
      _correctLast = ok;
      final s = _verbSessions[ex.verb.id]!;
      if (ok) {
        _correct++;
        _answerStreak++;
        if (_answerStreak > _bestAnswerStreak) _bestAnswerStreak = _answerStreak;
        s.correct++;
      } else {
        _incorrect++;
        _answerStreak = 0;
        s.incorrect++;
      }
    });
  }

  void _next() {
    if (_saving) return;
    if (_index < _exercises.length - 1) {
      setState(() {
        _index++;
        _answeredFlag = false;
        _selectedOption = null;
        _controllers[_index]?.clear();
      });
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    ref.read(sessionSavingProvider.notifier).state = true;
    final db = ref.read(databaseServiceProvider);
    final uid = ref.read(authServiceProvider).userId;
    if (uid == null) {
      Navigator.pop(context);
      return;
    }

    // Capturamos todo lo que el guardado necesita AHORA, mientras el ref del
    // quiz sigue vivo. El guardado corre en segundo plano y el quiz se habrá
    // destruido, así que usamos el contenedor global de Riverpod más los
    // datos capturados (nunca ref de una pantalla destruida).
    final container = ProviderScope.containerOf(context);
    final existingProgress =
        ref.read(dashboardProvider).value?.progress ?? [];
    final existingByVerb = {for (final p in existingProgress) p.verbId: p};
    final baseXp = ref.read(currentUserProvider).value?.xp ?? 0;
    final dashboardBefore = ref.read(dashboardProvider).value;

    // Calculamos el resultado con datos LOCALES (sin red) para que
    // "Ver resultados" se muestre de inmediato.
    final total = _correct + _incorrect;
    final verbsInLevel = widget.verbs.length;
    final masteredInSession = widget.verbs
        .where((v) => _sessionMastered(v))
        .length;
    final newlyMastered = masteredInSession;
    // El nivel avanza según la PRECISIÓN real de la sesión contra el
    // porcentaje requerido del nivel ("Domina el nivel al 100%").
    final levelMatch = dashboardBefore?.levels
        .where((l) => l.levelNumber == widget.levelNumber);
    final requiredPct =
        (levelMatch?.isNotEmpty == true ? levelMatch!.first.requiredPercentage : 100);
    final prevLevelProgress =
        levelMatch?.isNotEmpty == true ? (levelMatch!.first.userProgress ?? 0) : 0;
    final accuracy = total == 0 ? 0.0 : (_correct / total * 100);
    final levelCompleted = verbsInLevel > 0 && accuracy >= requiredPct;
    // El progreso guardado nunca baja: se conserva el mejor histórico.
    final levelProgressSum = accuracy > prevLevelProgress
        ? accuracy.round()
        : prevLevelProgress;
    final xpGained = _correct * AppConfig.xpPerCorrect +
        (levelCompleted ? AppConfig.xpPerLevelCompleted : 0);
    var initialStreak = ref.read(currentUserProvider).value?.streak ?? 0;
    if (initialStreak == 0) {
      try {
        initialStreak = await db.fetchStreak(uid);
      } catch (_) {}
    }

    final quizResult = QuizResult(
      totalQuestions: total,
      correctAnswers: _correct,
      incorrectAnswers: _incorrect,
      xpEarned: xpGained,
      newMasteredVerbs: newlyMastered,
      newAchievements: const [],
      streak: initialStreak,
      levelProgress: levelProgressSum.toDouble(),
      levelCompleted: levelCompleted,
      newLevelUnlocked: levelCompleted,
      nextLevelNumber: widget.levelNumber + 1,
    );

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultsScreen(result: quizResult),
      ),
    );

    // La persistencia se ejecuta en segundo plano y publica los logros nuevos.
    unawaited(_persistResult(
      container: container,
      db: db,
      uid: uid,
      existingByVerb: existingByVerb,
      baseXp: baseXp,
      dashboardBefore: dashboardBefore,
    ));
  }

  // Dominio por sesión: el verbo se domina si lo estabas dominando antes
  // (para no perder progreso) o si en ESTA sesión tuviste >=80% de aciertos
  // y al menos 1 intento. Una sesión perfecta => dominas ese verbo.
  bool _sessionMastered(Verb v) {
    final prev = ref
        .read(dashboardProvider)
        .value
        ?.progress
        .where((p) => p.verbId == v.id);
    final prevP = (prev == null || prev.isEmpty) ? null : prev.first;
    if (prevP?.mastered == true) return true;
    final s = _verbSessions[v.id];
    if (s == null || s.attempts() == 0) return false;
    final sessionAcc = s.correct / s.attempts() * 100;
    return sessionAcc >= 80 && s.attempts() >= 1;
  }

  Future<void> _persistResult({
    required ProviderContainer container,
    required DatabaseService db,
    required String uid,
    required Map<String, UserVerbProgress> existingByVerb,
    required int baseXp,
    required DashboardData? dashboardBefore,
  }) async {
    try {
      // El guardado principal con un timeout para no colgar la pantalla
      // si la red falla o tarda demasiado.
      await _doPersist(
        container: container,
        db: db,
        uid: uid,
        existingByVerb: existingByVerb,
        baseXp: baseXp,
        dashboardBefore: dashboardBefore,
      ).timeout(
        const Duration(seconds: 20),
        onTimeout: () {},
      );
    } catch (_) {
      // Si el guardado falla (red, RLS, etc.) NO dejamos la pantalla pegada.
    }
    // Desbloqueamos SIEMPRE la pantalla para que el usuario pueda volver,
    // sin esperar a refrescar datos de red (que puede ser lento).
    try {
      container.read(sessionSavingProvider.notifier).state = false;
    } catch (_) {}

    // Refrescamos el progreso en segundo plano (no bloquea la navegación).
    try {
      container.invalidate(dashboardProvider);
      container.invalidate(currentUserProvider);
    } catch (_) {}
    unawaited(_refreshAfterSave(container));
  }

  Future<void> _refreshAfterSave(ProviderContainer container) async {
    try {
      await container.read(currentUserProvider.notifier).refresh();
    } catch (_) {}
    // El usuario acaba de jugar: reprogramamos el recordatorio por inactividad.
    unawaited(NotificationService.instance.rescheduleReminder());
  }

  Future<void> _doPersist({
    required ProviderContainer container,
    required DatabaseService db,
    required String uid,
    required Map<String, UserVerbProgress> existingByVerb,
    required int baseXp,
    required DashboardData? dashboardBefore,
  }) async {
    try {

      var newlyMastered = 0;
      final tasks = <Future<void>>[];
      for (final id in _verbSessions.keys) {
        final s = _verbSessions[id]!;
        final prev = existingByVerb[id];
        // Dominio por sesión: mantiene el ya logrado y suma el de esta sesión.
        final wasMastered = prev?.mastered ?? false;
        final sessionAcc =
            s.attempts() == 0 ? 0.0 : (s.correct / s.attempts() * 100);
        final masteredInSession = sessionAcc >= 80 && s.attempts() >= 1;
        final mastered = wasMastered || masteredInSession;

        final newAttempts = (prev?.attempts ?? 0) + s.attempts();
        final newCorrect = (prev?.correctAnswers ?? 0) + s.correct;
        final newIncorrect = (prev?.incorrectAnswers ?? 0) + s.incorrect;
        final mastery = newAttempts == 0
            ? 0.0
            : (newCorrect / newAttempts * 100);

        if (mastered && !wasMastered) newlyMastered++;
        tasks.add(db.upsertUserProgress(UserVerbProgress(
          userId: uid,
          verbId: id,
          attempts: newAttempts,
          correctAnswers: newCorrect,
          incorrectAnswers: newIncorrect,
          mastery: mastery.toInt(),
          lastPracticed: DateTime.now(),
          mastered: mastered,
        )));
      }
      await Future.wait(tasks);

      final total = _correct + _incorrect;
      // Misma regla que en _finish: el nivel avanza con la precisión real
      // de la sesión contra el porcentaje requerido (100% por defecto).
      final levelMatch = dashboardBefore?.levels
          .where((l) => l.levelNumber == widget.levelNumber);
      final requiredPct = (levelMatch?.isNotEmpty == true
          ? levelMatch!.first.requiredPercentage
          : 100);
      final prevLevelProgress = levelMatch?.isNotEmpty == true
          ? (levelMatch!.first.userProgress ?? 0)
          : 0;
      final accuracy = total == 0 ? 0.0 : (_correct / total * 100);
      final levelCompleted = accuracy >= requiredPct;
      final levelProgressSum = accuracy > prevLevelProgress
          ? accuracy.round()
          : prevLevelProgress;

      await db.upsertUserLevel(
        userId: uid,
        levelId: widget.levelId,
        progress: levelProgressSum,
        completed: levelCompleted,
      );

      final xpGained = _correct * AppConfig.xpPerCorrect +
          (levelCompleted ? AppConfig.xpPerLevelCompleted : 0);
      var streak = 0;
      try {
        final newXp = baseXp + xpGained;
        await db.updateProfile(uid, {
          'xp': newXp,
          'current_level': LevelSystem.levelForXp(newXp),
        });
        streak = await db.fetchStreak(uid);
        await db.updateProfile(uid, {'streak': streak});
        await db.recordDailyActivity(
          userId: uid,
          xpEarned: xpGained,
          exercisesCompleted: total,
          studySeconds: 0,
        );
      } catch (_) {}

      final dashboard = dashboardBefore;
      final achievements = <Achievement>[];
      if (dashboard != null) {
        achievements.addAll(await checkAndUnlockAchievements(
          db: db,
          uid: uid,
          totalXp: baseXp + xpGained,
          dashboard: dashboard,
          newlyMastered: newlyMastered,
          levelCompleted: levelCompleted,
          newLevelNumber: widget.levelNumber,
          bestAnswerStreak: _bestAnswerStreak,
          sessionExercises: total,
          perfectSession: _incorrect == 0,
        ));
      }
      container.read(recentAchievementsProvider.notifier).state = achievements;
    } catch (_) {
      // Si algo falla, seguimos intentando; el finally de (_persistResult)
      // se encarga de desbloquear la pantalla.
    }
  }

  @override
  Widget build(BuildContext context) {
    final ex = _current;
    if (ex == null) return const Scaffold(body: SizedBox());
    final progress = (_index + (_answeredFlag ? 1 : 0)) / _exercises.length;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 16, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: _answeredFlag || _saving
                              ? null
                              : () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: AppProgressBar(value: progress, height: 8),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.local_fire_department,
                                  color: AppColors.warning, size: 16),
                              const SizedBox(width: 4),
                              Text('$_answerStreak',
                                  style: const TextStyle(
                                      color: AppColors.warning,
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Nivel ${widget.levelNumber}',
                            style: const TextStyle(
                                color: AppColors.textSecondary)),
                        Text('$_correct ✓   $_incorrect ✕',
                            style: const TextStyle(
                                color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: KeyedSubtree(
                    key: ValueKey(_index),
                    child: _buildExercise(ex),
                  ),
                ),
              ),
              if (_answeredFlag)
                _BottomBar(
                  correct: _correctLast,
                  exercise: ex,
                  saving: _saving,
                  isLast: _index == _exercises.length - 1,
                  onNext: _next,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExercise(Exercise ex) {
    switch (ex.type) {
      case ExerciseType.meaning:
      case ExerciseType.enToEs:
      case ExerciseType.esToEn:
        return _OptionsQuestion(
          exercise: ex,
          selected: _selectedOption,
          answered: _answeredFlag,
          autoFocus: false,
          onSelect: (i) => _submitAnswer(ex.options[i], optionIndex: i),
        );
      case ExerciseType.writing:
      case ExerciseType.completeBase:
      case ExerciseType.completeParticiple:
      case ExerciseType.table:
        return _WritingQuestion(
          exercise: ex,
          controller:
              _controllers.putIfAbsent(_index, () => TextEditingController()),
          answered: _answeredFlag,
          onSubmit: () {
            final text = _controllers[_index]?.text ?? '';
            if (text.trim().isEmpty) return;
            _submitAnswer(text.trim());
          },
        );
    }
  }
}

class _OptionsQuestion extends StatelessWidget {
  final Exercise exercise;
  final int? selected;
  final bool answered;
  final bool autoFocus;
  final ValueChanged<int> onSelect;
  const _OptionsQuestion({
    required this.exercise,
    required this.selected,
    required this.answered,
    required this.autoFocus,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Text('${exercise.prompt ?? 'Elige una opción'}',
                      style:
                          const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  Text(
                    exercise.question,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 24),
                  ...List.generate(exercise.options.length, (i) {
                    final opt = exercise.options[i];
                    final isCorrect = opt == exercise.correctAnswer;
                    final isSelected = selected == i;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        onTap: answered ? null : () => onSelect(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: answered
                                ? isCorrect
                                    ? AppColors.success.withOpacity(0.2)
                                    : isSelected
                                        ? AppColors.error.withOpacity(0.2)
                                        : AppColors.card
                                : isSelected
                                    ? AppColors.primary.withOpacity(0.3)
                                    : AppColors.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: answered
                                  ? isCorrect
                                      ? AppColors.success
                                      : isSelected
                                          ? AppColors.error
                                          : AppColors.border
                                  : isSelected
                                      ? AppColors.primary
                                      : AppColors.border,
                              width: answered && (isCorrect || isSelected)
                                  ? 2
                                  : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              if (answered && isCorrect)
                                const Icon(Icons.check_circle,
                                    color: AppColors.success)
                              else if (answered && isSelected)
                                const Icon(Icons.cancel,
                                    color: AppColors.error)
                              else if (isSelected)
                                const Icon(Icons.radio_button_checked,
                                    color: AppColors.primary)
                              else
                                const Icon(Icons.circle_outlined,
                                    color: AppColors.textSecondary),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(opt,
                                    softWrap: true,
                                    style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WritingQuestion extends StatelessWidget {
  final Exercise exercise;
  final TextEditingController controller;
  final bool answered;
  final VoidCallback onSubmit;
  const _WritingQuestion({
    required this.exercise,
    required this.controller,
    required this.answered,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Text('${exercise.prompt ?? 'Escribe la respuesta'}',
                      style:
                          const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 14),
                  Text(
                    exercise.question,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: controller,
                    enabled: !answered,
                    autofocus: false,
                    textCapitalization: TextCapitalization.characters,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center,
                    onSubmitted: (_) => onSubmit(),
                    decoration: const InputDecoration(
                      hintText: 'Escribe aquí...',
                      hintStyle: TextStyle(
                          fontSize: 16, color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GradientButton(
                    label: 'Comprobar',
                    icon: Icons.check,
                    onPressed: answered ? null : onSubmit,
                  ),
                  const SizedBox(height: 12),
                  // Mostramos el truco solo DESPUÉS de responder, para que la
                  // persona lo recuerde sin ver la respuesta antes.
                  if (answered && exercise.verb.memoryTip != null)
                    Text(
                      '💡 ${exercise.verb.memoryTip}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final bool correct;
  final Exercise exercise;
  final bool saving;
  final bool isLast;
  final VoidCallback onNext;
  const _BottomBar({
    required this.correct,
    required this.exercise,
    required this.saving,
    required this.isLast,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: correct
                  ? AppColors.successGradient
                  : AppColors.errorGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(correct ? Icons.check_circle : Icons.cancel,
                        color: Colors.white, size: 28),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        correct
                            ? '¡${Motivation.correct()}'
                            : '${Motivation.wrong()} La respuesta correcta es ${exercise.correctAnswer}.',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16),
                      ),
                    ),
                  ],
                ),
                if (exercise.verb.memoryTip != null) ...[
                  const SizedBox(height: 6),
                  Text('💡 ${exercise.verb.memoryTip}',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 13, height: 1.4)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          GradientButton(
            label: isLast ? 'Ver resultados' : 'Siguiente',
            icon: isLast ? Icons.emoji_events : Icons.arrow_forward,
            onPressed: saving ? null : onNext,
            gradient:
                correct ? AppColors.primaryGradient : AppColors.accentGradient,
          ),
        ],
      ),
    );
  }
}
