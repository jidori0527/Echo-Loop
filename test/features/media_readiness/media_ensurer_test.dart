import 'package:echo_loop/features/audio_import/audio_import_models.dart';
import 'package:echo_loop/features/audio_import/audio_import_provider.dart';
import 'package:echo_loop/features/media_readiness/media_provisioner.dart';
import 'package:echo_loop/features/media_readiness/media_readiness_provider.dart';
import 'package:echo_loop/models/audio_item.dart';
import 'package:echo_loop/providers/audio_library_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/mock_providers.dart';

/// 记录下载调用；启动后把状态置为下载中，模拟真实播客下载器。
class _RecordingPodcastDownload extends PodcastDownloadController {
  _RecordingPodcastDownload([this.initial = const {}]);

  final Map<String, AudioImportState> initial;
  final List<String> downloadedIds = [];

  @override
  Map<String, AudioImportState> build() => Map.of(initial);

  @override
  Future<bool> downloadPodcastEpisode(AudioItem item) async {
    downloadedIds.add(item.id);
    state = {
      ...state,
      item.id: const AudioImportDownloading(
        displayName: 'https://example.com/ep.mp3',
        progress: -1,
      ),
    };
    return true;
  }
}

AudioItem _podcast({String? audioPath}) => AudioItem(
  id: 'episode-1',
  name: 'Episode',
  addedDate: DateTime(2026, 10, 31),
  podcastEpisodeGuid: 'guid-1',
  podcastEnclosureUrl: 'https://example.com/ep.mp3',
  audioPath: audioPath,
);

void main() {
  late _RecordingPodcastDownload podcast;

  ProviderContainer makeContainer(
    AudioItem item, {
    Map<String, AudioImportState> podcastState = const {},
    bool localFileExists = false,
  }) {
    podcast = _RecordingPodcastDownload(podcastState);
    final container = ProviderContainer(
      overrides: dedupeOverrides([
        audioLibraryProvider.overrideWith(
          () => TestAudioLibrary(AudioLibraryState(audioItems: [item])),
        ),
        podcastDownloadControllerProvider.overrideWith(() => podcast),
        localMediaFileExistsProvider(item.id)
            .overrideWith((ref) => Future.value(localFileExists)),
      ]),
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> ensure(ProviderContainer container, String id) async {
    await container.read(mediaEnsurerProvider).ensure(id);
  }

  test('播客单集未下载时启动音频下载', () async {
    final container = makeContainer(_podcast());

    await ensure(container, 'episode-1');

    expect(podcast.downloadedIds, ['episode-1']);
  });

  test('下载已在进行中时不重复启动（幂等）', () async {
    final container = makeContainer(_podcast());

    await ensure(container, 'episode-1');
    await ensure(container, 'episode-1');

    expect(podcast.downloadedIds, ['episode-1']);
  });

  test('失败后再次 ensure 视为用户重试并重新启动', () async {
    final container = makeContainer(
      _podcast(),
      podcastState: {
        'episode-1': AudioImportFailed(
          const AudioImportException(AudioImportFailureCode.network, 'network'),
          audioItemId: 'episode-1',
        ),
      },
    );

    await ensure(container, 'episode-1');

    expect(podcast.downloadedIds, ['episode-1']);
  });

  test('已就绪时不下载', () async {
    final container = makeContainer(
      _podcast(audioPath: 'audios/podcast/episode-1.m4a'),
      localFileExists: true,
    );

    await ensure(container, 'episode-1');

    expect(podcast.downloadedIds, isEmpty);
  });

  test('已下架条目不下载', () async {
    final container = makeContainer(
      _podcast().copyWith(communityUnavailableAt: DateTime(2026, 10, 31)),
    );

    await ensure(container, 'episode-1');

    expect(podcast.downloadedIds, isEmpty);
  });

  test('没有下载来源的本地条目不触发任何下载', () async {
    final container = makeContainer(
      AudioItem(id: 'local', name: 'Local', addedDate: DateTime(2026, 10, 31)),
    );

    await ensure(container, 'local');

    expect(podcast.downloadedIds, isEmpty);
  });

  test('ensure 之后计划页读取的就绪状态进入下载中', () async {
    final container = makeContainer(_podcast());

    await ensure(container, 'episode-1');

    expect(
      container.read(mediaDownloadSnapshotProvider('episode-1')),
      isNotNull,
    );
  });

  test('进入页面时未下载则自动启动下载', () async {
    final container = makeContainer(_podcast());

    await container.read(mediaEnsurerProvider).ensureOnEntry('episode-1');

    expect(podcast.downloadedIds, ['episode-1']);
  });

  test('进入页面时遇到失败状态不自动重试，由占位页的按钮重试', () async {
    final container = makeContainer(
      _podcast(),
      podcastState: {
        'episode-1': AudioImportFailed(
          const AudioImportException(AudioImportFailureCode.network, 'network'),
          audioItemId: 'episode-1',
        ),
      },
    );

    await container.read(mediaEnsurerProvider).ensureOnEntry('episode-1');

    expect(podcast.downloadedIds, isEmpty);
  });
}
