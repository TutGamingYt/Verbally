import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verb_master/core/theme/app_theme.dart';
import 'package:verb_master/core/widgets/common.dart';
import 'package:verb_master/models/verb.dart';
import 'package:verb_master/providers/profile_provider.dart';
import 'package:verb_master/screens/quiz/quiz_screen.dart';

/// Fase de aprendizaje: muestra tarjetas de cada verbo antes del quiz.
class LearningScreen extends ConsumerStatefulWidget {
  final String levelId;
  final int levelNumber;
  const LearningScreen({
    super.key,
    required this.levelId,
    required this.levelNumber,
  });

  @override
  ConsumerState<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends ConsumerState<LearningScreen> {
  late Future<List<Verb>> _future;
  int _current = 0;
  final PageController _controller = PageController();

  @override
  void initState() {
    super.initState();
    _future = _loadVerbs();
  }

  Future<List<Verb>> _loadVerbs() async {
    final db = ref.read(databaseServiceProvider);
    return db.fetchVerbsForLevel(widget.levelNumber);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startQuiz(List<Verb> verbs) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          levelId: widget.levelId,
          levelNumber: widget.levelNumber,
          verbs: verbs,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: FutureBuilder<List<Verb>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                            'No pudimos cargar los verbos. Comprueba tu conexión.'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () =>
                              setState(() => _future = _loadVerbs()),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final verbs = snapshot.data!;
              final newCount = verbs
                  .where((v) => v.difficulty == widget.levelNumber)
                  .length;
              final reviewCount = verbs.length - newCount;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_new),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Nivel ${widget.levelNumber}',
                                  style:
                                      Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(Icons.fiber_new_rounded,
                                      color: AppColors.accent, size: 15),
                                  const SizedBox(width: 5),
                                  Text('$newCount nuevos',
                                      style: const TextStyle(
                                          color: AppColors.textSecondary)),
                                  const SizedBox(width: 12),
                                  const Icon(Icons.replay_rounded,
                                      color: AppColors.warning, size: 15),
                                  const SizedBox(width: 5),
                                  Text('$reviewCount repaso',
                                      style: const TextStyle(
                                          color: AppColors.textSecondary)),
                                ],
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.menu_book_rounded,
                                      color: AppColors.textSecondary,
                                      size: 15),
                                  const SizedBox(width: 5),
                                  Text('${verbs.length} verbos en total',
                                      style: const TextStyle(
                                          color: AppColors.textSecondary)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Text('${_current + 1}/${verbs.length}',
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: verbs.length,
                      onPageChanged: (i) => setState(() => _current = i),
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.all(16),
                        child: _VerbCard(
                            verb: verbs[i],
                            isNew: verbs[i].difficulty == widget.levelNumber),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        if (_current > 0)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _controller.previousPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOut,
                              ),
                              child: const Text('Anterior'),
                            ),
                          ),
                        if (_current > 0) const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: GradientButton(
                            label: _current == verbs.length - 1
                                ? '¡Empezar práctica!'
                                : 'Siguiente',
                            onPressed: () {
                              if (_current == verbs.length - 1) {
                                _startQuiz(verbs);
                              } else {
                                _controller.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOut,
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Tarjeta interactiva de un verbo con sus formas, truco y ejemplos.
class _VerbCard extends StatefulWidget {
  final Verb verb;
  final bool isNew;
  const _VerbCard({required this.verb, this.isNew = false});

  @override
  State<_VerbCard> createState() => _VerbCardState();
}

class _VerbCardState extends State<_VerbCard> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final v = widget.verb;
    return Column(
      children: [
        Expanded(
          child: GlassCard(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (widget.isNew) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome,
                              color: AppColors.accent, size: 14),
                          SizedBox(width: 6),
                          Text('NUEVO',
                              style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      v.baseForm.toUpperCase(),
                      style: Theme.of(context)
                          .textTheme
                          .headlineLarge
                          ?.copyWith(
                            color: AppColors.primary,
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                  if (v.pronunciation != null) ...[
                    const SizedBox(height: 4),
                    Text('/${v.pronunciation}/',
                        style: const TextStyle(
                            color: AppColors.textSecondary)),
                  ],
                  const SizedBox(height: 24),
                  _FormRow(label: 'Pasado', value: v.past),
                  const SizedBox(height: 10),
                  _FormRow(label: 'Participio', value: v.pastParticiple),
                  const SizedBox(height: 10),
                  _FormRow(label: 'Español', value: v.spanishMeaning),
                  const SizedBox(height: 20),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _revealed
                        ? _TipBox(verb: v)
                        : GradientButton(
                            expand: true,
                            label: '💡 Mostrar truco',
                            gradient: AppColors.accentGradient,
                            onPressed: () =>
                                setState(() => _revealed = true),
                          ),
                  ),
                  if (_revealed) ...[
                    const SizedBox(height: 16),
                    _ExamplesBox(verb: v),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FormRow extends StatelessWidget {
  final String label;
  final String value;
  const _FormRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardLight.withOpacity(0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value,
                softWrap: true,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _TipBox extends StatelessWidget {
  final Verb verb;
  const _TipBox({required this.verb});
  @override
  Widget build(BuildContext context) {
    return Container(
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
              Icon(Icons.lightbulb, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('Truco para recordarlo',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            verb.memoryTip ?? '',
            style: const TextStyle(color: Colors.white, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _ExamplesBox extends StatelessWidget {
  final Verb verb;
  const _ExamplesBox({required this.verb});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ejemplos', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (verb.examplePresent != null)
          _Example(icon: Icons.menu_book_rounded, text: verb.examplePresent!),
        if (verb.examplePast != null)
          _Example(icon: Icons.schedule_rounded, text: verb.examplePast!),
        if (verb.exampleParticiple != null)
          _Example(icon: Icons.check_circle_rounded, text: verb.exampleParticiple!),
      ],
    );
  }
}

class _Example extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Example({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 15)),
          ),
        ],
      ),
    );
  }
}
