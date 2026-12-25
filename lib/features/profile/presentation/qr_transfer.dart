import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/backup/qr_frames.dart';

class QrTransfer extends StatefulWidget {
  const QrTransfer({super.key, this.frames});
  final List<String>? frames;
  @override
  State<QrTransfer> createState() => _QrTransferState();
}

class _QrTransferState extends State<QrTransfer> {
  Timer? timer;
  int index = 0;
  bool paused = false, slow = false, finishing = false;
  String? error;
  ProgressCollector collector = ProgressCollector();
  @override
  void initState() {
    super.initState();
    if (widget.frames != null) start();
  }

  void start() {
    timer?.cancel();
    timer = Timer.periodic(Duration(milliseconds: slow ? 1100 : 480), (_) {
      if (!paused && mounted && widget.frames!.length > 1) step(1);
    });
  }

  void step(int delta) =>
      setState(() => index = (index + delta) % widget.frames!.length);
  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> scan(BarcodeCapture capture) async {
    if (finishing || !mounted) return;
    for (final b in capture.barcodes) {
      if (!collector.add(b.rawValue ?? '')) continue;
      setState(() => error = null);
      if (collector.received != collector.total) continue;
      finishing = true;
      try {
        final result = await collector.unpack();
        if (mounted) Navigator.pop(context, result);
      } on Object {
        if (mounted) {
          setState(() {
            finishing = false;
            collector = ProgressCollector();
            error = 'Данные повреждены. Отсканируйте ещё раз.';
          });
        }
      }
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final frames = widget.frames;
    return Scaffold(
      appBar: AppBar(
        title: Text(frames == null ? 'Приём прогресса' : 'Передача прогресса'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (frames != null) ...[
              const Text(
                'На другом устройстве откройте «Профиль → Принять QR». Держите в кадре весь квадрат. Кадры повторяются по кругу.',
              ),
              const SizedBox(height: 12),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: RepaintBoundary(
                      key: const ValueKey('progress-code'),
                      child: QrImageView(
                        data: frames[index],
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.all(22),
                      ),
                    ),
                  ),
                ),
              ),
              Center(child: Text('Кадр ${index + 1} из ${frames.length}')),
              if (frames.length > 1) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Назад',
                      onPressed: () {
                        paused = true;
                        step(-1);
                      },
                      icon: const Icon(Icons.skip_previous),
                    ),
                    IconButton.filled(
                      tooltip: paused ? 'Продолжить' : 'Пауза',
                      onPressed: () => setState(() => paused = !paused),
                      icon: Icon(paused ? Icons.play_arrow : Icons.pause),
                    ),
                    IconButton(
                      tooltip: 'Вперёд',
                      onPressed: () {
                        paused = true;
                        step(1);
                      },
                      icon: const Icon(Icons.skip_next),
                    ),
                  ],
                ),
                SwitchListTile(
                  title: const Text('Медленная смена кадров'),
                  value: slow,
                  onChanged: (v) {
                    setState(() => slow = v);
                    start();
                  },
                ),
              ],
              const Text(
                'Копия не зашифрована. Показывайте код только своему устройству.',
              ),
            ] else ...[
              const Text(
                'Наведите камеру на QR-код. Не убирайте её до завершения. Пропущенные кадры добавятся на следующем круге.',
              ),
              const SizedBox(height: 12),
              AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: MobileScanner(
                    onDetect: scan,
                    errorBuilder: (_, _) => const Center(
                      child: Text(
                        'Камера недоступна. Разрешите доступ в настройках устройства или используйте JSON.',
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: collector.total == 0
                    ? 0
                    : collector.received / collector.total,
              ),
              Text(
                error ??
                    (collector.total == 0
                        ? 'Ожидание первого кадра'
                        : 'Получено: ${collector.received} из ${collector.total}'),
              ),
              if (collector.total > 0 && !finishing)
                TextButton(
                  onPressed: () =>
                      setState(() => collector = ProgressCollector()),
                  child: const Text('Сканировать заново'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
