import 'dart:io';

import '../../../core/backup/qr_frames.dart';
import 'qr_transfer.dart';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/chuvash_tokens.dart';
import '../../../app/theme/appearance.dart';
import '../../../app/widgets/chuvash_icon.dart';
import '../../../core/providers.dart';
import '../../habit/domain/achievements.dart';
import '../../habit/domain/habit_policy.dart';
import '../../lessons/data/lesson_repository.dart';
import '../../speech/data/speech_model_manager.dart';
import '../../tutor/tutor_settings.dart';

/// Learner profile: micro-habits, daily goal selector, progress, achievements,
/// offline speech models, and harmony guide.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const _goalOptions = [1, 3, 5, 10];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habit = ref.watch(habitProvider);
    final lessons = ref.watch(lessonsProvider);
    final achievements = ref.watch(achievementsProvider);
    final tokens = ChuvashTokens.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        actions: const [SettingsButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          switch (habit) {
            AsyncData(value: final h) => _HabitSummaryCard(
              habit: h,
              goalOptions: _goalOptions,
              onGoalChanged: (goal) async {
                final messenger = ScaffoldMessenger.of(context);
                try {
                  await ref.read(reviewRepositoryProvider).setDailyGoal(goal);
                } on Object catch (e) {
                  if (context.mounted) {
                    messenger.showSnackBar(
                      SnackBar(content: Text('Не удалось изменить цель: $e')),
                    );
                  }
                }
              },
            ),
            AsyncError(:final error) => Text('Ошибка привычки: $error'),
            _ => const LinearProgressIndicator(),
          },
          const SizedBox(height: 12),
          if (lessons case AsyncData(value: final list))
            _ProgressCard(
              completed: list
                  .where((l) => !l.isModuleCheckpoint && l.isCompleted)
                  .length,
              total: list.where((l) => !l.isModuleCheckpoint).length,
            ),
          const SizedBox(height: 12),
          if (achievements case AsyncData(value: final items)) ...[
            _AchievementsCard(achievements: items),
            const SizedBox(height: 12),
          ],
          const _BackupCard(),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.forum_outlined),
              title: const Text('ИИ-репетитор'),
              subtitle: Text(
                Platform.isAndroid
                    ? 'Модель на телефоне или сервер'
                    : 'Сервер, модель и ключ API',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => editTutor(context),
            ),
          ),
          const SizedBox(height: 12),
          const _OfflineSpeechCard(),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Text('Подсветка сингармонизма', style: text.titleMedium),
                  const Text(
                    'Гласные подсвечиваются цветом, чтобы твёрдый и мягкий ряды '
                    'узнавались с первого взгляда без зубрёжки правил.',
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        backgroundColor: tokens.backRowContainer,
                        label: Text(
                          'Твёрдый ряд: а ӑ о у ы',
                          style: TextStyle(
                            color: tokens.hardVowelAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Chip(
                        backgroundColor: tokens.frontRowContainer,
                        label: Text(
                          'Мягкий ряд: е ӗ и ӳ э',
                          style: TextStyle(
                            color: tokens.softVowelAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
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

class _HabitSummaryCard extends StatelessWidget {
  const _HabitSummaryCard({
    required this.habit,
    required this.goalOptions,
    required this.onGoalChanged,
  });

  final HabitSnapshot habit;
  final List<int> goalOptions;
  final Future<void> Function(int goal) onGoalChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Row(
              spacing: 12,
              children: [
                const ChuvashIcon(
                  ChuvashIcons.sunRosette,
                  size: 40,
                  semanticLabel: 'Стрик',
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Стрик: ${habit.currentStreakDays} дн.',
                        style: text.titleLarge,
                      ),
                      Text(
                        'Заморозка хуплу: ${habit.freezeTokens} · '
                        '«Я устал»: ${habit.tiredModeUsedCount}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Text('Дневная цель (карточек)', style: text.labelLarge),
            Wrap(
              spacing: 8,
              children: [
                for (final option in goalOptions)
                  ChoiceChip(
                    label: Text(option == 1 ? '1 (тюлень)' : '$option'),
                    selected: habit.dailyGoalCards == option,
                    onSelected: (selected) {
                      if (selected) onGoalChanged(option);
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final progress = total == 0 ? 0.0 : completed / total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Row(
              spacing: 12,
              children: [
                const ChuvashIcon(ChuvashIcons.treeOfLife, size: 32),
                Expanded(
                  child: Text(
                    'Прогресс курса: $completed из $total уроков',
                    style: text.titleMedium,
                  ),
                ),
              ],
            ),
            LinearProgressIndicator(
              value: progress,
              semanticsLabel: 'Прогресс курса',
              semanticsValue: '${(progress * 100).round()}%',
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementsCard extends StatelessWidget {
  const _AchievementsCard({required this.achievements});

  final List<AchievementStatus> achievements;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tokens = ChuvashTokens.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Text('Ачивки', style: text.titleMedium),
            for (final a in achievements)
              Semantics(
                label:
                    '${a.title}: ${a.description}, '
                    '${a.unlocked ? 'открыто' : 'в процессе ${a.progress} из ${a.target}'}',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: a.unlocked
                        ? tokens.backRowContainer
                        : scheme.surfaceContainerHighest,
                    child: Icon(
                      a.unlocked ? Icons.emoji_events : Icons.lock_outline,
                      color: a.unlocked ? tokens.ochre : scheme.outline,
                    ),
                  ),
                  title: Text(a.title),
                  subtitle: Text(a.description),
                  trailing: Chip(label: Text('${a.progress}/${a.target}')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OfflineSpeechCard extends ConsumerStatefulWidget {
  const _OfflineSpeechCard();

  @override
  ConsumerState<_OfflineSpeechCard> createState() => _OfflineSpeechCardState();
}

class _OfflineSpeechCardState extends ConsumerState<_OfflineSpeechCard> {
  Map<SpeechModelId, SpeechModelStatus> _statuses = const {};
  final Map<SpeechModelId, DownloadCancelToken> _cancelTokens = {};
  SpeechModelId _selectedStt = SpeechModelId.whisperSmall;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final manager = ref.read(speechModelManagerProvider);
    await manager.initPersistedSelection();
    final entries = <SpeechModelId, SpeechModelStatus>{};
    for (final id in SpeechModelId.values) {
      entries[id] = await manager.checkStatus(id);
    }
    if (!mounted) return;
    setState(() {
      _statuses = entries;
      _selectedStt = manager.selectedSttModel;
      _loading = false;
    });
  }

  Future<void> _download(SpeechModelId id) async {
    final spec = kSpeechModelSpecs[id]!;
    if (spec.approxSizeMb >= 10) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Скачать ${spec.displayName}?'),
          content: Text(
            'Размер ~${spec.approxSizeMb} МБ. Рекомендуется Wi-Fi.\n\nПри скачивании из России может понадобиться VPN. После установки модель работает офлайн.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Скачать'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    final manager = ref.read(speechModelManagerProvider);
    final cancelToken = DownloadCancelToken();
    _cancelTokens[id] = cancelToken;
    setState(() {
      _statuses = {
        ..._statuses,
        id: SpeechModelStatus(
          id: id,
          state: SpeechModelState.downloading,
          progress: 0,
        ),
      };
    });
    final res = await manager.downloadModel(
      id,
      allowCellular: true,
      cancelToken: cancelToken,
      onProgress: (p) {
        if (!mounted) return;
        setState(() {
          _statuses = {
            ..._statuses,
            id: SpeechModelStatus(
              id: id,
              state: SpeechModelState.downloading,
              progress: p,
            ),
          };
        });
      },
    );
    _cancelTokens.remove(id);
    if (!mounted) return;
    setState(() {
      _statuses = {..._statuses, id: res};
    });
  }

  Future<void> _delete(SpeechModelId id) async {
    await ref.read(speechModelManagerProvider).deleteModel(id);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final manager = ref.read(speechModelManagerProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Row(
              spacing: 10,
              children: [
                const ChuvashIcon(ChuvashIcons.micOrnament, size: 28),
                Expanded(
                  child: Text(
                    'Офлайн-речь (STT / TTS)',
                    style: text.titleMedium,
                  ),
                ),
              ],
            ),
            const Text(
              'Модели скачиваются по желанию. Без них всё работает в текстовом режиме.',
            ),
            const Text(
              'Из России для загрузки моделей может понадобиться VPN. Включите его перед скачиванием. Для занятий он не нужен.',
            ),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Small (~250 МБ)'),
                  selected: _selectedStt == SpeechModelId.whisperSmall,
                  onSelected: (_) {
                    manager.selectSttModel(SpeechModelId.whisperSmall);
                    setState(() => _selectedStt = SpeechModelId.whisperSmall);
                  },
                ),
                ChoiceChip(
                  label: const Text('Turbo (~800 МБ)'),
                  selected: _selectedStt == SpeechModelId.whisperTurbo,
                  onSelected: (_) {
                    manager.selectSttModel(SpeechModelId.whisperTurbo);
                    setState(() => _selectedStt = SpeechModelId.whisperTurbo);
                  },
                ),
              ],
            ),
            if (_loading)
              const LinearProgressIndicator()
            else
              for (final id in [
                _selectedStt,
                SpeechModelId.sileroVad,
                SpeechModelId.mmsTtsChv,
              ])
                _ModelRow(
                  spec: kSpeechModelSpecs[id]!,
                  status:
                      _statuses[id] ??
                      SpeechModelStatus(
                        id: id,
                        state: SpeechModelState.notDownloaded,
                      ),
                  onDownload: () => _download(id),
                  onCancel: () => _cancelTokens[id]?.cancel(),
                  onDelete: () => _delete(id),
                ),
          ],
        ),
      ),
    );
  }
}

class _ModelRow extends StatelessWidget {
  const _ModelRow({
    required this.spec,
    required this.status,
    required this.onDownload,
    required this.onCancel,
    required this.onDelete,
  });

  final SpeechModelSpec spec;
  final SpeechModelStatus status;
  final VoidCallback onDownload;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final subtitle = switch (status.state) {
      SpeechModelState.notDownloaded =>
        '${spec.description} · ~${spec.approxSizeMb} МБ',
      SpeechModelState.downloading =>
        'Загрузка ${(status.progress * 100).round()}%…',
      SpeechModelState.ready => 'Готово к работе офлайн',
      SpeechModelState.error => status.errorMessage ?? 'Ошибка загрузки',
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(spec.displayName),
      subtitle: Text(subtitle),
      trailing: switch (status.state) {
        SpeechModelState.downloading => IconButton(
          tooltip: 'Отменить загрузку',
          onPressed: onCancel,
          icon: const Icon(Icons.close),
        ),
        SpeechModelState.ready => IconButton(
          tooltip: 'Удалить модель',
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
        ),
        _ => TextButton(onPressed: onDownload, child: const Text('Скачать')),
      },
    );
  }
}

class _BackupCard extends ConsumerStatefulWidget {
  const _BackupCard();

  @override
  ConsumerState<_BackupCard> createState() => _BackupCardState();
}

class _BackupCardState extends ConsumerState<_BackupCard> {
  bool _busy = false;

  Future<void> _exportBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final service = ref.read(progressBackupServiceProvider);
      final file = await service.defaultBackupFile();
      final res = await service.exportToFile(file);
      if (!mounted) return;
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Копия сохранена (уроков: ${res.completedLessons}, '
              'повторений: ${res.reviewLogsCount}).',
            ),
          ),
        );
    } on Object catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Не удалось сохранить копию: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _transfer({required bool save}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(progressBackupServiceProvider);
    Directory? temp;
    try {
      temp = await (await getTemporaryDirectory()).createTemp('transfer_');
      final file = File('${temp.path}/progress.json');
      if (save) {
        await service.exportToFile(file);
        if (await file.length() > 32 * 1024 * 1024) {
          throw const FormatException('Копия больше 32 МБ');
        }
      }
      if (!mounted) return;
      final ok = await const MethodChannel('chelkhe/documents')
          .invokeMethod<bool>(save ? 'save' : 'open', {'path': file.path});
      if (ok != true || !mounted) return;
      if (save) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Файл прогресса сохранён.')),
        );
      } else {
        await _restore(file);
      }
    } on Object catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Не удалось перенести прогресс: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
      try {
        await temp?.delete(recursive: true);
      } on FileSystemException {
        /* OS cache */
      }
    }
  }

  Future<void> _importBackup({bool safety = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final service = ref.read(progressBackupServiceProvider);
    try {
      await _restore(
        await (safety
            ? service.preImportSafetyFile()
            : service.defaultBackupFile()),
      );
    } on Object catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Ошибка копии: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _qr(bool send) async {
    setState(() => _busy = true);
    Directory? temp;
    try {
      final service = ref.read(progressBackupServiceProvider);
      temp = await (await getTemporaryDirectory()).createTemp('cv_qr_');
      final file = File('${temp.path}/progress.json');
      List<String>? frames;
      if (send) {
        await service.exportToFile(file);
        frames = progressFrames(await file.readAsBytes());
      }
      if (!mounted) return;
      final bytes = await Navigator.of(context, rootNavigator: true)
          .push<List<int>>(
            MaterialPageRoute(builder: (_) => QrTransfer(frames: frames)),
          );
      if (!send && bytes != null && mounted) {
        await file.writeAsBytes(bytes, flush: true);
        await _restore(file);
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'QR-перенос недоступен или копия слишком велика. Используйте файл JSON.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
      if (temp != null && await temp.exists()) {
        await temp.delete(recursive: true);
      }
    }
  }

  Future<void> _restore(File file) async {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(progressBackupServiceProvider);
    if (!file.existsSync()) {
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Сначала сохраните резервную копию.')),
        );
      }
      return;
    }
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Восстановить прогресс?'),
        content: const Text(
          'Текущий прогресс будет заменён данными из резервной копии. '
          'Перед этим сохранится страховочная копия.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Восстановить'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      final safetyFile = await service.preImportSafetyFile();
      final res = await service.importFromFile(
        file,
        preImportSafetyFile: safetyFile,
      );
      if (!mounted) return;
      ref
        ..invalidate(lessonDetailProvider)
        ..invalidate(reviewRepositoryProvider)
        ..invalidate(lessonsProvider)
        ..invalidate(habitProvider)
        ..invalidate(dueCountProvider)
        ..invalidate(achievementsProvider);
      await ref.read(appearanceProvider.notifier).restore();
      if (!mounted) return;
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Прогресс восстановлен (уроков: ${res.completedLessons}, '
              'повторений: ${res.reviewLogsRestored}).',
            ),
          ),
        );
    } on Object catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Не удалось восстановить копию: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Text('Перенос прогресса', style: text.titleMedium),
            const Text('Без интернета · анимированный QR-код'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : () => _qr(true),
                  icon: const Icon(Icons.qr_code),
                  label: const Text('Показать QR'),
                ),
                if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS)
                  OutlinedButton.icon(
                    onPressed: _busy ? null : () => _qr(false),
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Принять QR'),
                  ),
              ],
            ),
            const Text(
              'Сохраните JSON на устройстве и передайте файл по Bluetooth или USB. На втором телефоне выберите «Загрузить из файла». Файл не зашифрован.',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : () => _transfer(save: true),
                  icon: const Icon(Icons.file_upload_outlined),
                  label: const Text('Сохранить в файл'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _transfer(save: false),
                  icon: const Icon(Icons.file_download_outlined),
                  label: const Text('Загрузить из файла'),
                ),
              ],
            ),
            if (_busy) const LinearProgressIndicator(),
            const Divider(),
            Text('Резервная копия прогресса', style: text.titleMedium),
            const Text(
              'Локальный снимок уроков, карточек FSRS и привычек с проверкой целостности (SHA-256).',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: _busy ? null : _exportBackup,
                  icon: const Icon(Icons.save_alt),
                  label: const Text('Сохранить копию'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _importBackup,
                  icon: const Icon(Icons.restore),
                  label: const Text('Восстановить из копии'),
                ),
                TextButton(
                  onPressed: _busy ? null : () => _importBackup(safety: true),
                  child: const Text('Вернуть прогресс до импорта'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
