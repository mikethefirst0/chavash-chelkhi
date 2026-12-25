import 'dart:async';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/chuvash_icon.dart';
import 'linked_text.dart';
import '../../../core/providers.dart';
import '../../speech/data/offline_stt_service.dart';
import '../../speech/data/offline_tts_service.dart';
import '../../dictionary/presentation/dictionary_screen.dart';
import '../domain/lesson_answer_checker.dart';
import '../domain/translation_scenes.dart';

class InlineReading extends ConsumerStatefulWidget {
  const InlineReading({super.key, required this.title, required this.blocks});
  final String title;
  final List<SpeechBlock> blocks;
  @override
  ConsumerState<InlineReading> createState() => _ReadingState();
}

class _ReadingState extends ConsumerState<InlineReading>
    with WidgetsBindingObserver {
  final paragraph = GlobalKey();
  final scroll = ScrollController();
  late final lines = widget.blocks.expand(sentencePairs).toList();
  final difficult = <int>{};
  int index = 0;
  int scale = 1;
  bool visible = false;
  bool reverse = false;
  bool playing = false;
  bool recording = false;
  bool busy = false;
  bool retry = false;
  bool initials = false;
  int generation = 0;
  WordFocus? focus;
  String? feedback;
  ChuvashTtsService? audio;
  ChuvashSttService? mic;
  SpeechBlock get line => lines[index];
  String source(SpeechBlock p) => reverse ? p.cv : p.ru;
  String get answer => reverse ? line.ru : line.cv;
  List<int> get order => retry
      ? (difficult.toList()..sort())
      : List.generate(lines.length, (i) => i);
  int get position => order.indexOf(index);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _stop();
      if (recording) {
        unawaited(mic?.cancelListening());
      }
      if (mounted) {
        setState(() {
          recording = false;
          busy = false;
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    if (recording || busy) unawaited(mic?.cancelListening());
    scroll.dispose();
    super.dispose();
  }

  void _stop() {
    generation++;
    if (playing) unawaited(audio?.stop());
    playing = false;
  }

  void _follow() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      final render = paragraph.currentContext?.findRenderObject();
      if (render is! RenderParagraph || !render.hasSize) return;
      final start = lines
          .take(index)
          .fold<int>(0, (n, p) => n + source(p).length + 1);
      final boxes = render.getBoxesForSelection(
        TextSelection(
          baseOffset: start,
          extentOffset: start + source(line).length,
        ),
      );
      if (boxes.isEmpty) return;
      final view = scroll.position;
      if (boxes.first.top >= view.pixels &&
          boxes.last.bottom <= view.pixels + view.viewportDimension) {
        return;
      }
      scroll.jumpTo(
        (boxes.first.top - view.viewportDimension * 0.25).clamp(
          0.0,
          view.maxScrollExtent,
        ),
      );
    });
  }

  void _select(
    int i, {
    String? word,
    int start = 0,
    bool auto = false,
    bool tapped = false,
  }) {
    if (recording || busy) return;
    if (!auto) _stop();
    setState(() {
      index = i;
      initials = false;
      feedback = null;
      focus = null;
      if (retry && !difficult.contains(i)) retry = false;
      if (tapped) visible = true;
      if (word != null) {
        focus = WordFocus(word, start, answer, fromRussian: !reverse);
      }
    });
    _follow();
  }

  Future<void> _play() async {
    if (playing) {
      setState(_stop);
      return;
    }
    audio = ref.read(chuvashTtsServiceProvider);
    final token = ++generation;
    setState(() {
      playing = true;
      feedback = null;
    });
    try {
      while (mounted && token == generation) {
        final result = await audio!.speak(line.cv);
        if (!mounted || token != generation) return;
        if (result is! TtsPlayed) {
          setState(
            () => feedback = result is TtsUnavailable
                ? result.reason
                : 'Не удалось воспроизвести фразу.',
          );
          break;
        }
        if (position + 1 >= order.length) break;
        _select(order[position + 1], auto: true);
      }
    } on Object catch (_) {
      if (mounted && token == generation) {
        setState(() => feedback = 'Озвучка недоступна.');
      }
    } finally {
      if (mounted && token == generation) setState(() => playing = false);
    }
  }

  Future<void> _record() async {
    if (busy) return;
    _stop();
    final token = generation;
    mic = ref.read(chuvashSttServiceProvider);
    setState(() {
      busy = true;
      feedback = null;
    });
    try {
      final result = recording
          ? await mic!.stopAndTranscribe()
          : await mic!.startListening();
      if (!mounted || token != generation) {
        if (result is SttSuccess) await mic!.cancelListening();
        return;
      }
      setState(() {
        if (result is SttSuccess) {
          if (recording) {
            feedback =
                '${result.transcript}\n${checkLessonAnswer(result.transcript, line.cv).message}';
            visible = true;
          }
          recording = !recording;
        } else {
          recording = false;
          feedback = result is SttUnavailable
              ? result.reason
              : 'Не удалось распознать речь.';
        }
      });
    } on Object catch (_) {
      if (mounted) {
        setState(() {
          recording = false;
          feedback = 'Диктовка недоступна.';
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final locked = busy || recording;
    final spans = <InlineSpan>[];
    var offset = 0;
    final ends = <int>[];
    for (final (i, p) in lines.indexed) {
      final s = source(p);
      if (i > 0) {
        spans.add(const TextSpan(text: ' '));
        offset++;
      }
      spans.add(
        i == index
            ? linkedSpan(context, s, focus: focus)
            : TextSpan(
                text: s,
                style: TextStyle(
                  color: c.onSurfaceVariant,
                  fontWeight: FontWeight.w400,
                ),
              ),
      );
      offset += s.length;
      ends.add(offset);
    }
    return Card(
      margin: const EdgeInsets.only(top: 12),
      clipBehavior: Clip.antiAlias,
      color: c.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 6, 0),
            child: Row(
              children: [
                const ChuvashIcon(ChuvashIcons.brand, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Размер текста',
                  onPressed: () {
                    setState(() => scale = (scale + 1) % 3);
                    _follow();
                  },
                  icon: const Icon(Icons.format_size),
                ),
                IconButton(
                  tooltip: reverse
                      ? 'Вернуть русский текст'
                      : 'Показать перевод текста',
                  onPressed: locked
                      ? null
                      : () {
                          setState(() {
                            reverse = !reverse;
                            focus = null;
                            initials = false;
                          });
                          _follow();
                        },
                  icon: const Icon(Icons.translate),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.37,
              ),
              child: Scrollbar(
                controller: scroll,
                child: SingleChildScrollView(
                  controller: scroll,
                  primary: false,
                  child: GestureDetector(
                    excludeFromSemantics: true,
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (tap) {
                      final r = paragraph.currentContext?.findRenderObject();
                      if (r is! RenderParagraph) return;
                      final at = r
                          .getPositionForOffset(
                            r.globalToLocal(tap.globalPosition),
                          )
                          .offset;
                      final i = ends.indexWhere((e) => e >= at);
                      if (i < 0) return;
                      final local = at - (i == 0 ? 0 : ends[i - 1] + 1);
                      final words = RegExp(
                        r'[\p{L}\p{N}]+(?:-[\p{L}\p{N}]+)*',
                        unicode: true,
                      );
                      final word = words
                          .allMatches(source(lines[i]))
                          .where((m) => local >= m.start && local <= m.end)
                          .firstOrNull;
                      _select(
                        i,
                        word: word?.group(0),
                        start: word?.start ?? 0,
                        tapped: true,
                      );
                    },
                    child: Text.rich(
                      key: paragraph,
                      TextSpan(children: spans),
                      style: TextStyle(
                        fontSize: [17.0, 20.0, 23.0][scale],
                        fontFamily: 'serif',
                        height: 1.65,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (visible)
            LinkedTranslation(
              answer: answer,
              focus: focus,
              fromRussian: !reverse,
              number: index + 1,
            ),
          if (initials || feedback != null || recording)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              color: c.secondaryContainer.withValues(alpha: 0.52),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (initials && !visible)
                    Text(
                      answer
                          .split(' ')
                          .where((s) => s.isNotEmpty)
                          .map((s) => '${s[0]}…')
                          .join(' '),
                    ),
                  if (recording)
                    const Text(
                      'Говорите по-чувашски. Нажмите ещё раз для проверки.',
                    ),
                  if (feedback != null) Text(feedback!),
                ],
              ),
            ),
          LinearProgressIndicator(
            value: (position + 1) / order.length,
            minHeight: 3,
          ),
          Wrap(
            alignment: WrapAlignment.spaceEvenly,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                tooltip: visible ? 'Скрыть перевод' : 'Открыть перевод',
                icon: Icon(
                  visible ? Icons.visibility_off : Icons.visibility_outlined,
                ),
                onPressed: () => setState(() {
                  visible = !visible;
                  initials = false;
                  focus = null;
                  feedback = null;
                }),
              ),
              IconButton(
                tooltip: 'Предыдущая фраза',
                onPressed: locked || position <= 0
                    ? null
                    : () => _select(order[position - 1]),
                icon: const Icon(Icons.skip_previous_rounded),
              ),
              IconButton(
                tooltip: playing ? 'Остановить' : 'Слушать',
                onPressed: locked ? null : _play,
                icon: Icon(
                  playing ? Icons.stop_circle : Icons.play_circle_fill,
                  size: 32,
                  color: c.primary,
                ),
              ),
              IconButton(
                tooltip: 'Следующая фраза',
                onPressed: locked || position + 1 >= order.length
                    ? null
                    : () => _select(order[position + 1]),
                icon: const Icon(Icons.skip_next_rounded),
              ),
              IconButton(
                tooltip: recording
                    ? 'Проверить произношение'
                    : 'Произнести фразу',
                onPressed: busy ? null : _record,
                icon: Icon(
                  recording ? Icons.stop : Icons.mic_none,
                  color: recording ? c.error : c.primary,
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Действия с фразой',
                enabled: !locked,
                onSelected: (v) {
                  _stop();
                  if (v == 'hint') {
                    setState(() {
                      visible = false;
                      focus = null;
                      initials = true;
                    });
                  }
                  if (v == 'flag') {
                    setState(() {
                      if (!difficult.remove(index)) {
                        difficult.add(index);
                      }
                      retry = false;
                    });
                  }
                  if (v == 'retry') {
                    retry = !retry;
                    visible = false;
                    _select(retry ? order.first : index);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'hint',
                    child: Text('Первые буквы'),
                  ),
                  PopupMenuItem(
                    value: 'flag',
                    child: Text(
                      difficult.contains(index)
                          ? 'Убрать из трудных'
                          : 'В трудные',
                    ),
                  ),
                  if (difficult.isNotEmpty)
                    PopupMenuItem(
                      value: 'retry',
                      child: Text(retry ? 'Все фразы' : 'Повторить трудные'),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ReadingSurface extends StatelessWidget {
  const ReadingSurface({
    super.key,
    required this.title,
    required this.caption,
    required this.child,
  });
  final String title;
  final String caption;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: c.outlineVariant),
      ),
      color: c.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  c.primaryContainer,
                  Color.alphaBlend(
                    c.tertiary.withValues(alpha: 0.10),
                    c.primaryContainer,
                  ),
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          caption,
                          style: theme.textTheme.labelMedium?.copyWith(
                            letterSpacing: 1.3,
                            color: c.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: c.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const ChuvashIcon(ChuvashIcons.brand, size: 42),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: child,
          ),
        ],
      ),
    );
  }
}

class ParallelPassage extends StatefulWidget {
  const ParallelPassage({
    super.key,
    required this.groups,
    this.showBoth = false,
  });
  final List<List<SpeechBlock>> groups;
  final bool showBoth;
  @override
  State<ParallelPassage> createState() => _PassageState();
}

class _PassageState extends State<ParallelPassage> {
  int? active;
  bool fromRussian = true;
  WordFocus? focus;
  @override
  void didUpdateWidget(covariant ParallelPassage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showBoth != oldWidget.showBoth) {
      active = null;
      focus = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.groups.expand((g) => g).expand(sentencePairs).toList();
    final theme = Theme.of(context);
    final selected = active;
    Widget body(bool ru) {
      final spans = <InlineSpan>[];
      final ends = <int>[];
      final text = StringBuffer();
      for (final (i, line) in lines.indexed) {
        if (i > 0) {
          text.write(' ');
          spans.add(const TextSpan(text: ' '));
        }
        final s = ru ? line.ru : line.cv;
        spans.add(
          i == active
              ? linkedSpan(context, s, focus: focus, target: ru != fromRussian)
              : TextSpan(text: s),
        );
        text.write(s);
        ends.add(text.length);
      }
      return LookupWords(
        text.toString(),
        russian: ru,
        rich: active == null ? null : TextSpan(children: spans),
        style: theme.textTheme.bodyLarge?.copyWith(fontSize: 17, height: 1.6),
        onWord: (word, offset) {
          final i = ends.indexWhere((e) => e >= offset);
          if (i < 0) return;
          final line = lines[i];
          final local = offset - (i == 0 ? 0 : ends[i - 1] + 1);
          final token = wordPattern
              .allMatches(ru ? line.ru : line.cv)
              .where((m) => local >= m.start && local <= m.end)
              .firstOrNull;
          setState(() {
            active = i;
            fromRussian = ru;
            focus = WordFocus(
              word,
              token?.start ?? 0,
              ru ? line.cv : line.ru,
              fromRussian: ru,
            );
          });
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        body(true),
        if (widget.showBoth) ...[const Divider(height: 22), body(false)],
        if (selected != null && selected < lines.length) ...[
          const SizedBox(height: 8),
          LinkedTranslation(
            number: selected + 1,
            fromRussian: fromRussian,
            answer: fromRussian ? lines[selected].cv : lines[selected].ru,
            focus: focus,
            onClose: () => setState(() {
              active = null;
              focus = null;
            }),
            compact: widget.showBoth,
          ),
        ],
      ],
    );
  }
}
