import 'dart:convert';
import 'dart:io';

import 'package:chuvash_chelkhe/features/speech/data/offline_stt_service.dart';
import 'package:chuvash_chelkhe/features/speech/data/offline_tts_service.dart';
import 'package:chuvash_chelkhe/features/speech/data/sha256_util.dart';
import 'package:chuvash_chelkhe/features/speech/data/speech_model_manager.dart';
import 'package:chuvash_chelkhe/features/speech/domain/cer_answer_matcher.dart';
import 'package:chuvash_chelkhe/features/speech/domain/local_tutor_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('CerAnswerMatcher', () {
    test('exact match returns CER 0.0 and accepted=true', () {
      final res = CerAnswerMatcher.match('Ку кӗнеке', 'Ку кӗнеке.');
      expect(res.verdict, CerVerdict.exact);
      expect(res.cer, 0.0);
      expect(res.accepted, isTrue);
    });

    test('normalizes Latin lookalikes (ă ĕ ÿ ç) before matching', () {
      final res = CerAnswerMatcher.match('Ку кĕнеке', 'Ку кӗнеке.');
      expect(res.verdict, CerVerdict.exact);
      expect(res.cer, 0.0);
      expect(res.accepted, isTrue);
    });

    test('detects diacritic-only slips without failing acceptance', () {
      final r1 = CerAnswerMatcher.match('Ку кенеке', 'Ку кӗнеке.');
      expect(r1.verdict, CerVerdict.diacriticSlip);
      expect(r1.accepted, isTrue);
      expect(r1.missedDiacritics, ['ӗ']);

      final r2 = CerAnswerMatcher.match(
        'Манан кенеке сук',
        'Манӑн кӗнеке ҫук.',
      );
      expect(r2.verdict, CerVerdict.diacriticSlip);
      expect(r2.accepted, isTrue);
      expect(r2.missedDiacritics, containsAll(['ӑ', 'ӗ', 'ҫ']));
    });

    test('accepts minor typo when CER <= 0.15', () {
      // 1 insertion in a 10-char phrase => CER = 0.10 <= 0.15
      final res = CerAnswerMatcher.match('Ку кӗнекке', 'Ку кӗнеке.');
      expect(res.verdict, CerVerdict.acceptedFuzzy);
      expect(res.cer, lessThanOrEqualTo(kCerAcceptanceThreshold));
      expect(res.accepted, isTrue);
    });

    test(
      'distinguishes suffix/affix error from stem mismatch even at low CER',
      () {
        final suffix = CerAnswerMatcher.match('Эпӗ хуларе', 'Эпӗ хулара.');
        expect(suffix.cer, lessThanOrEqualTo(kCerAcceptanceThreshold));
        expect(suffix.verdict, CerVerdict.suffixError);
        expect(suffix.accepted, isFalse);

        final personErr = CerAnswerMatcher.match(
          'Эпӗ килте вулатӑн.',
          'Эпӗ килте вулатӑп.',
        );
        expect(personErr.verdict, CerVerdict.suffixError);
        expect(personErr.accepted, isFalse);

        final grammarErr = CerAnswerMatcher.match(
          'Эпӗ вулатӑп',
          'Эпӗ вуламастӑп.',
        );
        expect(grammarErr.verdict, CerVerdict.suffixError);
        expect(grammarErr.accepted, isFalse);
        expect(grammarErr.suffixHint, isNotNull);

        final stemErr = CerAnswerMatcher.match('Эпӗ ҫыратӑп', 'Эпӗ вулатӑп.');
        expect(stemErr.verdict, CerVerdict.stemMismatch);
        expect(stemErr.accepted, isFalse);
      },
    );
  });

  group('sha256Hex', () {
    test('matches standard NIST SHA-256 vectors', () {
      expect(
        sha256Hex(const []),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
      expect(
        sha256Hex(utf8.encode('abc')),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });
  });

  group('SpeechModelManager & graceful fallbacks', () {
    late Directory tempDir;
    late SpeechModelManager manager;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('speech_models_test_');
      manager = SpeechModelManager(baseDirProvider: () async => tempDir);
    });

    tearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    Future<void> writeFakeModel(SpeechModelId id) async {
      final spec = kSpeechModelSpecs[id]!;
      final dir = await manager.modelDirectory(id);
      await dir.create(recursive: true);
      for (final fileName in spec.files.keys) {
        final size = spec.minFileBytes[fileName] ?? 4;
        await File(p.join(dir.path, fileName))
            .writeAsBytes(List.filled(size, 1));
      }
    }

    test(
      'reports notDownloaded when absent and ready when files exist',
      () async {
        expect(await manager.isSttReady(), isFalse);
        expect(await manager.isTtsReady(), isFalse);
        expect(
          (await manager.checkStatus(SpeechModelId.whisperSmall)).state,
          SpeechModelState.notDownloaded,
        );

        await writeFakeModel(SpeechModelId.whisperSmall);
        await writeFakeModel(SpeechModelId.sileroVad);
        await writeFakeModel(SpeechModelId.mmsTtsChv);

        expect(await manager.isSttReady(), isTrue);
        expect(await manager.isTtsReady(), isTrue);

        manager.selectSttModel(SpeechModelId.whisperTurbo);
        expect(await manager.isSttReady(), isFalse);

        await writeFakeModel(SpeechModelId.whisperTurbo);
        expect(await manager.isSttReady(), isTrue);

        await manager.deleteModel(SpeechModelId.whisperTurbo);
        expect(await manager.isSttReady(), isFalse);
      },
    );

    test('downloadModel handles unreachable server gracefully without .tmp leftovers', () async {
      final sileroDir = await manager.modelDirectory(SpeechModelId.sileroVad);
      await sileroDir.create(recursive: true);
      final staleTmp = File(p.join(sileroDir.path, 'silero_vad.onnx.tmp'));
      await staleTmp.writeAsBytes([1, 2, 3]);

      final failingManager = SpeechModelManager(
        baseDirProvider: () async => tempDir,
        httpClientFactory: () => _FailingHttpClient(),
      );

      final res = await failingManager.downloadModel(
        SpeechModelId.sileroVad,
        timeout: const Duration(milliseconds: 200),
      );
      expect(res.state, SpeechModelState.error);
      expect(res.errorMessage, isNotNull);
      expect(staleTmp.existsSync(), isFalse);
      expect(await failingManager.isSttReady(), isFalse);
    });

    test(
      'STT & TTS services fall back to Unavailable when models are missing',
      () async {
        final stt = SherpaOfflineSttService(manager);
        final tts = SherpaOfflineTtsService(manager);
        addTearDown(stt.dispose);
        addTearDown(tts.dispose);

        expect(await stt.isAvailable(), isFalse);
        expect(await tts.isAvailable(), isFalse);

        expect(await stt.startListening(), isA<SttUnavailable>());
        expect(await stt.stopAndTranscribe(), isA<SttUnavailable>());
        await stt.cancelListening();
        expect(SherpaOfflineSttService.maxPcmSamples, 16000 * 30);
        expect(await tts.speak('Ку кӗнеке.'), isA<TtsUnavailable>());
      },
    );

    test('downloadModel rejects size/SHA-256 mismatch, cellular block, and cancelToken', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      server.listen((req) async {
        req.response.statusCode = HttpStatus.ok;
        req.response.add(utf8.encode('bad-payload'));
        await req.response.close();
      });

      final specs = {
        SpeechModelId.sileroVad: SpeechModelSpec(
          id: SpeechModelId.sileroVad,
          folderName: 'silero-vad',
          displayName: 'Test VAD',
          description: 'test',
          approxSizeMb: 2,
          files: {
            'silero_vad.onnx': 'http://127.0.0.1:${server.port}/vad.onnx',
          },
          minFileBytes: const {'silero_vad.onnx': 5},
          expectedSha256: const {
            'silero_vad.onnx': '0000000000000000000000000000000000000000000000000000000000000000',
          },
        ),
      };

      String? persisted;
      final hardened = SpeechModelManager(
        baseDirProvider: () async => tempDir,
        specs: specs,
        isUnmeteredNetwork: () async => false,
        loadPersistedSttModel: () async => persisted,
        savePersistedSttModel: (v) async => persisted = v,
      );

      // Cellular blocked by default.
      final cellularRes = await hardened.downloadModel(SpeechModelId.sileroVad);
      expect(cellularRes.state, SpeechModelState.error);
      expect(cellularRes.errorMessage, contains('Wi-Fi'));

      // Allowed cellular, but SHA-256 mismatch rejects payload.
      final hashRes = await hardened.downloadModel(
        SpeechModelId.sileroVad,
        allowCellular: true,
      );
      expect(hashRes.state, SpeechModelState.error);
      expect(hashRes.errorMessage, contains('SHA-256'));
      expect(
        await hardened.checkStatus(SpeechModelId.sileroVad),
        isA<SpeechModelStatus>().having(
          (s) => s.state,
          'state',
          SpeechModelState.notDownloaded,
        ),
      );

      // Cancel token aborts cleanly.
      final cancelToken = DownloadCancelToken()..cancel();
      final cancelRes = await hardened.downloadModel(
        SpeechModelId.sileroVad,
        allowCellular: true,
        cancelToken: cancelToken,
      );
      expect(cancelRes.state, SpeechModelState.error);

      // Persisted STT selection survives recreation.
      hardened.selectSttModel(SpeechModelId.whisperTurbo);
      expect(persisted, 'whisperTurbo');
      final restored = SpeechModelManager(
        baseDirProvider: () async => tempDir,
        loadPersistedSttModel: () async => persisted,
      );
      expect(
        await restored.initPersistedSelection(),
        SpeechModelId.whisperTurbo,
      );
    });

    test('downloadModel supports HTTP Range 206 resume, 200 fallback, 416 recovery, and corrupt .part cleanup', () async {
      final fullPayload = utf8.encode('0123456789abcdefghijklmnopqrstuvwxyz');
      final fullHash = sha256Hex(fullPayload);
      final recordedRanges = <String?>[];
      var mode = 'interrupt';

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      server.listen((req) async {
        final range = req.headers.value(HttpHeaders.rangeHeader);
        recordedRanges.add(range);

        if (mode == 'interrupt') {
          req.response.statusCode = HttpStatus.ok;
          req.response.headers.set(
            HttpHeaders.contentLengthHeader,
            fullPayload.length,
          );
          req.response.bufferOutput = false;
          req.response.add(fullPayload.sublist(0, 10));
          await req.response.flush();
          await Future<void>.delayed(const Duration(milliseconds: 50));
          try {
            req.response.add(fullPayload.sublist(10));
            await req.response.close();
          } catch (_) {}
          return;
        }

        if (mode == 'resume206' &&
            range != null &&
            range.startsWith('bytes=')) {
          final start = int.parse(
            range.substring('bytes='.length, range.indexOf('-')),
          );
          final tail = fullPayload.sublist(start);
          req.response.statusCode = HttpStatus.partialContent;
          req.response.headers.set(
            HttpHeaders.contentRangeHeader,
            'bytes $start-${fullPayload.length - 1}/${fullPayload.length}',
          );
          req.response.headers.set(
            HttpHeaders.contentLengthHeader,
            tail.length,
          );
          req.response.add(tail);
          await req.response.close();
          return;
        }

        if (mode == '416_once' && range != null) {
          mode = 'full200';
          req.response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
          await req.response.close();
          return;
        }

        if (mode == '416_always') {
          req.response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
          await req.response.close();
          return;
        }

        // full200 fallback (ignores Range).
        req.response.statusCode = HttpStatus.ok;
        req.response.headers.set(
          HttpHeaders.contentLengthHeader,
          fullPayload.length,
        );
        req.response.add(fullPayload);
        await req.response.close();
      });

      final specs = {
        SpeechModelId.sileroVad: SpeechModelSpec(
          id: SpeechModelId.sileroVad,
          folderName: 'silero-vad',
          displayName: 'Test VAD',
          description: 'test',
          approxSizeMb: 2,
          files: {
            'silero_vad.onnx': 'http://127.0.0.1:${server.port}/vad.onnx',
          },
          minFileBytes: {'silero_vad.onnx': fullPayload.length},
          expectedSha256: {'silero_vad.onnx': fullHash},
        ),
      };

      final resumeMgr = SpeechModelManager(
        baseDirProvider: () async => tempDir,
        specs: specs,
      );
      final dir = await resumeMgr.modelDirectory(SpeechModelId.sileroVad);
      final partFile = File(p.join(dir.path, 'silero_vad.onnx.part'));
      final targetFile = File(p.join(dir.path, 'silero_vad.onnx'));

      // 1. Interrupted download keeps .part for resume.
      final cancel1 = DownloadCancelToken();
      final first = await resumeMgr.downloadModel(
        SpeechModelId.sileroVad,
        cancelToken: cancel1,
        onProgress: (p) {
          if (p > 0 && !cancel1.isCancelled) cancel1.cancel();
        },
      );
      expect(first.state, SpeechModelState.error);
      expect(partFile.existsSync(), isTrue);
      expect(partFile.lengthSync(), 10);

      // 2. Resume with 206 Partial Content completes and passes SHA-256.
      mode = 'resume206';
      final resumed = await resumeMgr.downloadModel(SpeechModelId.sileroVad);
      expect(resumed.state, SpeechModelState.ready);
      expect(recordedRanges.last, 'bytes=10-');
      expect(targetFile.readAsBytesSync(), fullPayload);
      expect(partFile.existsSync(), isFalse);

      // 3. Server ignoring Range (200 OK) truncates .part cleanly.
      await resumeMgr.deleteModel(SpeechModelId.sileroVad);
      await dir.create(recursive: true);
      await partFile.writeAsBytes(fullPayload.sublist(0, 5));
      mode = 'full200';
      final fallback = await resumeMgr.downloadModel(SpeechModelId.sileroVad);
      expect(fallback.state, SpeechModelState.ready);
      expect(targetFile.readAsBytesSync(), fullPayload);

      // 4. 416 Range Not Satisfiable deletes stale .part and retries from 0.
      await resumeMgr.deleteModel(SpeechModelId.sileroVad);
      await dir.create(recursive: true);
      await partFile.writeAsBytes(List.filled(fullPayload.length + 20, 7));
      mode = '416_once';
      final recovered = await resumeMgr.downloadModel(SpeechModelId.sileroVad);
      expect(recovered.state, SpeechModelState.ready);
      expect(targetFile.readAsBytesSync(), fullPayload);

      // 5. Persistent 416 fails cleanly.
      await resumeMgr.deleteModel(SpeechModelId.sileroVad);
      await dir.create(recursive: true);
      await partFile.writeAsBytes(List.filled(fullPayload.length + 20, 7));
      mode = '416_always';
      final failed416 = await resumeMgr.downloadModel(SpeechModelId.sileroVad);
      expect(failed416.state, SpeechModelState.error);

      // 6. Corrupt resumed .part failing SHA-256 is deleted.
      await resumeMgr.deleteModel(SpeechModelId.sileroVad);
      await dir.create(recursive: true);
      await partFile.writeAsBytes(List.filled(10, 99)); // corrupt prefix
      mode = 'resume206';
      final corrupt = await resumeMgr.downloadModel(SpeechModelId.sileroVad);
      expect(corrupt.state, SpeechModelState.error);
      expect(corrupt.errorMessage, contains('SHA-256'));
      expect(partFile.existsSync(), isFalse);
      expect(
        (await resumeMgr.checkStatus(SpeechModelId.sileroVad)).state,
        SpeechModelState.notDownloaded,
      );
    });

    test(
      'StubLocalTutorService reports unavailable and returns null',
      () async {
        const tutor = StubLocalTutorService();
        expect(tutor.isAvailable, isFalse);
        expect(
          await tutor.explainMistake(
            promptRu: 'Это книга.',
            userCv: 'Ку сӗтел.',
            expectedCv: 'Ку кӗнеке.',
            lessonPlfs: const ['Ку + [X].'],
          ),
          isNull,
        );
        expect(
          await tutor.generateMnemonic(
            frontRu: 'Это книга.',
            backCv: 'Ку кӗнеке.',
            lapses: 3,
          ),
          isNull,
        );
      },
    );
  });
}

class _FailingHttpClient implements HttpClient {
  @override
  Duration? connectionTimeout;

  @override
  Future<HttpClientRequest> getUrl(Uri url) =>
      Future.error(const SocketException('Network unreachable'));

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
