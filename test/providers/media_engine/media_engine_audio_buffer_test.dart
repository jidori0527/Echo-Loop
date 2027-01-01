import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:echo_loop/features/onboarding_survey/providers/onboarding_survey_provider.dart'
    show sharedPreferencesProvider;
import 'package:echo_loop/models/audio_item.dart';
import 'package:echo_loop/providers/media_engine/media_engine_provider.dart';
import 'package:echo_loop/services/media_session_router.dart';
import 'package:echo_loop/services/player/audio_buffer_policy.dart';
import 'package:echo_loop/utils/app_data_dir.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/mock_providers.dart';
import '../../helpers/shared/fake_media_player_backend.dart';

/// 记录音频输出缓冲与 open 的先后顺序，验证缓冲由历史断音次数决定。
class _AudioBufferLoadOrderBackend extends FakeMediaPlayerBackend {
  final loadOrder = <String>[];

  @override
  Future<void> setAudioOutputBuffer(Duration buffer) {
    loadOrder.add('buffer:${buffer.inMilliseconds}');
    return super.setAudioOutputBuffer(buffer);
  }

  @override
  Future<void> open(
    String filePath, {
    Duration initialPosition = Duration.zero,
  }) {
    loadOrder.add('open');
    return super.open(filePath, initialPosition: initialPosition);
  }
}

/// 媒体引擎音频缓冲自适应：历史 0 保持 50ms，历史 2 放宽到 100ms。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _AudioBufferLoadOrderBackend backend;
  late MediaSessionRouter router;
  late ProviderContainer container;
  late Directory appDir;
  late File mediaFile;

  setUp(() async {
    backend = _AudioBufferLoadOrderBackend();
    router = MediaSessionRouter(defaultHandler: BaseAudioHandler());
    appDir = await Directory.systemTemp.createTemp('echo-loop-audio-buffer-');
    appDataDirectoryOverride = appDir;
    mediaFile = File('${appDir.path}/echo-loop-video-test.mp4');
    await mediaFile.writeAsBytes(const [0, 1, 2]);
  });

  tearDown(() async {
    container.dispose();
    appDataDirectoryOverride = null;
    if (await appDir.exists()) await appDir.delete(recursive: true);
  });

  AudioItem item() => AudioItem(
    id: 'video-1',
    name: 'Video',
    audioPath: 'echo-loop-video-test.mp4',
    addedDate: DateTime(2026, 7, 24),
  );

  Future<void> initContainer({required int? history}) async {
    SharedPreferences.setMockInitialValues(
      history == null
          ? <String, Object>{}
          : {audioBufferUnderrunsStorageKey: history},
    );
    final preferences = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: dedupeOverrides([
        sharedPreferencesProvider.overrideWithValue(preferences),
        mediaBackendFactoryProvider.overrideWithValue(() => backend),
        mediaSessionRouterProvider.overrideWithValue(router),
      ]),
    );
  }

  test('历史为 0 时仍设置 50ms，且缓冲调用排在 open 之前', () async {
    await initContainer(history: null);
    final engine = container.read(mediaEngineProvider.notifier);

    await engine.loadMedia(item(), 1.0);

    expect(backend.loadOrder, ['buffer:50', 'open']);
    expect(backend.audioOutputBufferCalls, const [Duration(milliseconds: 50)]);
  });

  test('历史为 2 时本次 open 放宽到 100ms，顺序仍在 open 之前', () async {
    await initContainer(history: 2);
    final engine = container.read(mediaEngineProvider.notifier);

    await engine.loadMedia(item(), 1.0);

    expect(backend.loadOrder, ['buffer:100', 'open']);
    expect(backend.audioOutputBufferCalls, const [Duration(milliseconds: 100)]);
  });

  test('历史超过上限时按 120ms 封顶', () async {
    await initContainer(history: 10);
    final engine = container.read(mediaEngineProvider.notifier);

    await engine.loadMedia(item(), 1.0);

    expect(backend.loadOrder, ['buffer:120', 'open']);
  });
}
