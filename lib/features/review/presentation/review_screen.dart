import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fsrs/fsrs.dart' show Rating;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/chuvash_tokens.dart';
import '../../../app/widgets/chuvash_char_bar.dart';
import '../../../app/widgets/chuvash_icon.dart';
import '../../../app/widgets/cv_text.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/session/session_state_store.dart';
import '../../habit/domain/habit_policy.dart';
import '../../speech/data/offline_stt_service.dart';
import '../../speech/data/offline_tts_service.dart';
import '../../speech/domain/cer_answer_matcher.dart';
import '../data/review_repository.dart';

/// Rating buttons with the self-ironic captions from blueprint §3.
const ratingCaptions = {
  Rating.again: ('Ещё раз', 'Мозг вышел погулять'),
  Rating.hard: ('Трудно', 'Вытащил со скрипом'),
  Rating.good: ('Хорошо', 'Норм, пойдёт'),
  Rating.easy: ('Легко', 'Скучно, давай сложнее'),
};

/// Compact Russian interval label: «1 мин», «5 ч», «12 дн».
String formatInterval(Duration d) {
  if (d.inMinutes < 60) return '${d.inMinutes < 1 ? 1 : d.inMinutes} мин';
  if (d.inHours < 24) return '${d.inHours} ч';
  return '${d.inDays} дн';
}

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, this.humorTipInterval = 10});

  /// Show a self-ironic HumorTip banner every N cards (`DECISIONS.md` Branch 5).
  final int humorTipInterval;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _input = TextEditingController();
  final _stopwatch = Stopwatch();
  late final AnimationController _flipController =
      AnimationController.unbounded(vsync: this);

  DueCard? _due;
  HabitSnapshot? _habit;
  HumorTip? _activeTip;
  Map<Rating, Duration> _previews = const {};
  bool _loading = true;
  bool _revealed = false;
  bool _submitting = false;
  bool _tiredMode = false;
  bool _sessionDone = false;
  bool _isListening = false;
  bool _togglingDictation = false;
  bool _usedVoice = false;
  bool _initializedDraft = false;
  int _reviewedInSession = 0;
  int _loadGeneration = 0;
  ChuvashSttService? _activeStt;
  SessionStateStore? _sessionStore;

  @override
  void initState() {
    super.initState();
    _sessionStore = ref.read(sessionStateStoreProvider);
    WidgetsBinding.instance.addObserver(this);
    _loadNext();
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
      ref.read(chuvashTtsServiceProvider).stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopwatch.stop();
    if (_isListening) {
      _activeStt?.cancelListening();
    }
    _flipController.dispose();
    _input.dispose();
    super.dispose();
  }

  Future<void> _loadNext() async {
    final gen = ++_loadGeneration;
    setState(() => _loading = true);
    final repo = ref.read(reviewRepositoryProvider);
    final SessionStateStore store =
        _sessionStore ?? ref.read(sessionStateStoreProvider);
    _sessionStore = store;

    DueCard? due;
    ReviewSessionDraft? restoredDraft;
    if (!_initializedDraft) {
      _initializedDraft = true;
      final draft = await store.loadReviewDraft();
      if (draft != null) {
        final candidate = await repo.dueCardById(draft.cardId);
        if (candidate != null &&
            candidate.snapshot.reps == draft.expectedReps) {
          due = candidate;
          restoredDraft = draft;
        } else {
          await store.clearReviewDraft();
        }
      }
    }
    due ??= await repo.nextDueCard();
    final habit = await repo.loadHabit();
    if (!mounted || gen != _loadGeneration) return;

    if (restoredDraft != null) {
      _input.text = restoredDraft.typedAnswer;
      _flipController.value = restoredDraft.revealed ? 1 : 0;
    } else {
      _input.clear();
      _flipController.value = 0;
    }
    _stopwatch
      ..reset()
      ..start();
    final previews = due == null
        ? const <Rating, Duration>{}
        : ref
              .read(fsrsSchedulingProvider)
              .previewIntervals(due.snapshot, nowUtc: DateTime.now().toUtc());
    setState(() {
      _due = due;
      _habit = habit;
      _previews = previews;
      _revealed = restoredDraft?.revealed ?? false;
      _tiredMode = restoredDraft?.tiredMode ?? false;
      _usedVoice = restoredDraft?.usedVoice ?? false;
      if (restoredDraft != null) {
        _reviewedInSession = restoredDraft.reviewedInSession;
      }
      _isListening = false;
      _loading = false;
    });
    if (due == null) {
      unawaited(store.clearReviewDraft());
    } else if (restoredDraft == null) {
      _persistDraft();
    }
  }

  void _persistDraft() {
    final store = _sessionStore;
    final due = _due;
    if (store == null) return;
    if (due == null || _sessionDone) {
      unawaited(store.clearReviewDraft());
      return;
    }
    unawaited(
      store.saveReviewDraft(
        ReviewSessionDraft(
          cardId: due.card.id,
          expectedReps: due.snapshot.reps,
          typedAnswer: _input.text,
          revealed: _revealed,
          tiredMode: _tiredMode,
          reviewedInSession: _reviewedInSession,
          usedVoice: _usedVoice,
          savedAtUtc: DateTime.now().toUtc(),
        ),
      ),
    );
  }

  void _revealCard() {
    if (_revealed) return;
    HapticFeedback.lightImpact();
    setState(() => _revealed = true);
    const spring = SpringDescription(mass: 1, stiffness: 260, damping: 24);
    _flipController.animateWith(SpringSimulation(spring, 0, 1, 0));
    _persistDraft();
  }

  Future<void> _rate(Rating rating) async {
    final due = _due;
    if (due == null || _submitting) return;
    if (rating == Rating.again || rating == Rating.hard) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }

    final typed = _input.text.trim();
    final cerMatch = typed.isNotEmpty && _due != null
        ? CerAnswerMatcher.match(typed, _due!.card.backCv)
        : null;

    setState(() => _submitting = true);
    _stopwatch.stop();
    final messenger = ScaffoldMessenger.of(context);
    var saved = false;
    try {
      final result = await ref
          .read(reviewRepositoryProvider)
          .submitReview(
            cardId: due.card.id,
            rating: rating,
            inputMode: _usedVoice
                ? InputMode.voice
                : (typed.isEmpty ? InputMode.tap : InputMode.text),
            elapsedMs: _stopwatch.elapsedMilliseconds.clamp(0, 300000),
            cerScore: cerMatch?.cer,
            expectedReps: due.snapshot.reps,
            tiredMode: _tiredMode,
          );
      saved = true;
      final habit = result.habitUpdate;
      final message = [
        'Следующий показ через ${formatInterval(result.outcome.interval)}.',
        if (habit.goalReachedNow)
          'Цель дня выполнена! Стрик: ${habit.habit.currentStreakDays} дн.',
        if (habit.frozenDaysUsed > 0)
          'Заморозка хуплу спасла стрик (${habit.frozenDaysUsed} дн.).',
        if (habit.freezeTokenEarned) 'Получена новая заморозка ❄',
      ].join(' ');
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(message),
            action: SnackBarAction(
              label: 'Отменить',
              onPressed: () => _undoCard(due.card.id),
            ),
          ),
        );
      }

      _reviewedInSession++;
      HumorTip? nextTip;
      if (widget.humorTipInterval > 0 &&
          _reviewedInSession % widget.humorTipInterval == 0) {
        nextTip = await ref.read(lessonRepositoryProvider).nextHumorTip();
      }
      if (mounted && nextTip != null) {
        setState(() => _activeTip = nextTip);
      }

      ref
        ..invalidate(dueCountProvider)
        ..invalidate(habitProvider)
        ..invalidate(achievementsProvider);
    } on Object catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Не удалось сохранить оценку: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
    if (!mounted || !saved) return;
    if (_tiredMode) {
      setState(() => _sessionDone = true);
      unawaited(_sessionStore?.clearReviewDraft() ?? Future.value());
    } else {
      await _loadNext();
    }
  }

  Future<void> _undoCard(int cardId) async {
    final reverted = await ref
        .read(reviewRepositoryProvider)
        .undoLastReview(cardId);
    if (!mounted || !reverted) return;
    setState(() {
      _sessionDone = false;
      if (_reviewedInSession > 0) _reviewedInSession--;
    });
    ref
      ..invalidate(dueCountProvider)
      ..invalidate(habitProvider)
      ..invalidate(achievementsProvider);
    await _loadNext();
  }

  Future<void> _tired() async {
    HapticFeedback.selectionClick();
    await ref.read(reviewRepositoryProvider).registerTiredMode();
    if (!mounted) return;
    ref
      ..invalidate(habitProvider)
      ..invalidate(achievementsProvider);
    setState(() => _tiredMode = true);
    _revealCard();
    _persistDraft();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Ок, режим тюленя: одна карточка — и отдыхаем. Привычка сохранена.',
        ),
      ),
    );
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
              _input.text = transcript;
              _usedVoice = true;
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

  Future<void> _speakCard(String chuvashText) async {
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
    ref.listen(reviewRepositoryProvider, (_, _) {
      _initializedDraft = false;
      _reviewedInSession = 0;
      _sessionDone = false;
      _tiredMode = false;
      _activeTip = null;
      unawaited(_loadNext());
    });
    return Scaffold(
      appBar: AppBar(
        title: const Text('Повторение'),
        actions: [
          if (!_tiredMode)
            TextButton.icon(
              onPressed: _tired,
              icon: const Icon(Icons.bedtime_outlined),
              label: const Text('Я устал'),
            ),
        ],
      ),
      body: SafeArea(child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final tokens = ChuvashTokens.of(context);
    if (_loading) return const Center(child: CircularProgressIndicator());
    final due = _due;
    if (due == null || _sessionDone) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            const ChuvashIcon(ChuvashIcons.sunRosette, size: 72),
            Text(
              _sessionDone ? 'Отдыхаем. Ты молодец!' : 'На сегодня всё!',
              style: text.headlineSmall,
            ),
            if (_reviewedInSession > 0)
              Text(
                'Повторено за сессию: $_reviewedInSession',
                style: text.bodyMedium,
              ),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _sessionDone = false;
                  _tiredMode = false;
                });
                _loadNext();
              },
              icon: const Icon(Icons.refresh),
              label: Text(
                _sessionDone ? 'Продолжить повторение' : 'Проверить очередь',
              ),
            ),
            FilledButton(
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  GoRouter.maybeOf(context)?.go('/');
                }
              },
              child: const Text('На главную'),
            ),
          ],
        ),
      );
    }

    final typed = _input.text.trim();
    final CerMatchResult? cerCheck = _revealed && typed.isNotEmpty
        ? CerAnswerMatcher.match(typed, due.card.backCv)
        : null;
    final Rating? recommendedRating = switch (cerCheck?.verdict) {
      CerVerdict.exact ||
      CerVerdict.diacriticSlip ||
      CerVerdict.acceptedFuzzy => Rating.good,
      CerVerdict.suffixError => Rating.hard,
      CerVerdict.stemMismatch => Rating.again,
      null => null,
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_activeTip != null) ...[
          Card(
            color: scheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              child: Row(
                spacing: 10,
                children: [
                  const Icon(Icons.lightbulb_outline),
                  Expanded(child: Text(_activeTip!.jokeText)),
                  IconButton(
                    tooltip: 'Скрыть',
                    onPressed: () => setState(() => _activeTip = null),
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            Chip(label: Text('Сессия: $_reviewedInSession')),
            if (_habit != null)
              Chip(
                label: Text(
                  'Стрик: ${_habit!.currentStreakDays} дн. · '
                  'Цель: ${_habit!.dailyGoalCards}',
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_tiredMode) ...[
          Card(
            color: tokens.frontRowContainer,
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Режим тюленя: просто прочитай ответ вслух и оцени — привычка сохранена.',
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              spacing: 16,
              children: [
                const ChuvashIcon(ChuvashIcons.ornamentDiamond, size: 40),
                Text(
                  due.card.frontRu,
                  style: text.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                TextField(
                  controller: _input,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => _persistDraft(),
                  onSubmitted: (_) => _revealCard(),
                  decoration: InputDecoration(
                    labelText: 'Ваш ответ по-чувашски (необязательно)',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: _isListening
                          ? 'Остановить диктовку'
                          : 'Голосовой ввод',
                      onPressed: _toggleDictation,
                      icon: _isListening
                          ? Icon(Icons.stop_circle, color: scheme.error)
                          : const ChuvashIcon(
                              ChuvashIcons.micOrnament,
                              size: 22,
                            ),
                    ),
                  ),
                ),
                ChuvashCharBar(controller: _input, onInserted: _persistDraft),
                if (_revealed)
                  AnimatedBuilder(
                    animation: _flipController,
                    builder: (context, child) {
                      final t = _flipController.value.clamp(0.0, 1.0);
                      final angle = (1.0 - t) * (math.pi / 2);
                      return Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateX(angle),
                        child: Opacity(opacity: t, child: child),
                      );
                    },
                    child: Column(
                      spacing: 10,
                      children: [
                        Wrap(
                          spacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          alignment: WrapAlignment.center,
                          children: [
                            CvText(due.card.backCv, style: text.headlineMedium),
                            IconButton(
                              tooltip: 'Озвучить',
                              onPressed: () => _speakCard(due.card.backCv),
                              icon: const Icon(Icons.volume_up_outlined),
                            ),
                          ],
                        ),
                        if (cerCheck != null)
                          Text(
                            cerCheck.message,
                            textAlign: TextAlign.center,
                            style: text.bodyMedium?.copyWith(
                              color: switch (cerCheck.verdict) {
                                CerVerdict.exact || CerVerdict.acceptedFuzzy =>
                                  tokens.softVowelAccent,
                                CerVerdict.diacriticSlip ||
                                CerVerdict.suffixError =>
                                  tokens.hardVowelAccent,
                                CerVerdict.stemMismatch => scheme.error,
                              },
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  )
                else
                  FilledButton.tonal(
                    onPressed: _revealCard,
                    child: const Text('Показать ответ'),
                  ),
              ],
            ),
          ),
        ),
        if (_revealed) ...[
          const SizedBox(height: 12),
          for (final rating in Rating.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: _RatingButton(
                rating: rating,
                preview: _previews[rating] ?? const Duration(minutes: 1),
                isRecommended: recommendedRating == rating,
                onPressed: _submitting ? null : () => _rate(rating),
              ),
            ),
        ],
      ],
    );
  }
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({
    required this.rating,
    required this.preview,
    required this.isRecommended,
    required this.onPressed,
  });

  final Rating rating;
  final Duration preview;
  final bool isRecommended;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final (label, caption) = ratingCaptions[rating]!;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return MergeSemantics(
      child: Semantics(
        button: true,
        label:
            '$label: $caption, следующий повтор через ${formatInterval(preview)}'
            '${isRecommended ? ', рекомендуется' : ''}',
        excludeSemantics: true,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            side: isRecommended
                ? BorderSide(color: scheme.primary, width: 2)
                : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(label, style: text.titleMedium),
                        if (isRecommended)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text('Рекомендация', style: text.labelSmall),
                          ),
                      ],
                    ),
                    Text(caption, style: text.bodySmall),
                  ],
                ),
              ),
              Text('≈ ${formatInterval(preview)}', style: text.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}
