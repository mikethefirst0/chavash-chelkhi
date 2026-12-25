import 'package:material_ui/material_ui.dart';

import 'tutor_client.dart';
import 'device_tutor.dart';

import 'dart:async';

Future<TutorConfig?> editTutor(BuildContext context) => Navigator.of(
  context,
  rootNavigator: true,
).push<TutorConfig>(MaterialPageRoute(builder: (_) => const TutorSettings()));

class TutorSettings extends StatefulWidget {
  const TutorSettings({super.key});
  @override
  State<TutorSettings> createState() => _TutorSettingsState();
}

class _TutorSettingsState extends State<TutorSettings> {
  final url = TextEditingController(),
      model = TextEditingController(),
      secret = TextEditingController();
  final client = TutorClient();
  TutorConfig? previous;
  bool device = false;
  Map<String, dynamic> state = {};
  Timer? timer;
  Future<void> refresh() async {
    final data = await DeviceTutor.status();
    if (!mounted) return;
    setState(() => state = data);
    timer?.cancel();
    if (data['phase'] != null && data['phase'] != 'idle') {
      timer = Timer(const Duration(milliseconds: 600), refresh);
    }
  }

  Future<void> action(String method) async {
    if (method == 'remove' || method == 'download') {
      final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(
            method == 'remove' ? 'Удалить модель?' : 'Скачать Qwen3‑0.6B?',
          ),
          content: Text(
            method == 'remove'
                ? 'Освободится около 344 МБ. Прогресс останется. Автоматического подключения сервера не будет.'
                : 'Загрузка с Hugging Face · 344 МБ. Лучше использовать Wi-Fi. Из России может потребоваться VPN. Дождитесь проверки файла.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(method == 'remove' ? 'Удалить' : 'Скачать'),
            ),
          ],
        ),
      );
      if (!mounted || yes != true) return;
    }
    setState(() {
      busy = true;
      status = null;
    });
    try {
      final value = await DeviceTutor.channel.invokeMethod<Object?>(method);
      if (value == false) status = 'Не удалось удалить файл.';
      await refresh();
    } on Object {
      status = 'Не удалось выполнить действие. Проверьте свободное место.';
    }
    if (mounted) setState(() => busy = false);
  }

  bool busy = true, remove = false;
  String? status;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final c = await TutorStore.readServer();
      final active = await TutorStore.read();
      await refresh();
      if (!mounted) return;
      device =
          state['supported'] == true && (active == null || active.onDevice);
      previous = c;
      url.text = c?.base ?? 'http://127.0.0.1:11434/v1';
      model.text = c?.model ?? '';
    } on TutorError catch (e) {
      status = e.message;
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  void dispose() {
    timer?.cancel();
    client.cancel();
    url.dispose();
    model.dispose();
    secret.dispose();
    super.dispose();
  }

  Future<void> run(String action) async {
    setState(() {
      busy = true;
      status = null;
    });
    try {
      if (action == 'clear') {
        await TutorStore.clear();
        if (mounted) Navigator.pop(context);
        return;
      }
      final c = device
          ? TutorConfig.device()
          : previous?.change(
                  url.text,
                  model.text,
                  secret.text,
                  remove: remove,
                ) ??
                TutorConfig(url.text, model.text, secret.text);
      if (action == 'test') {
        final response = await client.ask(
          c,
          'Ответь одним словом.',
          'Ответь: готово.',
        );
        status = device
            ? 'Ответ на устройстве: ${DeviceTutor.shorten(response, 160)}'
            : 'Сервер ответил. Сохраните настройки.';
      } else {
        await TutorStore.save(c);
        if (mounted) Navigator.pop(context, c);
      }
    } on TutorError catch (e) {
      status = e.message;
    } on Object {
      status = 'Не удалось изменить защищённое хранилище.';
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final ready = state['ready'] == true;
    final working = state['phase'] != 'idle';
    return Scaffold(
      appBar: AppBar(title: const Text('ИИ-репетитор')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (state['supported'] == true)
              Wrap(
                spacing: 8,
                children: [
                  for (final local in [true, false])
                    ChoiceChip(
                      label: Text(local ? 'На телефоне' : 'Сервер'),
                      selected: device == local,
                      onSelected: busy
                          ? null
                          : (_) => setState(() {
                              device = local;
                              status = null;
                            }),
                    ),
                ],
              ),
            const SizedBox(height: 12),
            if (device) ...[
              Text(DeviceTutor.name, style: t.headlineSmall),
              const Text(
                '344 МБ · CPU · без API-ключа. Диалог и подбор фраз выполняются на телефоне, без отправки на сервер. Компактная модель может ошибаться.',
              ),
              const SizedBox(height: 16),
              if (working) ...[
                LinearProgressIndicator(
                  value: state['phase'] == 'infer'
                      ? null
                      : ((state['progress'] as int?) ?? 0) / 100,
                ),
                Text(
                  state['phase'] == 'infer'
                      ? 'Модель отвечает…'
                      : 'Загрузка и проверка · ${state['progress']}%',
                ),
                if (state['phase'] == 'download')
                  TextButton(
                    onPressed: busy ? null : () => action('cancel'),
                    child: const Text('Отменить загрузку'),
                  ),
              ] else if (ready) ...[
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.offline_pin_outlined),
                  title: Text('Модель на устройстве'),
                  subtitle: Text('Контрольная сумма проверена'),
                ),
                TextButton(
                  onPressed: busy ? null : () => action('remove'),
                  child: const Text('Удалить модель'),
                ),
              ] else ...[
                const Text(
                  'Для первоначальной загрузки из России может понадобиться VPN. После установки интернет не нужен.',
                ),
                FilledButton.icon(
                  onPressed: busy ? null : () => action('download'),
                  icon: const Icon(Icons.download),
                  label: const Text('Скачать · 344 МБ'),
                ),
              ],
              if (state['error'] != null && status == null)
                Text(
                  ready
                      ? 'Автопроверка не прошла. Попробуйте проверить модель ещё раз.'
                      : 'Загрузка не завершена. Проверьте сеть и свободное место.',
                ),
              const SizedBox(height: 12),
              const Text('Qwen3‑0.6B · LiteRT Community · Apache 2.0'),
            ] else ...[
              Text('Подключение модели', style: t.headlineSmall),
              const SizedBox(height: 8),
              const Text(
                'Укажите сервер с API Chat Completions. Можно использовать локальный сервер на самом устройстве или свой HTTPS-сервис. Модель в приложение не включена.',
              ),
              const SizedBox(height: 16),
              TextField(
                enabled: !busy,
                controller: url,
                keyboardType: TextInputType.url,
                autocorrect: false,
                onChanged: (_) => setState(() {
                  secret.clear();
                  status = null;
                }),
                decoration: const InputDecoration(
                  labelText: 'Базовый адрес API',
                  hintText: 'https://example.org/v1',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                enabled: !busy,
                controller: model,
                autocorrect: false,
                onChanged: (_) => setState(() => status = null),
                decoration: const InputDecoration(
                  labelText: 'Идентификатор модели',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                enabled: !busy && !remove,
                controller: secret,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                onChanged: (_) => setState(() => status = null),
                decoration: const InputDecoration(
                  labelText: 'Ключ API, если требуется',
                  border: OutlineInputBorder(),
                ),
              ),
              if (previous?.hasKey == true)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: remove,
                  onChanged: busy
                      ? null
                      : (v) => setState(() {
                          remove = v == true;
                          secret.clear();
                          status = null;
                        }),
                  title: const Text('Убрать сохранённый ключ'),
                  subtitle: const Text(
                    'При смене адреса прежний ключ не используется.',
                  ),
                ),
              const SizedBox(height: 12),
              const Text(
                'Ключ хранится на устройстве и не попадает в JSON и QR. Проверка отправит короткий тестовый запрос. Сервис может взимать плату за обращения.',
              ),
            ],
            if (busy) const LinearProgressIndicator(),
            if (status != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(status!),
              ),
            if (!device || ready && !working)
              OutlinedButton(
                onPressed: busy ? null : () => run('test'),
                child: Text(
                  device ? 'Проверить модель' : 'Проверить подключение',
                ),
              ),
            if (!device || ready && !working)
              FilledButton(
                onPressed: busy ? null : () => run('save'),
                child: Text(device ? 'Использовать на телефоне' : 'Сохранить'),
              ),
            if (!device && previous != null)
              TextButton(
                onPressed: busy
                    ? null
                    : () async {
                        final yes = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Удалить настройки и ключ?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Отмена'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Удалить'),
                              ),
                            ],
                          ),
                        );
                        if (mounted && yes == true) await run('clear');
                      },
                child: const Text('Отключить и удалить ключ'),
              ),
          ],
        ),
      ),
    );
  }
}
