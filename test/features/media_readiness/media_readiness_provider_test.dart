import 'dart:io';

import 'package:echo_loop/features/audio_import/audio_import_models.dart';
import 'package:echo_loop/features/audio_import/audio_import_provider.dart';
import 'package:echo_loop/features/audio_import/podcast_audio_uri.dart';
import 'package:echo_loop/features/media_readiness/media_readiness.dart';
import 'package:echo_loop/features/media_readiness/media_readiness_provider.dart';
import 'package:echo_loop/models/audio_item.dart';
import 'package:echo_loop/providers/audio_library_provider.dart';
import 'package:echo_loop/providers/download_provider.dart';
import 'package:echo_loop/services/resource_download_registry.dart';
import 'package:echo_loop/utils/app_data_dir.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../helpers/mock_providers.dart';

class _IdlePodcastDownload extends PodcastDownloadController {
  @override
  Map<String, AudioImportState> build() => const {};
}

class _DownloadingPodcast extends PodcastDownloadController {
  @override
  Map<String, AudioImportState> build() => {
    'podcast-audio': const AudioImportDownloading(
      displayName: 'https://example.com/puma.mp3',
      progress: -1,
    ),
  };
}

void main() {
  const audioId = 'local-audio-1';
  const relativePath = 'audios/local/audio-1.m4a';

  late Directory dataDir;
  late ProviderContainer container;

  setUp(() async {
    dataDir = await Directory.systemTemp.createTemp('media_readiness_test');
    await File(p.join(dataDir.path, relativePath)).create(recursive: true);
    appDataDirectoryOverride = dataDir;
    final item = AudioItem(
      id: audioId,
      name: 'Local audio',
      addedDate: DateTime(2026, 11, 1),
      audioPath: relativePath,
    );
    container = ProviderContainer(
      overrides: dedupeOverrides([
        audioLibraryProvider.overrideWith(
          () => TestAudioLibrary(AudioLibraryState(audioItems: [item])),
        ),
        podcastDownloadControllerProvider.overrideWith(_IdlePodcastDownload.new),
      ]),
    );
  });

  tearDown(() async {
    container.dispose();
    appDataDirectoryOverride = null;
    await dataDir.delete(recursive: true);
  });

  test('库刷新重建条目对象（路径不变）时，就绪状态不得回退为校验中', () async {
    final seen = <MediaReadiness>[];
    final subscription = container.listen(
      mediaReadinessProvider(audioId),
      (_, next) => seen.add(next),
      fireImmediately: true,
    );
    addTearDown(subscription.close);

    // 等待首次文件校验完成，进入就绪态。
    await container.read(localMediaFileExistsProvider(audioId).future);
    expect(container.read(mediaReadinessProvider(audioId)), isA<MediaReady>());

    seen.clear();
    final current = container
        .read(audioLibraryProvider)
        .audioItems
        .firstWhere((item) => item.id == audioId);
    await container
        .read(audioLibraryProvider.notifier)
        .updateAudioItem(current.copyWith(name: 'Renamed'));
    await container.read(localMediaFileExistsProvider(audioId).future);

    expect(seen.whereType<MediaChecking>(), isEmpty);
    expect(container.read(mediaReadinessProvider(audioId)), isA<MediaReady>());
  });

  test('播客条目在登记表中排队时，计划页状态为排队而不是下载中', () async {
    const url = 'https://example.com/puma.mp3';
    final registry = ResourceDownloadRegistry();
    final remote = AudioItem(
      id: 'podcast-audio',
      name: 'Puma',
      addedDate: DateTime(2026, 11, 1),
      podcastEnclosureUrl: url,
    );
    final queuedContainer = ProviderContainer(
      overrides: dedupeOverrides([
        audioLibraryProvider.overrideWith(
          () => TestAudioLibrary(AudioLibraryState(audioItems: [remote])),
        ),
        resourceDownloadRegistryProvider.overrideWithValue(registry),
        podcastDownloadControllerProvider.overrideWith(
          _DownloadingPodcast.new,
        ),
      ]),
    );
    addTearDown(queuedContainer.dispose);
    final queuedKey = podcastResourceKey(url)!;

    // 登记表中该资源仍为排队（尚未收到开始传输的回报）。
    registry.acquire(key: queuedKey, savePath: '/tmp/puma.part');
    final sub = queuedContainer.listen(resourceDownloadsProvider, (_, __) {});
    addTearDown(sub.close);
    await Future<void>.delayed(Duration.zero);

    expect(
      queuedContainer.read(mediaReadinessProvider('podcast-audio')),
      isA<MediaQueued>(),
    );
    expect(
      queuedContainer.read(mediaDownloadQueuedProvider('podcast-audio')),
      isTrue,
    );
  });
}
