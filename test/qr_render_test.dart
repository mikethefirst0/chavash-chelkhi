import 'dart:math';
import 'dart:ui' as ui;

import 'package:chuvash_chelkhe/core/backup/qr_frames.dart';
import 'package:chuvash_chelkhe/features/profile/presentation/qr_transfer.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zxing2/qrcode.dart' as zx;

void main() {
  testWidgets(
    'decode the animated screen pixels at phone width and restore bytes',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final random = Random(32);
      final original = List.generate(1250, (_) => random.nextInt(256));
      final frames = progressFrames(original);
      final receiver = ProgressCollector();
      await tester.pumpWidget(MaterialApp(home: QrTransfer(frames: frames)));
      for (final frame in frames) {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('progress-code')),
        );
        final value = await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          try {
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            );
            final src = zx.RGBLuminanceSource(
              image.width,
              image.height,
              bytes!.buffer.asInt32List(),
            );
            return zx.QRCodeReader()
                .decode(zx.BinaryBitmap(zx.GlobalHistogramBinarizer(src)))
                .text;
          } finally {
            image.dispose();
          }
        });
        expect(value, frame);
        expect(receiver.add(value!), isTrue);
        await tester.pump(const Duration(milliseconds: 480));
      }
      expect(await receiver.unpack(), orderedEquals(original));
      expect(find.text('Кадр 1 из ${frames.length}'), findsOneWidget);
      await tester.tap(find.byTooltip('Пауза'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Кадр 1 из ${frames.length}'), findsOneWidget);
      await tester.tap(find.byTooltip('Вперёд'));
      await tester.pump();
      expect(find.text('Кадр 2 из ${frames.length}'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
