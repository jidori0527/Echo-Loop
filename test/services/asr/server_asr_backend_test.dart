import 'dart:async';

import 'package:echo_loop/models/speech_practice_models.dart';
import 'package:echo_loop/services/asr/server_asr_backend.dart';
import 'package:echo_loop/services/speech_practice_platform.dart';
import 'package:flutter_test/flutter_test.dart';

/// 只需要 events / shutdown 的假平台；其它接口不会在本文件被调用。
class _FakeSpeechPracticePlatform implements SpeechPracticePlatform {
  final StreamController<SpeechPracticeEvent> controller =
      StreamController<SpeechPracticeEvent>.broadcast();
  int shutdownCalls = 0;

  @override
  Stream<SpeechPracticeEvent> get events => controller.stream;

  @override
  Future<void> shutdown() async {
    shutdownCalls += 1;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

void main() {
  group('ServerAsrBackend', () {
    test('直接透传平台事件（停止录音后不再额外转写一遍）', () async {
      final platform = _FakeSpeechPracticePlatform();
      final backend = ServerAsrBackend(platform: platform);
      final events = <SpeechPracticeEvent>[];
      final sub = backend.events.listen(events.add);

      platform.controller.add(
        const SpeechPracticeEvent(
          type: SpeechPracticeEventType.finalTranscriptReady,
          promptId: 'p1',
          transcript: '',
        ),
      );
      await pumpEventQueue();

      expect(events, hasLength(1));
      expect(events.single.promptId, 'p1');
      expect(events.single.transcript, '');

      await sub.cancel();
      await backend.shutdown();
      expect(platform.shutdownCalls, 1);
      await platform.controller.close();
    });
  });
}
