import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/chuvash_tokens.dart';
import '../../../app/widgets/chuvash_char_bar.dart';
import '../../../app/widgets/chuvash_icon.dart';
import '../../../app/widgets/cv_text.dart';
import '../../../app/widgets/reveal_answer.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/session/session_state_store.dart';
import '../../dictionary/presentation/dictionary_screen.dart';
import '../../speech/data/offline_stt_service.dart';
import '../../speech/data/offline_tts_service.dart';
import '../data/lesson_repository.dart';
import '../domain/lesson_answer_checker.dart';
import '../domain/translation_scenes.dart';
import '../domain/practice_plans.dart';
import 'translation_screen.dart';
import 'lesson_reader.dart';

/// Full Lesson Player: theory table, nuances, «Только новое»,
/// «Техника речи» with polarity filters, and «Грамматический текст».
class LessonScreen extends ConsumerWidget {
  const LessonScreen({super.key, required this.lessonId});

  final int lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(lessonDetailProvider(lessonId));
    return Scaffold(
      appBar: AppBar(
        title: Text(detail.value?.lesson.title ?? 'Урок'),
        actions: [
          IconButton(
            tooltip: 'Словарь',
            onPressed: () => showDictionaryLookupSheet(context),
            icon: const Icon(Icons.menu_book_outlined),
          ),
        ],
      ),
      body: switch (detail) {
        AsyncData(value: final d?) => _LessonBody(detail: d),
        AsyncData() => const Center(child: Text('Урок не найден')),
        AsyncError(:final error) => Center(child: Text('Ошибка: $error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _LessonBody extends ConsumerStatefulWidget {
  const _LessonBody({required this.detail});

  final LessonDetail detail;

  @override
  ConsumerState<_LessonBody> createState() => _LessonBodyState();
}

class _LessonBodyState extends ConsumerState<_LessonBody>
    with WidgetsBindingObserver {
  final _practiceController = TextEditingController();
  Polarity? _drillFilter;
  bool _revealAllGrammar = false;
  bool _reading = false;
  bool _notes = false;
  bool _isListening = false;
  bool _togglingDictation = false;
  int _practiceIndex = 0;
  int _loadGeneration = 0;
  AnswerCheckResult? _checkResult;
  ChuvashSttService? _activeStt;
  SessionStateStore? _sessionStore;

  @override
  void initState() {
    super.initState();
    try {
      _sessionStore = ref.read(sessionStateStoreProvider);
    } catch (_) {
      _sessionStore = null;
    }
    WidgetsBinding.instance.addObserver(this);
    if (_sessionStore != null) {
      _restoreDraft();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      if (_isListening) {
        _isListening = false;
        ref.read(chuvashSttServiceProvider).cancelListening();
        if (mounted) setState(() {});
      }
    }
  }

  @override
  void didUpdateWidget(covariant _LessonBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.detail.lesson.id != widget.detail.lesson.id) {
      _practiceController.clear();
      _drillFilter = null;
      _revealAllGrammar = false;
      _reading = false;
      _notes = false;
      _practiceIndex = 0;
      _checkResult = null;
      _restoreDraft();
    }
  }

  Future<void> _restoreDraft() async {
    final store = _sessionStore;
    if (store == null) return;
    final gen = ++_loadGeneration;
    final lessonId = widget.detail.lesson.id;
    final draft = await store.loadLessonDraft(lessonId);
    if (!mounted || gen != _loadGeneration || draft == null) return;
    final onlyNew = widget.detail.exercisesOf(ExerciseType.onlyNew);
    final safeIndex = onlyNew.isEmpty
        ? 0
        : draft.practiceIndex.clamp(0, onlyNew.length - 1);
    _practiceController.text = draft.typedAnswer;
    setState(() {
      _practiceIndex = safeIndex;
      _drillFilter = draft.drillFilter;
      _revealAllGrammar = draft.revealAllGrammar;
      _checkResult = null;
    });
  }

  void _persistDraft() {
    final store = _sessionStore;
    if (store == null) return;
    unawaited(
      store.saveLessonDraft(
        LessonSessionDraft(
          lessonId: widget.detail.lesson.id,
          practiceIndex: _practiceIndex,
          typedAnswer: _practiceController.text,
          drillFilter: _drillFilter,
          revealAllGrammar: _revealAllGrammar,
          savedAtUtc: DateTime.now().toUtc(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_isListening) {
      _activeStt?.cancelListening();
    }
    _practiceController.dispose();
    super.dispose();
  }

  void _selectPractice(int index) {
    setState(() {
      _practiceIndex = index;
      _practiceController.clear();
      _checkResult = null;
    });
    _persistDraft();
  }

  void _checkAnswer(String expectedCv) {
    setState(() {
      _checkResult = checkLessonAnswer(_practiceController.text, expectedCv);
    });
  }

  Future<void> _toggleDictation() async {
    if (_togglingDictation) return;
    _togglingDictation = true;
    try {
      final stt = ref.read(chuvashSttServiceProvider);
      _activeStt = stt;
      final messenger = ScaffoldMessenger.of(context);
      if (_isListening) {
        final result = await stt.stopAndTranscribe();
        if (!mounted) return;
        setState(() => _isListening = false);
        switch (result) {
          case SttSuccess(:final transcript):
            if (transcript.isNotEmpty) {
              _practiceController.text = transcript;
              _persistDraft();
            }
          case SttUnavailable(:final reason):
            messenger.showSnackBar(SnackBar(content: Text(reason)));
          case SttError(:final message):
            messenger.showSnackBar(SnackBar(content: Text(message)));
        }
        return;
      }

      final started = await stt.startListening();
      if (!mounted) return;
      switch (started) {
        case SttSuccess():
          setState(() => _isListening = true);
        case SttUnavailable(:final reason):
          messenger.showSnackBar(SnackBar(content: Text(reason)));
        case SttError(:final message):
          messenger.showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      _togglingDictation = false;
    }
  }

  Future<void> _speakText(String chuvashText) async {
    final res = await ref.read(chuvashTtsServiceProvider).speak(chuvashText);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    switch (res) {
      case TtsPlayed():
        break;
      case TtsUnavailable(:final reason):
        messenger.showSnackBar(SnackBar(content: Text(reason)));
      case TtsError(:final message):
        messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final onlyNew = detail.exercisesOf(ExerciseType.onlyNew);
    final allDrills = detail.exercisesOf(ExerciseType.drill);
    final filteredDrills = _drillFilter == null
        ? allDrills
        : allDrills.where((d) => d.polarity == _drillFilter).toList();
    final ru = detail.grammarLinesRu;
    final cv = detail.grammarLinesCv;
    final isCheckpoint = detail.lesson.isModuleCheckpoint;
    final nextId = nextCourseLessonId(detail.lesson.id);
    final scenes = translationScenes(detail.lesson.id);

    final gutter = ((MediaQuery.sizeOf(context).width - 960) / 2).clamp(
      16.0,
      double.infinity,
    );
    return ListView(
      padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 32),
      children: [
        _LessonMetaStrip(lesson: detail.lesson),
        if (scenes.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilterChip(
                selected: _notes,
                showCheckmark: false,
                avatar: const Icon(Icons.auto_stories_outlined, size: 18),
                label: const Text('Конспект'),
                onSelected: (v) => setState(() {
                  _notes = v;
                  _reading = false;
                }),
              ),
              FilterChip(
                selected: _reading,
                showCheckmark: false,
                avatar: const Icon(Icons.chrome_reader_mode_outlined, size: 18),
                label: Text(_reading ? 'Свернуть текст' : 'Читать'),
                onSelected: (v) => setState(() {
                  _reading = v;
                  _notes = false;
                }),
              ),
            ],
          ),
          if (_reading)
            InlineReading(
              key: ValueKey(detail.lesson.id),
              title: isPracticeId(detail.lesson.id)
                  ? detail.lesson.title
                  : scenes.first.title,
              blocks: scenes.expand((s) => s.blocks).toList(),
            ),
          if (_notes)
            LessonReader(id: detail.lesson.id, title: detail.lesson.title),
        ],
        _Section(
          title: isCheckpoint ? 'Обзор модуля' : 'Речевые формулы',
          child: _PlfTable(plfs: detail.plfs),
        ),
        _Section(
          title: 'Нюансы',
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final n in detail.nuances)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2, right: 8),
                            child: ChuvashIcon(
                              ChuvashIcons.ornamentDiamond,
                              size: 14,
                            ),
                          ),
                          Expanded(child: Text(n, style: text.bodyLarge)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        _Section(
          title: isCheckpoint
              ? 'Итоговая проверка'
              : isPracticeId(detail.lesson.id)
              ? 'Устная практика'
              : 'Только новое',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (onlyNew.isNotEmpty) ...[
                _OnlyNewPracticeCard(
                  exercises: onlyNew,
                  index: _practiceIndex.clamp(0, onlyNew.length - 1),
                  controller: _practiceController,
                  checkResult: _checkResult,
                  isListening: _isListening,
                  onToggleDictation: _toggleDictation,
                  onSpeak: () => _speakText(
                    onlyNew[_practiceIndex.clamp(0, onlyNew.length - 1)]
                        .answerCv,
                  ),
                  onCheck: () => _checkAnswer(
                    onlyNew[_practiceIndex.clamp(0, onlyNew.length - 1)]
                        .answerCv,
                  ),
                  onDraftChanged: _persistDraft,
                  onPrev: _practiceIndex > 0
                      ? () => _selectPractice(_practiceIndex - 1)
                      : null,
                  onNext: _practiceIndex + 1 < onlyNew.length
                      ? () => _selectPractice(_practiceIndex + 1)
                      : null,
                ),
                const SizedBox(height: 8),
              ],
              for (final e in onlyNew) _ExerciseTile(exercise: e),
            ],
          ),
        ),
        if (scenes.isNotEmpty)
          Card(
            margin: const EdgeInsets.only(top: 16),
            color: scheme.secondaryContainer,
            child: ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              title: Text('Примеры в контексте', style: text.titleMedium),
              subtitle: Text(
                '${scenes.first.blocks.length} связок · ${scenes.first.title}',
              ),
              childrenPadding: const EdgeInsets.all(12),
              children: [
                ParallelPassage(groups: [scenes.first.blocks], showBoth: true),
              ],
            ),
          ),
        _Section(
          title: 'Техника речи',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (allDrills.isNotEmpty) ...[
                _DrillFilterBar(
                  drills: allDrills,
                  selected: _drillFilter,
                  onSelected: (p) {
                    setState(() => _drillFilter = p);
                    _persistDraft();
                  },
                ),
                const SizedBox(height: 8),
              ],
              if (filteredDrills.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Для этого фильтра пока нет фраз.',
                    style: text.bodyMedium?.copyWith(color: scheme.outline),
                  ),
                )
              else
                for (final e in filteredDrills) _ExerciseTile(exercise: e),
            ],
          ),
        ),
        if (ru.isNotEmpty)
          _Section(
            title: 'Грамматический текст',
            trailing: TextButton.icon(
              onPressed: () {
                setState(() => _revealAllGrammar = !_revealAllGrammar);
                _persistDraft();
              },
              icon: Icon(
                _revealAllGrammar ? Icons.visibility_off : Icons.visibility,
                size: 18,
              ),
              label: Text(_revealAllGrammar ? 'Скрыть все' : 'Показать все'),
            ),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Builder(
                  builder: (context) {
                    final lines = [
                      for (var i = 0; i < ru.length; i++)
                        (ru: ru[i], cv: i < cv.length ? cv[i] : ''),
                    ];
                    return ParallelPassage(
                      groups: [lines],
                      showBoth: _revealAllGrammar,
                    );
                  },
                ),
              ),
            ),
          ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              icon: const Icon(Icons.check),
              label: Text(
                detail.lesson.isCompleted
                    ? (isCheckpoint ? 'Проверка пройдена' : 'Урок пройден')
                    : (isCheckpoint
                          ? 'Отметить проверку пройденной'
                          : 'Отметить урок пройденным'),
              ),
              onPressed: detail.lesson.isCompleted
                  ? null
                  : () async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await ref
                            .read(lessonRepositoryProvider)
                            .markCompleted(detail.lesson.id);
                        unawaited(
                          _sessionStore?.clearLessonDraft(detail.lesson.id) ??
                              Future.value(),
                        );
                        ref
                          ..invalidate(lessonDetailProvider(detail.lesson.id))
                          ..invalidate(lessonsProvider);
                      } on Object catch (e) {
                        if (mounted) {
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                'Не удалось сохранить прогресс: $e',
                              ),
                            ),
                          );
                        }
                      }
                    },
            ),
            if (detail.lesson.isCompleted && nextId != null)
              OutlinedButton.icon(
                onPressed: () => context.pushReplacement('/lesson/$nextId'),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Следующий'),
              ),
          ],
        ),
      ],
    );
  }
}

class _LessonMetaStrip extends StatelessWidget {
  const _LessonMetaStrip({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        Chip(
          avatar: const ChuvashIcon(ChuvashIcons.ornamentDiamond, size: 18),
          label: Text('Модуль ${lesson.moduleIndex} · ${lesson.level}'),
        ),
        if (lesson.isCompleted)
          const Chip(
            avatar: Icon(Icons.check_circle, size: 18),
            label: Text('Пройден'),
          ),
      ],
    );
  }
}

class _OnlyNewPracticeCard extends StatelessWidget {
  const _OnlyNewPracticeCard({
    required this.exercises,
    required this.index,
    required this.controller,
    required this.checkResult,
    required this.isListening,
    required this.onToggleDictation,
    required this.onSpeak,
    required this.onCheck,
    this.onDraftChanged,
    this.onPrev,
    this.onNext,
  });

  final List<LessonExercise> exercises;
  final int index;
  final TextEditingController controller;
  final AnswerCheckResult? checkResult;
  final bool isListening;
  final VoidCallback onToggleDictation;
  final VoidCallback onSpeak;
  final VoidCallback onCheck;
  final VoidCallback? onDraftChanged;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final ex = exercises[index];
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final tokens = ChuvashTokens.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Тренажёр (${index + 1}/${exercises.length})',
                    style: text.labelLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Озвучить ключ',
                  onPressed: onSpeak,
                  icon: const Icon(Icons.volume_up_outlined),
                ),
                IconButton(
                  tooltip: 'Предыдущая',
                  onPressed: onPrev,
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  tooltip: 'Следующая',
                  onPressed: onNext,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Text(ex.promptRu, style: text.titleMedium),
            TextField(
              controller: controller,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onChanged: (_) => onDraftChanged?.call(),
              onSubmitted: (_) => onCheck(),
              decoration: InputDecoration(
                labelText: 'Введите перевод по-чувашски',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: isListening
                      ? 'Остановить диктовку'
                      : 'Голосовой ввод',
                  onPressed: onToggleDictation,
                  icon: isListening
                      ? Icon(Icons.stop_circle, color: scheme.error)
                      : const ChuvashIcon(ChuvashIcons.micOrnament, size: 22),
                ),
              ),
            ),
            ChuvashCharBar(controller: controller, onInserted: onDraftChanged),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonal(
                onPressed: onCheck,
                child: const Text('Проверить'),
              ),
            ),
            if (checkResult != null)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: switch (checkResult!.kind) {
                    AnswerMatchKind.exact => tokens.frontRowContainer,
                    AnswerMatchKind.diacriticSlip => tokens.backRowContainer,
                    AnswerMatchKind.mismatch => scheme.errorContainer,
                  },
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  checkResult!.message,
                  style: text.bodyMedium?.copyWith(
                    color: switch (checkResult!.kind) {
                      AnswerMatchKind.exact => tokens.softVowelAccent,
                      AnswerMatchKind.diacriticSlip => tokens.hardVowelAccent,
                      AnswerMatchKind.mismatch => scheme.onErrorContainer,
                    },
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DrillFilterBar extends StatelessWidget {
  const _DrillFilterBar({
    required this.drills,
    required this.selected,
    required this.onSelected,
  });

  final List<LessonExercise> drills;
  final Polarity? selected;
  final ValueChanged<Polarity?> onSelected;

  @override
  Widget build(BuildContext context) {
    final counts = <Polarity, int>{};
    for (final d in drills) {
      if (d.polarity != null) {
        counts[d.polarity!] = (counts[d.polarity!] ?? 0) + 1;
      }
    }

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        ChoiceChip(
          label: Text('Все (${drills.length})'),
          selected: selected == null,
          onSelected: (_) => onSelected(null),
        ),
        for (final p in Polarity.values)
          if ((counts[p] ?? 0) > 0)
            ChoiceChip(
              label: Text('${_polarityLabel(p)} (${counts[p]})'),
              selected: selected == p,
              onSelected: (_) => onSelected(selected == p ? null : p),
            ),
      ],
    );
  }

  static String _polarityLabel(Polarity p) => switch (p) {
    Polarity.affirmative => '+ Утв.',
    Polarity.negative => '- Отр.',
    Polarity.question => '? Вопр.',
  };
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

/// A topic is shown once, not once per sentence.
class _PlfTable extends StatelessWidget {
  const _PlfTable({required this.plfs});
  final List<LessonPlf> plfs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final groups = <String, List<LessonPlf>>{};
    for (final p in plfs) {
      (groups[p.situationRu] ??= []).add(p);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final group in groups.entries)
          Card(
            clipBehavior: Clip.antiAlias,
            color: c.surfaceContainerLowest,
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: c.primaryContainer.withValues(alpha: 0.55),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Row(
                      children: [
                        ChuvashIcon(
                          ChuvashIcons.ornamentDiamond,
                          size: 20,
                          color: c.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            group.key,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: c.onSurface,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                for (final (i, p) in group.value.indexed) ...[
                  if (i > 0)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                  _PhrasePair(plf: p),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _PhrasePair extends StatelessWidget {
  const _PhrasePair({required this.plf});
  final LessonPlf plf;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final ru = Text(
      plf.formulaRu,
      style: text.bodyLarge?.copyWith(color: c.onSurfaceVariant, height: 1.4),
    );
    final cv = LookupWords(
      plf.formulaCv,
      style: text.titleMedium?.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
    );
    final hasExample =
        plf.exampleCv.trim().isNotEmpty &&
        (plf.exampleCv.trim() != plf.formulaCv.trim() ||
            plf.exampleRu.trim() != plf.formulaRu.trim());
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              if (box.maxWidth >=
                  510 * MediaQuery.textScalerOf(context).scale(1)) {
                return Row(
                  children: [
                    Expanded(child: ru),
                    const SizedBox(width: 18),
                    Expanded(child: cv),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [ru, cv],
              );
            },
          ),
          if (hasExample)
            Container(
              margin: const EdgeInsets.only(bottom: 10, top: 4),
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
              decoration: BoxDecoration(
                color: c.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Пример',
                    style: text.labelMedium?.copyWith(color: c.primary),
                  ),
                  const SizedBox(height: 4),
                  Text(plf.exampleRu, style: text.bodyMedium),
                  LookupWords(plf.exampleCv, style: text.bodyLarge),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({required this.exercise});

  final LessonExercise exercise;

  @override
  Widget build(BuildContext context) => _PromptAnswer(
    prompt: exercise.promptRu,
    answer: exercise.answerCv,
    polarity: exercise.polarity,
  );
}

class _PromptAnswer extends StatelessWidget {
  const _PromptAnswer({
    required this.prompt,
    required this.answer,
    this.polarity,
  });

  final String prompt;
  final String answer;
  final Polarity? polarity;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tokens = ChuvashTokens.of(context);
    final badgeColor = switch (polarity) {
      Polarity.affirmative => tokens.frontRowContainer,
      Polarity.negative => Theme.of(context).colorScheme.errorContainer,
      Polarity.question => tokens.backRowContainer,
      null => null,
    };
    final badgeFg = switch (polarity) {
      Polarity.affirmative => tokens.softVowelAccent,
      Polarity.negative => Theme.of(context).colorScheme.onErrorContainer,
      Polarity.question => tokens.hardVowelAccent,
      null => null,
    };

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (polarity != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Semantics(
                      label: switch (polarity!) {
                        Polarity.affirmative => 'Утверждение',
                        Polarity.negative => 'Отрицание',
                        Polarity.question => 'Вопрос',
                      },
                      excludeSemantics: true,
                      child: CircleAvatar(
                        radius: 11,
                        backgroundColor: badgeColor,
                        child: Text(
                          polarity!.symbol,
                          style: text.labelSmall?.copyWith(
                            color: badgeFg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                Expanded(child: Text(prompt, style: text.bodyLarge)),
              ],
            ),
            RevealAnswer(
              answer: answer,
              builder: (context, visible) => visible == answer
                  ? LookupWords(visible, style: text.titleMedium)
                  : CvText(visible, style: text.titleMedium),
            ),
          ],
        ),
      ),
    );
  }
}
