// TranscriptionTaskManager 单元测试
//
// 测试转录任务的完整生命周期、状态转换、错误处理和取消逻辑。
// 通过 mock TranscriptionApiClient 和 TranscriptionFileOps 避免真实 I/O。
import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:echo_loop/database/app_database.dart' as db;
import 'package:echo_loop/database/providers.dart';
import 'package:echo_loop/features/audio_import/audio_finalization_service.dart';
import 'package:echo_loop/features/ai_support/ai_quota_rejection.dart';
import 'package:echo_loop/features/ai_support/entitlement_provider.dart'
    show entitlementQuotaDivergenceHandlerProvider;
import 'package:echo_loop/features/audio_import/audio_import_models.dart';
import 'package:echo_loop/features/audio_import/audio_transcode_service.dart';
import 'package:echo_loop/features/remote_config/remote_config.dart';
import 'package:echo_loop/features/remote_config/remote_config_providers.dart';
import 'package:echo_loop/features/audio_import/transcription_audio_extractor.dart';
import 'package:echo_loop/features/audio_import/transcription_audio_segmenter.dart';
import 'package:echo_loop/models/audio_item.dart';
import 'package:echo_loop/models/german_region.dart';
import 'package:echo_loop/models/word_timestamp.dart';
import 'package:echo_loop/providers/audio_library_provider.dart';
import 'package:echo_loop/providers/german_region_provider.dart';
import 'package:echo_loop/providers/settings_provider.dart';
import 'package:echo_loop/providers/transcription_task_provider.dart';
import 'package:echo_loop/services/subtitle_auto_align_service.dart';
import 'package:echo_loop/services/transcription_api_client.dart';
import 'package:echo_loop/utils/srt_generator.dart';
import 'package:echo_loop/utils/transcription_segment_planner.dart';
import 'package:flutter_riverpod/misc.dart';

import '../helpers/mock_providers.dart';

import 'package:echo_loop/database/app_database.dart'
    show configureAppDatabaseConnection;

// ─── Mock 类 ──────────────────────────────────────────────

class MockTranscriptionApiClient extends Mock
    implements TranscriptionApiClient {}

class MockTranscriptionFileOps extends Mock implements TranscriptionFileOps {}

class MockSubtitleAutoAlignService extends Mock
    implements SubtitleAutoAlignService {}

class FakeAudioItem extends Fake implements AudioItem {}

/// 转录后转码桩：返回预设结果或抛异常，记录调用次数。
class _FakeFinalizationService extends AudioFinalizationService {
  _FakeFinalizationService({this.result, this.error});

  final FinalizedAudio? result;
  final Object? error;
  int calls = 0;

  @override
  Future<FinalizedAudio> transcodeExisting({
    required Directory dataDir,
    required String relativePath,
  }) async {
    calls++;
    if (error != null) throw error!;
    return result!;
  }
}

/// 视频抽音轨桩：返回预设临时路径（null 表示抽取失败），记录调用与入参。
class _FakeAudioExtractor extends TranscriptionAudioExtractor {
  _FakeAudioExtractor({this.output});

  /// 抽取产物路径；null 模拟抽取失败（调用方回退上传原视频）。
  final String? output;
  int calls = 0;
  String? lastVideoPath;

  @override
  Future<String?> extractAudioTrack({
    required Directory dataDir,
    required String videoAbsolutePath,
  }) async {
    calls++;
    lastVideoPath = videoAbsolutePath;
    return output;
  }
}

/// 上传前压缩桩：不跑 ffmpeg，只造一个输出文件并记录调用次数。
class _FakeTranscodeService extends Fake implements AudioTranscodeService {
  int calls = 0;

  @override
  Future<bool> transcodeForTranscriptionUpload({
    required File source,
    required File output,
  }) async {
    calls++;
    await output.writeAsBytes(const [1, 2, 3]);
    return true;
  }
}

class _RecordingTranscodeService extends _FakeTranscodeService {
  final List<File> outputs = [];

  @override
  Future<bool> transcodeForTranscriptionUpload({
    required File source,
    required File output,
  }) {
    outputs.add(output);
    return super.transcodeForTranscriptionUpload(
      source: source,
      output: output,
    );
  }
}

/// 固定地区设置，验证分片提交沿用地级语言变体。
class _FixedGermanRegion extends GermanRegionController {
  _FixedGermanRegion(this.fixedRegion);

  final GermanRegion fixedRegion;

  @override
  GermanRegion build() => fixedRegion;

  @override
  Future<GermanRegion> ensureLoaded() async => state;
}

/// 分段器桩：记录限制与路径参数，按给定分片范围在输出目录生成占位文件。
///
/// 支持取消门（prepareGate/prepareStarted）与首次压缩失败，用于验证取消和
/// 重试路径的临时文件清理。
class _FakeAudioSegmenter extends TranscriptionAudioSegmenter {
  _FakeAudioSegmenter({
    this.probeResult,
    this.ranges,
    this.failFirstPrepare = false,
    this.prepareStarted,
    this.prepareGate,
  });

  final Duration? probeResult;

  /// 分片毫秒范围；为空时按实际时长均分成两片。
  final List<({int startMs, int endMs})>? ranges;
  bool failFirstPrepare;
  final Completer<void>? prepareStarted;
  final Completer<void>? prepareGate;

  int probeCalls = 0;
  int prepareCalls = 0;
  String? lastProbePath;
  String? lastSourcePath;
  Duration? lastKnownDuration;
  int? lastMaxDurationSeconds;
  int? lastMaxUploadBytes;
  Directory? lastOutputDir;
  final List<Directory> outputDirs = [];

  @override
  Future<Duration?> probeDuration(String mediaPath) async {
    probeCalls += 1;
    lastProbePath = mediaPath;
    return probeResult;
  }

  @override
  Future<PreparedTranscriptionAudio> prepare({
    required String sourcePath,
    required Directory outputDir,
    required int maxDurationSeconds,
    required int maxUploadBytes,
    required bool Function() isCancelled,
    Duration? knownDuration,
    void Function(int completed, int total)? onProgress,
  }) async {
    prepareCalls += 1;
    lastSourcePath = sourcePath;
    lastKnownDuration = knownDuration;
    lastMaxDurationSeconds = maxDurationSeconds;
    lastMaxUploadBytes = maxUploadBytes;
    lastOutputDir = outputDir;
    outputDirs.add(outputDir);
    await outputDir.create(recursive: true);
    await File('${outputDir.path}/preparing_$prepareCalls.tmp')
        .writeAsString('preparing');

    final actualDuration =
        knownDuration ?? probeResult ?? const Duration(seconds: 120);
    final requestedRanges =
        ranges ??
        [
          (startMs: 0, endMs: actualDuration.inMilliseconds ~/ 2),
          (
            startMs: actualDuration.inMilliseconds ~/ 2,
            endMs: actualDuration.inMilliseconds,
          ),
        ];
    onProgress?.call(0, requestedRanges.length);
    if (prepareStarted != null && !prepareStarted!.isCompleted) {
      prepareStarted!.complete();
    }
    if (prepareGate != null) {
      await prepareGate!.future;
    }
    if (isCancelled()) {
      throw const TranscriptionSegmentException(
        TranscriptionSegmentFailure.cancelled,
      );
    }
    if (failFirstPrepare && prepareCalls == 1) {
      failFirstPrepare = false;
      throw const TranscriptionSegmentException(
        TranscriptionSegmentFailure.compression,
      );
    }

    final segments = <PreparedTranscriptionSegment>[];
    for (var i = 0; i < requestedRanges.length; i++) {
      final rangeMs = requestedRanges[i];
      final file = File('${outputDir.path}/seg_$i.m4a');
      await file.writeAsBytes(List<int>.filled(128, i + 1), flush: true);
      segments.add(
        PreparedTranscriptionSegment(
          range: TranscriptionSegmentRange(
            index: i,
            startMs: rangeMs.startMs,
            endMs: rangeMs.endMs,
          ),
          filePath: file.path,
          fileSize: 128,
        ),
      );
      onProgress?.call(segments.length, requestedRanges.length);
    }
    return PreparedTranscriptionAudio(
      actualDuration: actualDuration,
      segments: segments,
    );
  }
}

// ─── 测试辅助 ──────────────────────────────────────────────

/// 创建测试用 AudioItem
AudioItem _testAudioItem({
  String id = 'test-audio-1',
  String name = 'Test Audio',
  String audioPath = 'audios/test.mp3',
  String? audioSha256,
  String? originalAudioSha256,
}) {
  return AudioItem(
    id: id,
    name: name,
    audioPath: audioPath,
    addedDate: DateTime(2026),
    totalDuration: 120,
    sentenceCount: 0,
    wordCount: 0,
    audioSha256: audioSha256,
    originalAudioSha256: originalAudioSha256,
  );
}

/// 创建 ProviderContainer 并注入 mock
///
/// [audioItems] 初始音频列表，默认包含一个测试音频。
ProviderContainer _createContainer({
  required MockTranscriptionApiClient mockApi,
  required MockTranscriptionFileOps mockFileOps,
  required db.AppDatabase database,
  MockSubtitleAutoAlignService? mockAutoAlignService,
  AudioFinalizationService? finalizationService,
  TranscriptionAudioExtractor? audioExtractor,
  AudioTranscodeService? transcodeService,
  TranscriptionAudioSegmenter? audioSegmenter,
  RemoteTranscriptionLimits? remoteLimits,
  GermanRegion? germanRegion,
  List<AudioItem>? audioItems,
  void Function(String context)? quotaDivergenceHandler,
}) {
  final overrides = <Override>[
    transcriptionApiClientProvider.overrideWithValue(mockApi),
    transcriptionFileOpsProvider.overrideWithValue(mockFileOps),
    appDatabaseProvider.overrideWithValue(database),
    audioLibraryProvider.overrideWith(TestAudioLibrary.new),
    // 避免 402 路径实例化真实订阅栈（E7 收敛信号在测试中默认 no-op）。
    entitlementQuotaDivergenceHandlerProvider.overrideWithValue(
      quotaDivergenceHandler ?? (_) {},
    ),
    analyticsOverride(),
  ];
  if (finalizationService != null) {
    overrides.add(
      transcriptionFinalizationServiceProvider.overrideWithValue(
        finalizationService,
      ),
    );
  }
  if (audioExtractor != null) {
    overrides.add(
      transcriptionAudioExtractorProvider.overrideWithValue(audioExtractor),
    );
  }
  if (transcodeService != null) {
    overrides.add(
      transcriptionUploadTranscodeServiceProvider.overrideWithValue(
        transcodeService,
      ),
    );
  }
  overrides.add(
    transcriptionAudioSegmenterProvider.overrideWithValue(
      audioSegmenter ?? _FakeAudioSegmenter(),
    ),
  );
  if (germanRegion != null) {
    overrides.add(
      germanRegionProvider.overrideWith(() => _FixedGermanRegion(germanRegion)),
    );
  }
  if (remoteLimits != null) {
    overrides.add(
      remoteTranscriptionLimitsProvider.overrideWithValue(remoteLimits),
    );
  }
  if (mockAutoAlignService != null) {
    overrides.add(
      subtitleAutoAlignServiceProvider.overrideWithValue(mockAutoAlignService),
    );
  }
  final container = ProviderContainer(overrides: overrides);
  // 初始化音频库
  final items = audioItems ?? [_testAudioItem()];
  (container.read(audioLibraryProvider.notifier) as TestAudioLibrary).setItems(
    items,
  );
  return container;
}

/// 把测试音频行插入内存 DB，让 saveTranscriptContent 的 UPDATE 能命中。
Future<void> _seedAudioRows(
  db.AppDatabase database,
  List<AudioItem> items,
) async {
  for (final item in items) {
    await database
        .into(database.audioItems)
        .insert(
          db.AudioItemsCompanion.insert(
            id: item.id,
            name: item.name,
            audioPath: Value(item.audioPath),
            addedDate: item.addedDate,
            audioSha256: Value(item.audioSha256),
            originalAudioSha256: Value(item.originalAudioSha256),
            updatedAt: DateTime(2026),
          ),
        );
  }
}

void main() {
  late MockTranscriptionApiClient mockApi;
  late MockTranscriptionFileOps mockFileOps;
  late MockSubtitleAutoAlignService mockAutoAlignService;
  late db.AppDatabase database;

  setUpAll(() {
    registerFallbackValue(FakeAudioItem());
  });

  setUp(() {
    mockApi = MockTranscriptionApiClient();
    mockFileOps = MockTranscriptionFileOps();
    mockAutoAlignService = MockSubtitleAutoAlignService();
    database = db.AppDatabase(
      NativeDatabase.memory(setup: configureAppDatabaseConnection),
    );

    // 所有调用 startTranscription 的测试都需要 getDataDir
    when(() => mockFileOps.getDataDir())
        .thenAnswer((_) async => Directory.systemTemp);
    when(
      () => mockAutoAlignService.alignIfPossible(
        audioPath: any(named: 'audioPath'),
        sentences: any(named: 'sentences'),
        words: any(named: 'words'),
      ),
    ).thenAnswer(
      (invocation) async =>
          invocation.namedArguments[#sentences]! as List<TranscriptSentence>,
    );
  });

  tearDown(() async {
    await database.close();
  });

  /// 构造带响应体的 DioException（模拟服务端非 2xx）
  DioException dioError(int statusCode, [Map<String, Object?>? data]) {
    final request = RequestOptions();
    return DioException.badResponse(
      statusCode: statusCode,
      requestOptions: request,
      response: Response<Map<String, Object?>>(
        requestOptions: request,
        statusCode: statusCode,
        data: data ?? {'error': 'Transcript not found'},
      ),
    );
  }

  /// 桩：上传前拉取已有字幕（不带 jobId）。默认 404 = 服务端没有字幕，走完整流程。
  void stubPrefetch({TranscriptResult? transcript, Object? error}) {
    when(
      () => mockApi.getTranscript(
        any(),
        any(),
        accessToken: any(named: 'accessToken'),
        mergeSentences: any(named: 'mergeSentences'),
      ),
    ).thenAnswer((_) async {
      if (transcript != null) return transcript;
      throw error ?? dioError(404);
    });
  }

  setUp(stubPrefetch);

  /// 桩：音频已存在 + 字幕缓存命中（返回「Hello world」），用于直达保存流程。
  void stubCachedTranscript({TranscriptResult? transcript}) {
    when(
      () => mockApi.getUploadUrl(
        sha256: any(named: 'sha256'),
        mimeType: any(named: 'mimeType'),
        fileSize: any(named: 'fileSize'),
        accessToken: any(named: 'accessToken'),
      ),
    ).thenAnswer(
      (_) async => const UploadUrlResponse(
        audioExists: true,
        objectName: 'user-audio/orig-sha.mp3',
        publicUrl: 'https://example.com/orig-sha.mp3',
      ),
    );
    when(
      () => mockApi.submitTranscription(
        durationSeconds: any(named: 'durationSeconds'),
        sha256: any(named: 'sha256'),
        fileName: any(named: 'fileName'),
        objectName: any(named: 'objectName'),
        publicUrl: any(named: 'publicUrl'),
        mimeType: any(named: 'mimeType'),
        fileSize: any(named: 'fileSize'),
        language: any(named: 'language'),
        accessToken: any(named: 'accessToken'),
      ),
    ).thenAnswer(
      (_) async => SubmitTranscriptionResponse(
        cached: true,
        transcript:
            transcript ??
            TranscriptResult(
              sentences: [
                TranscriptSentence(
                  text: 'Hello world',
                  startTime: Duration.zero,
                  endTime: const Duration(seconds: 2),
                ),
              ],
              fullText: 'Hello world',
            ),
      ),
    );
  }

  group('上传前先拉取已有字幕', () {
    const prefetched = TranscriptResult(
      sentences: [
        TranscriptSentence(
          text: 'Cached hello',
          startTime: Duration.zero,
          endTime: Duration(seconds: 1),
        ),
      ],
      fullText: 'Cached hello',
    );

    void verifyNoUploadOrSubmit() {
      verifyNever(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      );
      verifyNever(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
          mergeSentences: any(named: 'mergeSentences'),
        ),
      );
    }

    test('命中：直接保存字幕，不抽音轨、不上传、不提交', () async {
      final audioItem = _testAudioItem(
        audioSha256: 'final-sha',
        originalAudioSha256: 'source-sha',
      );
      await _seedAudioRows(database, [audioItem]);
      stubPrefetch(transcript: prefetched);
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        mockAutoAlignService: mockAutoAlignService,
        audioItems: [audioItem],
      );
      addTearDown(container.dispose);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(
        audioItem,
        'en',
        accessToken: 'token',
        autoMergeShortSentences: false,
      );

      // 用稳定的源文件指纹作缓存 key，透传合并短句开关
      verify(
        () => mockApi.getTranscript(
          'source-sha',
          'en',
          accessToken: 'token',
          mergeSentences: false,
        ),
      ).called(1);
      verifyNoUploadOrSubmit();
      verifyNever(() => mockFileOps.getFileSize(any()));
      expect(
        await database.audioItemDao.getTranscriptSrt(audioItem.id),
        generateSrtContent(prefetched.sentences),
      );
      expect(
        notifier.getTaskState(audioItem.id),
        isNot(isA<TranscriptionFailed>()),
      );
    });

    test('强制重转：跳过预取并带 force:true 提交', () async {
      final audioItem = _testAudioItem(audioSha256: 'final-sha');
      await _seedAudioRows(database, [audioItem]);
      // 即使服务端有旧字幕，force 时也不能被取回
      stubPrefetch(transcript: prefetched);
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/final-sha.mp3',
          publicUrl: 'https://example.com/final-sha.mp3',
        ),
      );
      when(
        () => mockApi.submitTranscription(
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
          mergeSentences: any(named: 'mergeSentences'),
          durationSeconds: any(named: 'durationSeconds'),
          force: true,
        ),
      ).thenThrow(dioError(500));

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        mockAutoAlignService: mockAutoAlignService,
        audioItems: [audioItem],
      );
      addTearDown(container.dispose);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(
        audioItem,
        'de',
        accessToken: 'token',
        force: true,
      );

      verifyNever(
        () => mockApi.getTranscript(
          any(),
          any(),
          accessToken: any(named: 'accessToken'),
          mergeSentences: any(named: 'mergeSentences'),
        ),
      );
      verify(
        () => mockApi.submitTranscription(
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
          mergeSentences: any(named: 'mergeSentences'),
          durationSeconds: any(named: 'durationSeconds'),
          force: true,
        ),
      ).called(1);
      expect(notifier.getTaskState(audioItem.id), isA<TranscriptionFailed>());
    });

    test('视频命中：不抽音轨', () async {
      final audioItem = _testAudioItem(
        audioPath: 'audios/test.mp4',
        audioSha256: 'video-sha',
      );
      expect(audioItem.isVideo, isTrue);
      await _seedAudioRows(database, [audioItem]);
      stubPrefetch(transcript: prefetched);
      final extractor = _FakeAudioExtractor(output: '/tmp/extracted.m4a');
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        mockAutoAlignService: mockAutoAlignService,
        audioExtractor: extractor,
        audioItems: [audioItem],
      );
      addTearDown(container.dispose);

      await container
          .read(transcriptionTaskManagerProvider.notifier)
          .startTranscription(audioItem, 'en', accessToken: 'token');

      expect(extractor.calls, 0);
      verifyNoUploadOrSubmit();
    });

    test('命中但字幕为空：提示无人声，不上传', () async {
      final audioItem = _testAudioItem(audioSha256: 'abc123');
      await _seedAudioRows(database, [audioItem]);
      stubPrefetch(
        transcript: const TranscriptResult(sentences: [], fullText: ''),
      );
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
      );
      addTearDown(container.dispose);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      expect(
        notifier.getTaskState(audioItem.id),
        isA<TranscriptionEmptyResult>(),
      );
      verifyNoUploadOrSubmit();
    });

    for (final (label, error) in [
      ('404（没有已有字幕）', dioError(404)),
      ('5xx（服务端异常）', dioError(500)),
      (
        '网络错误',
        DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'offline',
        ),
      ),
    ]) {
      test('$label：继续走上传 + 提交流程', () async {
        final audioItem = _testAudioItem(audioSha256: 'abc123');
        await _seedAudioRows(database, [audioItem]);
        stubPrefetch(error: error);
        stubCachedTranscript();
        when(() => mockFileOps.getFileSize(any()))
            .thenAnswer((_) async => 1024);
        final container = _createContainer(
          mockApi: mockApi,
          mockFileOps: mockFileOps,
          database: database,
          mockAutoAlignService: mockAutoAlignService,
          audioItems: [audioItem],
        );
        addTearDown(container.dispose);

        await container
            .read(transcriptionTaskManagerProvider.notifier)
            .startTranscription(audioItem, 'en', accessToken: 'token');

        verify(
          () => mockApi.getUploadUrl(
            sha256: 'abc123',
            mimeType: any(named: 'mimeType'),
            fileSize: 1024,
            accessToken: 'token',
          ),
        ).called(1);
        expect(
          await database.audioItemDao.getTranscriptSrt(audioItem.id),
          isNotNull,
        );
      });
    }

    test('额度不足（402）：进入额度提示，不上传', () async {
      final audioItem = _testAudioItem(audioSha256: 'abc123');
      await _seedAudioRows(database, [audioItem]);
      stubPrefetch(
        error: dioError(402, {
          'code': 'quota_exceeded',
          'quota': {
            'service': 'cached_transcription',
            'unit': 'credits',
            'plan': 'plus',
            'resetAt': '2026-12-15T08:00:00.000Z',
          },
        }),
      );
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
      );
      addTearDown(container.dispose);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      expect(
        notifier.getTaskState(audioItem.id),
        isA<TranscriptionQuotaExceeded>(),
      );
      verifyNoUploadOrSubmit();
    });

    test('登录失效（401）：直接失败，不上传', () async {
      final audioItem = _testAudioItem(audioSha256: 'abc123');
      await _seedAudioRows(database, [audioItem]);
      stubPrefetch(error: dioError(401, {'error': 'Unauthorized'}));
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
      );
      addTearDown(container.dispose);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      expect(notifier.getTaskState(audioItem.id), isA<TranscriptionFailed>());
      verifyNoUploadOrSubmit();
    });
  });

  group('TranscriptionTaskManager', () {
    test('本地静音校准后同步首尾词时间再保存', () async {
      final audioItem = _testAudioItem(audioSha256: 'abc123');
      await _seedAudioRows(database, [audioItem]);
      const originalSentence = TranscriptSentence(
        text: 'Hello world',
        startTime: Duration(milliseconds: 200),
        endTime: Duration(milliseconds: 800),
        startWordIndex: 0,
        endWordIndex: 1,
      );
      const calibratedSentences = [
        TranscriptSentence(
          text: 'Hello world',
          startTime: Duration(milliseconds: 100),
          endTime: Duration(milliseconds: 900),
          startWordIndex: 0,
          endWordIndex: 1,
        ),
      ];
      stubCachedTranscript(
        transcript: const TranscriptResult(
          sentences: [originalSentence],
          words: [
            WordTimestamp(
              word: 'Hello',
              startTime: Duration(milliseconds: 250),
              endTime: Duration(milliseconds: 500),
            ),
            WordTimestamp(
              word: 'world',
              startTime: Duration(milliseconds: 520),
              endTime: Duration(milliseconds: 760),
            ),
          ],
          fullText: 'Hello world',
        ),
      );
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);
      when(
        () => mockAutoAlignService.alignIfPossible(
          audioPath: any(named: 'audioPath'),
          sentences: any(named: 'sentences'),
          words: any(named: 'words'),
        ),
      ).thenAnswer((_) async => calibratedSentences);

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        mockAutoAlignService: mockAutoAlignService,
        audioItems: [audioItem],
      );
      addTearDown(container.dispose);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      expect(
        await database.audioItemDao.getTranscriptSrt(audioItem.id),
        generateSrtContent(calibratedSentences),
      );
      final encodedWords = await database.audioItemDao.getWordTimestamps(
        audioItem.id,
      );
      final savedWords = decodeWordTimestamps(encodedWords!);
      expect(savedWords![0].startTime, calibratedSentences[0].startTime);
      expect(savedWords[0].endTime, const Duration(milliseconds: 500));
      expect(savedWords[1].startTime, const Duration(milliseconds: 520));
      expect(savedWords[1].endTime, calibratedSentences[0].endTime);
    });

    test('getTaskState 对未知 audioId 返回 Idle', () {
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );
      expect(notifier.getTaskState('unknown'), isA<TranscriptionIdle>());
      container.dispose();
    });

    test('防止重复发起 — Hashing 状态下忽略新请求', () async {
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      // 手动设置为 Hashing 状态
      notifier.state = {'test-audio-1': const TranscriptionHashing()};

      // SHA256 不应被调用
      verifyNever(() => mockFileOps.computeSha256(any()));

      // 发起请求应被忽略
      await notifier.startTranscription(
        _testAudioItem(),
        'en',
        accessToken: 'token',
      );
      verifyNever(() => mockFileOps.computeSha256(any()));

      container.dispose();
    });

    test('防止重复发起 — Uploading 状态下忽略新请求', () async {
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      notifier.state = {'test-audio-1': const TranscriptionUploading()};
      await notifier.startTranscription(
        _testAudioItem(),
        'en',
        accessToken: 'token',
      );
      verifyNever(() => mockFileOps.computeSha256(any()));

      container.dispose();
    });

    test('防止重复发起 — Compressing 状态下忽略新请求', () async {
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      notifier.state = {'test-audio-1': const TranscriptionCompressing()};
      await notifier.startTranscription(
        _testAudioItem(),
        'en',
        accessToken: 'token',
      );
      verifyNever(() => mockFileOps.computeSha256(any()));

      container.dispose();
    });

    test('防止重复发起 — Processing 状态下忽略新请求', () async {
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      notifier.state = {
        'test-audio-1': const TranscriptionProcessing(jobId: 'j1'),
      };
      await notifier.startTranscription(
        _testAudioItem(),
        'en',
        accessToken: 'token',
      );
      verifyNever(() => mockFileOps.computeSha256(any()));

      container.dispose();
    });

    test('cancelTranscription 将状态重置为 Idle', () {
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      notifier.state = {
        'test-audio-1': const TranscriptionProcessing(jobId: 'j1'),
      };
      notifier.cancelTranscription('test-audio-1');

      expect(notifier.getTaskState('test-audio-1'), isA<TranscriptionIdle>());
      container.dispose();
    });

    test('clearState 从 Map 中移除条目', () {
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      notifier.state = {'test-audio-1': const TranscriptionCompleted()};
      notifier.clearState('test-audio-1');

      expect(container.read(transcriptionTaskManagerProvider), isEmpty);
      container.dispose();
    });

    test('缓存命中 — 跳过上传和轮询，直接完成', () async {
      final audioItem = _testAudioItem(audioSha256: 'abc123');

      // mock 文件操作
      when(() => mockFileOps.computeSha256(any()))
          .thenAnswer((_) async => 'abc123');
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);

      // mock API: 音频已存在 + 字幕缓存命中
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/abc123.mp3',
          publicUrl: 'https://example.com/abc123.mp3',
        ),
      );

      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => SubmitTranscriptionResponse(
          cached: true,
          transcript: TranscriptResult(
            sentences: [
              TranscriptSentence(
                text: 'Hello world',
                startTime: Duration.zero,
                endTime: const Duration(seconds: 2),
              ),
            ],
            fullText: 'Hello world',
          ),
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
      );
      await _seedAudioRows(database, [audioItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      // 记录状态变化
      final states = <TranscriptionTaskState>[];
      container.listen(
        transcriptionTaskManagerProvider.select((m) => m['test-audio-1']),
        (_, next) {
          if (next != null) states.add(next);
        },
      );

      // 字幕缓存命中会在 provider 内固定等待 500ms 让进度动画展示，用假时间推进。
      var finished = false;
      fakeAsync((async) {
        unawaited(
          notifier
              .startTranscription(audioItem, 'en', accessToken: 'token')
              .then((_) => finished = true),
        );
        async.elapse(const Duration(seconds: 1));
      });
      expect(finished, isTrue);

      // 不应调用 uploadToR2
      verifyNever(
        () => mockApi.uploadToR2(
          uploadUrl: any(named: 'uploadUrl'),
          filePath: any(named: 'filePath'),
          contentType: any(named: 'contentType'),
        ),
      );

      // 不应轮询
      verifyNever(
        () =>
            mockApi.getJobStatus(any(), accessToken: any(named: 'accessToken')),
      );

      // 字幕内容应写入 DB transcript_srt 列（含转录文本）
      final savedSrt = await database.audioItemDao.getTranscriptSrt(
        'test-audio-1',
      );
      expect(savedSrt, isNotNull);
      expect(savedSrt!, contains('Hello world'));

      // 最终状态是 Completed
      expect(
        notifier.getTaskState('test-audio-1'),
        isA<TranscriptionCompleted>(),
      );

      // 状态经历: Hashing → Uploading → Processing → Completed
      expect(states.length, greaterThanOrEqualTo(3));
      expect(states.first, isA<TranscriptionHashing>());
      expect(states.last, isA<TranscriptionCompleted>());

      container.dispose();
    });

    test('后端 402（本月额度用尽）→ 进入 TranscriptionQuotaExceeded 状态', () async {
      SharedPreferences.setMockInitialValues({});
      final audioItem = _testAudioItem(audioSha256: 'abc123');

      when(() => mockFileOps.computeSha256(any()))
          .thenAnswer((_) async => 'abc123');
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/abc123.mp3',
          publicUrl: 'https://example.com/abc123.mp3',
        ),
      );
      // 提交时后端判定额度超限 → 402
      when(
        () => mockApi.submitTranscription(
          durationSeconds: 120,
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(
            path: '/api/v2/user-audio/submit-transcription',
          ),
          response: Response(
            requestOptions: RequestOptions(
              path: '/api/v2/user-audio/submit-transcription',
            ),
            statusCode: 402,
            data: {
              'code': 'quota_exceeded',
              'quota': {'used': 0, 'limit': 0},
            },
          ),
        ),
      );

      final quotaSignals = <String>[];
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
        quotaDivergenceHandler: quotaSignals.add,
      );
      await _seedAudioRows(database, [audioItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      expect(
        notifier.getTaskState('test-audio-1'),
        isA<TranscriptionQuotaExceeded>(),
      );
      expect(
        (notifier.getTaskState(
          'test-audio-1',
        ) as TranscriptionQuotaExceeded).reason,
        AiQuotaRejectionReason.unsupportedForFreePlan,
      );
      // E7：402 触发权益分歧收敛信号。
      expect(quotaSignals, ['transcription']);

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      verify(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).called(2);
      container.dispose();
    });

    for (final (backendCode, expectedMessage) in [
      ('file_too_large', 'fileTooLarge'),
      ('audio_not_found', 'audioNotFound'),
      ('audio_expired', 'audioExpired'),
      ('missing_fields', 'requestInvalid'),
      ('api_deprecated', 'apiDeprecated'),
    ]) {
      test('提交返回 $backendCode 时保留可本地化错误码', () async {
        final audioItem = _testAudioItem(audioSha256: 'abc123');

        when(() => mockFileOps.computeSha256(any()))
            .thenAnswer((_) async => 'abc123');
        when(() => mockFileOps.getFileSize(any()))
            .thenAnswer((_) async => 1024);
        when(
          () => mockApi.getUploadUrl(
            sha256: any(named: 'sha256'),
            mimeType: any(named: 'mimeType'),
            fileSize: any(named: 'fileSize'),
            accessToken: any(named: 'accessToken'),
          ),
        ).thenAnswer((_) async => const UploadUrlResponse(audioExists: true));
        when(
          () => mockApi.submitTranscription(
            durationSeconds: any(named: 'durationSeconds'),
            sha256: any(named: 'sha256'),
            fileName: any(named: 'fileName'),
            objectName: any(named: 'objectName'),
            publicUrl: any(named: 'publicUrl'),
            mimeType: any(named: 'mimeType'),
            fileSize: any(named: 'fileSize'),
            language: any(named: 'language'),
            accessToken: any(named: 'accessToken'),
          ),
        ).thenThrow(
          DioException(
            requestOptions: RequestOptions(
              path: '/api/v2/user-audio/submit-transcription',
            ),
            response: Response(
              requestOptions: RequestOptions(
                path: '/api/v2/user-audio/submit-transcription',
              ),
              statusCode: 400,
              data: {'code': backendCode},
            ),
          ),
        );

        final container = _createContainer(
          mockApi: mockApi,
          mockFileOps: mockFileOps,
          database: database,
          audioItems: [audioItem],
        );
        final notifier = container.read(
          transcriptionTaskManagerProvider.notifier,
        );

        await notifier.startTranscription(
          audioItem,
          'en',
          accessToken: 'token',
        );

        final state = notifier.getTaskState('test-audio-1');
        expect(state, isA<TranscriptionFailed>());
        expect((state as TranscriptionFailed).message, expectedMessage);

        container.dispose();
      });
    }

    test('提交转录时使用 AudioItem.name 作为后端文件名', () async {
      final audioItem = _testAudioItem(
        name: 'Original Lecture.mp3',
        audioPath: 'audios/imported/abc123def456.m4a',
        audioSha256: 'abc123',
      );

      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/abc123.m4a',
          publicUrl: 'https://example.com/abc123.m4a',
        ),
      );
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => SubmitTranscriptionResponse(
          cached: true,
          transcript: TranscriptResult(
            sentences: [
              TranscriptSentence(
                text: 'Hello world',
                startTime: Duration.zero,
                endTime: const Duration(seconds: 2),
              ),
            ],
            fullText: 'Hello world',
          ),
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
      );
      await _seedAudioRows(database, [audioItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      verify(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: 'abc123',
          fileName: 'Original Lecture.mp3',
          objectName: 'user-audio/abc123.m4a',
          publicUrl: 'https://example.com/abc123.m4a',
          mimeType: 'audio/mp4',
          fileSize: 1024,
          language: 'en',
          accessToken: 'token',
        ),
      ).called(1);

      container.dispose();
    });

    test('提交转录时优先使用原始 SHA 作为后端缓存 key', () async {
      final audioItem = _testAudioItem(
        audioSha256: 'final-sha',
        originalAudioSha256: 'source-sha',
      );

      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/source-sha.mp3',
          publicUrl: 'https://example.com/source-sha.mp3',
        ),
      );
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => SubmitTranscriptionResponse(
          cached: true,
          transcript: TranscriptResult(
            sentences: [
              TranscriptSentence(
                text: 'Hello world',
                startTime: Duration.zero,
                endTime: const Duration(seconds: 2),
              ),
            ],
            fullText: 'Hello world',
          ),
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
      );
      await _seedAudioRows(database, [audioItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      verify(
        () => mockApi.getUploadUrl(
          sha256: 'source-sha',
          mimeType: 'audio/mpeg',
          fileSize: 1024,
          accessToken: 'token',
        ),
      ).called(1);
      verify(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: 'source-sha',
          fileName: 'Test Audio',
          objectName: 'user-audio/source-sha.mp3',
          publicUrl: 'https://example.com/source-sha.mp3',
          mimeType: 'audio/mpeg',
          fileSize: 1024,
          language: 'en',
          accessToken: 'token',
        ),
      ).called(1);

      final updated = container
          .read(audioLibraryProvider)
          .audioItems
          .singleWhere((item) => item.id == audioItem.id);
      expect(updated.audioSha256, 'final-sha');
      expect(updated.originalAudioSha256, 'source-sha');

      container.dispose();
    });

    Future<void> verifyJobTranscript({required bool quotaExceeded}) async {
      final audioItem = _testAudioItem(audioSha256: 'abc123');

      when(() => mockFileOps.computeSha256(any()))
          .thenAnswer((_) async => 'abc123');
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);

      // 音频已存在
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/abc123.mp3',
          publicUrl: 'https://example.com/abc123.mp3',
        ),
      );

      // 字幕未缓存，返回 jobId
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async =>
            const SubmitTranscriptionResponse(cached: false, jobId: 'job-123'),
      );

      // 轮询第一次返回 succeeded
      when(
        () => mockApi.getJobStatus(
          'job-123',
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer((_) async => const JobStatusResponse(status: 'succeeded'));

      // 获取转录结果
      when(
        () => mockApi.getTranscript(
          'abc123',
          'en',
          accessToken: any(named: 'accessToken'),
          jobId: 'job-123',
        ),
      ).thenAnswer((_) async {
        if (quotaExceeded) {
          final request = RequestOptions();
          throw DioException.badResponse(
            statusCode: 429,
            requestOptions: request,
            response: Response<Map<String, Object?>>(
              requestOptions: request,
              statusCode: 429,
              data: {
                'code': 'quota_exceeded',
                'quota': {
                  'service': 'cached_transcription',
                  'unit': 'credits',
                  'plan': 'plus',
                  'resetAt': '2026-12-15T08:00:00.000Z',
                },
              },
            ),
          );
        }
        return TranscriptResult(
          sentences: [
            TranscriptSentence(
              text: 'Test',
              startTime: Duration.zero,
              endTime: const Duration(seconds: 1),
            ),
          ],
          fullText: 'Test',
        );
      });

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      // 轮询首个间隔（2s）写死在 provider 内，用假时间推进，避免真实等待。
      var finished = false;
      fakeAsync((async) {
        unawaited(
          notifier
              .startTranscription(audioItem, 'en', accessToken: 'token')
              .then((_) => finished = true),
        );
        async.elapse(const Duration(seconds: 3));
      });
      expect(finished, isTrue);

      // 不应上传
      verifyNever(
        () => mockApi.uploadToR2(
          uploadUrl: any(named: 'uploadUrl'),
          filePath: any(named: 'filePath'),
          contentType: any(named: 'contentType'),
        ),
      );

      // 应该轮询
      verify(
        () => mockApi.getJobStatus(
          'job-123',
          accessToken: any(named: 'accessToken'),
        ),
      ).called(1);

      // 最终完成
      expect(
        notifier.getTaskState('test-audio-1'),
        quotaExceeded
            ? isA<TranscriptionQuotaExceeded>()
            : isA<TranscriptionCompleted>(),
      );

      container.dispose();
    }

    test('轮询成功后携带 jobId 取字幕', () => verifyJobTranscript(quotaExceeded: false));
    test('取字幕收到缓存额度拒绝时停止轮询', () => verifyJobTranscript(quotaExceeded: true));

    test('用户自己的 AI 字幕会尝试自动校准', () async {
      final audioItem = _testAudioItem(audioSha256: 'abc123');

      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);

      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/abc123.mp3',
          publicUrl: 'https://example.com/abc123.mp3',
        ),
      );
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => SubmitTranscriptionResponse(
          cached: true,
          transcript: TranscriptResult(
            sentences: [
              TranscriptSentence(
                text: 'Hello world',
                startTime: const Duration(milliseconds: 200),
                endTime: const Duration(milliseconds: 800),
                startWordIndex: 0,
                endWordIndex: 1,
              ),
            ],
            words: const [
              WordTimestamp(
                word: 'Hello',
                startTime: Duration(milliseconds: 250),
                endTime: Duration(milliseconds: 500),
              ),
              WordTimestamp(
                word: 'world',
                startTime: Duration(milliseconds: 520),
                endTime: Duration(milliseconds: 760),
              ),
            ],
            fullText: 'Hello world',
          ),
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        mockAutoAlignService: mockAutoAlignService,
        audioItems: [audioItem],
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      verify(
        () => mockAutoAlignService.alignIfPossible(
          audioPath: any(named: 'audioPath'),
          sentences: any(named: 'sentences'),
          words: any(named: 'words'),
        ),
      ).called(1);

      container.dispose();
    });

    test('旧偏好关闭字幕校准时，转录后仍自动校准', () async {
      SharedPreferences.setMockInitialValues({
        'developer_subtitle_auto_align_enabled': false,
        'native_language': 'zh-TW',
      });
      final audioItem = _testAudioItem(audioSha256: 'abc123');

      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);

      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/abc123.mp3',
          publicUrl: 'https://example.com/abc123.mp3',
        ),
      );
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => SubmitTranscriptionResponse(
          cached: true,
          transcript: TranscriptResult(
            sentences: [
              TranscriptSentence(
                text: 'Hello world',
                startTime: const Duration(milliseconds: 200),
                endTime: const Duration(milliseconds: 800),
                startWordIndex: 0,
                endWordIndex: 1,
              ),
            ],
            words: const [
              WordTimestamp(
                word: 'Hello',
                startTime: Duration(milliseconds: 250),
                endTime: Duration(milliseconds: 500),
              ),
              WordTimestamp(
                word: 'world',
                startTime: Duration(milliseconds: 520),
                endTime: Duration(milliseconds: 760),
              ),
            ],
            fullText: 'Hello world',
          ),
        ),
      );

      // 加载真实历史偏好，验证旧调试开关不再影响正式转录。
      final audioLibrary = TestAudioLibrary();
      final container = ProviderContainer(
        overrides: dedupeOverrides([
          transcriptionApiClientProvider.overrideWithValue(mockApi),
          transcriptionFileOpsProvider.overrideWithValue(mockFileOps),
          appDatabaseProvider.overrideWithValue(database),
          audioLibraryProvider.overrideWith(() => audioLibrary),
          subtitleAutoAlignServiceProvider.overrideWithValue(
            mockAutoAlignService,
          ),
          analyticsOverride(),
        ]),
      );
      addTearDown(container.dispose);
      final settingsReady = Completer<void>();
      container.listen(appSettingsProvider, (_, next) {
        if (next.nativeLanguage == 'zh-TW' && !settingsReady.isCompleted) {
          settingsReady.complete();
        }
      });
      await settingsReady.future;
      container.read(audioLibraryProvider);
      audioLibrary.setItems([audioItem]);

      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      verify(
        () => mockAutoAlignService.alignIfPossible(
          audioPath: any(named: 'audioPath'),
          sentences: any(named: 'sentences'),
          words: any(named: 'words'),
        ),
      ).called(1);
    });

    for (final hasWords in [false, true]) {
      test(hasWords ? '字幕校准失败仍保存原始句边界并完成转录' : '缺少词级时间戳时跳过校准并保存字幕', () async {
        final audioItem = _testAudioItem(audioSha256: 'abc123');
        await _seedAudioRows(database, [audioItem]);
        final sentences = [
          TranscriptSentence(
            text: 'Hello world',
            startTime: const Duration(milliseconds: 200),
            endTime: const Duration(milliseconds: 800),
            startWordIndex: 0,
            endWordIndex: 0,
          ),
        ];
        stubCachedTranscript(
          transcript: TranscriptResult(
            sentences: sentences,
            words: hasWords
                ? const [
                    WordTimestamp(
                      word: 'Hello',
                      startTime: Duration(milliseconds: 250),
                      endTime: Duration(milliseconds: 500),
                    ),
                  ]
                : null,
            fullText: 'Hello world',
          ),
        );
        when(() => mockFileOps.getFileSize(any()))
            .thenAnswer((_) async => 1024);
        when(
          () => mockAutoAlignService.alignIfPossible(
            audioPath: any(named: 'audioPath'),
            sentences: any(named: 'sentences'),
            words: any(named: 'words'),
          ),
        ).thenThrow(StateError('校准失败'));
        final container = _createContainer(
          mockApi: mockApi,
          mockFileOps: mockFileOps,
          database: database,
          mockAutoAlignService: mockAutoAlignService,
          audioItems: [audioItem],
        );
        addTearDown(container.dispose);
        final notifier = container.read(
          transcriptionTaskManagerProvider.notifier,
        );

        await notifier.startTranscription(
          audioItem,
          'en',
          accessToken: 'token',
        );

        expect(
          notifier.getTaskState(audioItem.id),
          isA<TranscriptionCompleted>(),
        );
        final saved = await (database.select(
          database.audioItems,
        )..where((row) => row.id.equals(audioItem.id))).getSingle();
        expect(saved.transcriptSrt, generateSrtContent(sentences));
        if (hasWords) {
          verify(
            () => mockAutoAlignService.alignIfPossible(
              audioPath: any(named: 'audioPath'),
              sentences: any(named: 'sentences'),
              words: any(named: 'words'),
            ),
          ).called(1);
        } else {
          verifyNever(
            () => mockAutoAlignService.alignIfPossible(
              audioPath: any(named: 'audioPath'),
              sentences: any(named: 'sentences'),
              words: any(named: 'words'),
            ),
          );
        }
      });
    }

    test('社区音频 AI 字幕不会尝试自动校准', () async {
      final audioItem = _testAudioItem(audioSha256: 'abc123')
          .copyWith(remoteAudioId: 'remote-1');

      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);

      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/abc123.mp3',
          publicUrl: 'https://example.com/abc123.mp3',
        ),
      );
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => SubmitTranscriptionResponse(
          cached: true,
          transcript: TranscriptResult(
            sentences: [
              TranscriptSentence(
                text: 'Hello world',
                startTime: const Duration(milliseconds: 200),
                endTime: const Duration(milliseconds: 800),
                startWordIndex: 0,
                endWordIndex: 1,
              ),
            ],
            words: const [
              WordTimestamp(
                word: 'Hello',
                startTime: Duration(milliseconds: 250),
                endTime: Duration(milliseconds: 500),
              ),
              WordTimestamp(
                word: 'world',
                startTime: Duration(milliseconds: 520),
                endTime: Duration(milliseconds: 760),
              ),
            ],
            fullText: 'Hello world',
          ),
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        mockAutoAlignService: mockAutoAlignService,
        audioItems: [audioItem],
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      verifyNever(
        () => mockAutoAlignService.alignIfPossible(
          audioPath: any(named: 'audioPath'),
          sentences: any(named: 'sentences'),
          words: any(named: 'words'),
        ),
      );

      container.dispose();
    });

    test('submitTranscription 无 jobId 时进入 Failed 状态', () async {
      final audioItem = _testAudioItem(audioSha256: 'abc123');

      when(() => mockFileOps.computeSha256(any()))
          .thenAnswer((_) async => 'abc123');
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);

      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer((_) async => const UploadUrlResponse(audioExists: true));

      // 返回 cached=false 但无 jobId
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const SubmitTranscriptionResponse(cached: false),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      final state = notifier.getTaskState('test-audio-1');
      expect(state, isA<TranscriptionFailed>());
      expect((state as TranscriptionFailed).message, 'server');

      container.dispose();
    });

    test('轮询响应缺少 status 字段时进入 Failed 并允许重试', () async {
      final audioItem = _testAudioItem(audioSha256: 'abc123');

      when(() => mockFileOps.computeSha256(any()))
          .thenAnswer((_) async => 'abc123');
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);

      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer((_) async => const UploadUrlResponse(audioExists: true));

      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const SubmitTranscriptionResponse(
          cached: false,
          jobId: 'job-bad-payload',
        ),
      );

      when(
        () => mockApi.getJobStatus(
          'job-bad-payload',
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer((_) async => throw const FormatException('missing status'));

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      var finished = false;
      fakeAsync((async) {
        unawaited(
          notifier
              .startTranscription(audioItem, 'en', accessToken: 'token')
              .then((_) => finished = true),
        );
        async.elapse(const Duration(seconds: 3));
      });
      expect(finished, isTrue);

      final state = notifier.getTaskState('test-audio-1');
      expect(state, isA<TranscriptionFailed>());
      expect((state as TranscriptionFailed).message, 'invalid');

      container.dispose();
    });

    test('网络错误进入 Failed 状态', () async {
      final audioItem = _testAudioItem(audioSha256: 'abc123');

      when(() => mockFileOps.computeSha256(any()))
          .thenAnswer((_) async => 'abc123');
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);

      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
          message: 'Connection refused',
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      final state = notifier.getTaskState('test-audio-1');
      expect(state, isA<TranscriptionFailed>());
      expect((state as TranscriptionFailed).message, 'connection');

      container.dispose();
    });

    test('DioException cancel 类型不设置 Failed 状态', () async {
      final audioItem = _testAudioItem(audioSha256: 'abc123');

      when(() => mockFileOps.computeSha256(any()))
          .thenAnswer((_) async => 'abc123');
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);

      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.cancel,
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      // Cancel 不应设置 Failed，状态停留在最后一次 _updateState
      final state = notifier.getTaskState('test-audio-1');
      expect(state, isNot(isA<TranscriptionFailed>()));

      container.dispose();
    });

    test('轮询中 job 失败进入 Failed 状态', () async {
      final audioItem = _testAudioItem(audioSha256: 'abc123');

      when(() => mockFileOps.computeSha256(any()))
          .thenAnswer((_) async => 'abc123');
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);

      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer((_) async => const UploadUrlResponse(audioExists: true));

      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async =>
            const SubmitTranscriptionResponse(cached: false, jobId: 'job-fail'),
      );

      when(
        () => mockApi.getJobStatus(
          'job-fail',
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const JobStatusResponse(
          status: 'failed',
          errorMessage: 'Deepgram error: unsupported format',
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      // 轮询首个间隔（2s）写死在 provider 内，用假时间推进，避免真实等待。
      var finished = false;
      fakeAsync((async) {
        unawaited(
          notifier
              .startTranscription(audioItem, 'en', accessToken: 'token')
              .then((_) => finished = true),
        );
        async.elapse(const Duration(seconds: 3));
      });
      expect(finished, isTrue);

      final state = notifier.getTaskState('test-audio-1');
      expect(state, isA<TranscriptionFailed>());
      expect((state as TranscriptionFailed).message, 'server');

      container.dispose();
    });

    test('已有 SHA256 缓存时跳过计算', () async {
      final audioItem = _testAudioItem(audioSha256: 'cached-sha');

      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);

      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/test'),
          message: 'stop here',
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
      );
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      // 不应调用 computeSha256
      verifyNever(() => mockFileOps.computeSha256(any()));

      container.dispose();
    });

    test('新导入转录成功 — 触发转码、更新 audioPath/sha 并删除原始文件', () async {
      // 新导入：audioSha256 == originalAudioSha256，存的还是原始文件。
      final dataDir = await Directory.systemTemp.createTemp('tx_transcode_ok_');
      addTearDown(() async {
        if (await dataDir.exists()) await dataDir.delete(recursive: true);
      });
      const originalRel = 'audios/imported/orig-sha.mp3';
      final originalFile = File('${dataDir.path}/$originalRel');
      await originalFile.create(recursive: true);
      await originalFile.writeAsBytes([1, 2, 3]);

      final audioItem = _testAudioItem(
        audioPath: originalRel,
        audioSha256: 'orig-sha',
        originalAudioSha256: 'orig-sha',
      );

      when(() => mockFileOps.getDataDir()).thenAnswer((_) async => dataDir);
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);
      stubCachedTranscript();

      final fakeFinalization = _FakeFinalizationService(
        result: const FinalizedAudio(
          relativePath: 'audios/imported/new-sha.m4a',
          sha256: 'new-sha',
          originalSha256: 'orig-sha',
          created: true,
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        finalizationService: fakeFinalization,
        audioItems: [audioItem],
      );
      await _seedAudioRows(database, [audioItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      expect(fakeFinalization.calls, 1);
      final updated = container
          .read(audioLibraryProvider)
          .audioItems
          .singleWhere((item) => item.id == audioItem.id);
      expect(updated.audioPath, 'audios/imported/new-sha.m4a');
      expect(updated.audioSha256, 'new-sha');
      // originalAudioSha256 保持原始 sha 不变（转录缓存 key 稳定）。
      expect(updated.originalAudioSha256, 'orig-sha');
      // 字幕已保存、状态完成。
      expect(
        notifier.getTaskState('test-audio-1'),
        isA<TranscriptionCompleted>(),
      );
      final savedSrt = await database.audioItemDao.getTranscriptSrt(
        'test-audio-1',
      );
      expect(savedSrt, contains('Hello world'));
      // 旧原始文件已删除。
      expect(await originalFile.exists(), isFalse);

      container.dispose();
    });

    test('转码成功但原始文件被其他条目共享时不删除原始文件', () async {
      // 同内容导入会复用同一文件：另一条目也指向 originalRel。对当前条目转码后
      // 不能删旧文件，否则会删掉共享条目仍在用的音频。
      final dataDir = await Directory.systemTemp.createTemp('tx_shared_');
      addTearDown(() async {
        if (await dataDir.exists()) await dataDir.delete(recursive: true);
      });
      const originalRel = 'audios/imported/orig-sha.mp3';
      final originalFile = File('${dataDir.path}/$originalRel');
      await originalFile.create(recursive: true);
      await originalFile.writeAsBytes([1, 2, 3]);

      final audioItem = _testAudioItem(
        audioPath: originalRel,
        audioSha256: 'orig-sha',
        originalAudioSha256: 'orig-sha',
      );
      // 共享同一文件的另一条目（不参与本次转录）。
      final sharingItem = _testAudioItem(
        id: 'test-audio-2',
        audioPath: originalRel,
        audioSha256: 'orig-sha',
        originalAudioSha256: 'orig-sha',
      );

      when(() => mockFileOps.getDataDir()).thenAnswer((_) async => dataDir);
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);
      stubCachedTranscript();

      final fakeFinalization = _FakeFinalizationService(
        result: const FinalizedAudio(
          relativePath: 'audios/imported/new-sha.m4a',
          sha256: 'new-sha',
          originalSha256: 'orig-sha',
          created: true,
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        finalizationService: fakeFinalization,
        audioItems: [audioItem, sharingItem],
      );
      await _seedAudioRows(database, [audioItem, sharingItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      // 当前条目已转码到新路径。
      final updated = container
          .read(audioLibraryProvider)
          .audioItems
          .singleWhere((item) => item.id == audioItem.id);
      expect(updated.audioPath, 'audios/imported/new-sha.m4a');
      // 共享条目仍指向原始文件，且原始文件因仍被引用而保留。
      expect(await originalFile.exists(), isTrue);

      container.dispose();
    });

    test('转码失败 — 静默保留原始：仍完成、字幕已存、audioPath 不变、原始未删', () async {
      final dataDir = await Directory.systemTemp.createTemp(
        'tx_transcode_err_',
      );
      addTearDown(() async {
        if (await dataDir.exists()) await dataDir.delete(recursive: true);
      });
      const originalRel = 'audios/imported/orig-sha.mp3';
      final originalFile = File('${dataDir.path}/$originalRel');
      await originalFile.create(recursive: true);
      await originalFile.writeAsBytes([1, 2, 3]);

      final audioItem = _testAudioItem(
        audioPath: originalRel,
        audioSha256: 'orig-sha',
        originalAudioSha256: 'orig-sha',
      );

      when(() => mockFileOps.getDataDir()).thenAnswer((_) async => dataDir);
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);
      stubCachedTranscript();

      final fakeFinalization = _FakeFinalizationService(
        error: const AudioImportException(
          AudioImportFailureCode.storage,
          'boom',
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        finalizationService: fakeFinalization,
        audioItems: [audioItem],
      );
      await _seedAudioRows(database, [audioItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      expect(fakeFinalization.calls, 1);
      // 转录仍视为成功。
      expect(
        notifier.getTaskState('test-audio-1'),
        isA<TranscriptionCompleted>(),
      );
      final savedSrt = await database.audioItemDao.getTranscriptSrt(
        'test-audio-1',
      );
      expect(savedSrt, contains('Hello world'));
      final updated = container
          .read(audioLibraryProvider)
          .audioItems
          .singleWhere((item) => item.id == audioItem.id);
      // audioPath/sha 保持原始，下次重新转录会再次尝试（sha 仍相等）。
      expect(updated.audioPath, originalRel);
      expect(updated.audioSha256, 'orig-sha');
      // 原始文件未被删除。
      expect(await originalFile.exists(), isTrue);

      container.dispose();
    });

    test('视频条目转录成功 — 不转码，保留原始 mp4、audioPath/isVideo 不变', () async {
      // 视频不能被转码为 m4a（会丢画面）；转录只写字幕，文件保持视频。
      final dataDir = await Directory.systemTemp.createTemp('tx_video_');
      addTearDown(() async {
        if (await dataDir.exists()) await dataDir.delete(recursive: true);
      });
      const videoRel = 'audios/imported/orig-sha.mp4';
      final videoFile = File('${dataDir.path}/$videoRel');
      await videoFile.create(recursive: true);
      await videoFile.writeAsBytes([1, 2, 3]);

      // 抽出的临时音轨（.m4a），抽取成功才会有它。
      final tmpAudio = File('${dataDir.path}/tmp/transcription/orig-sha.m4a');
      await tmpAudio.create(recursive: true);
      await tmpAudio.writeAsBytes([4, 5, 6]);

      final videoItem = _testAudioItem(
        audioPath: videoRel,
        audioSha256: 'orig-sha',
        originalAudioSha256: 'orig-sha',
      );
      expect(videoItem.isVideo, isTrue);

      when(() => mockFileOps.getDataDir()).thenAnswer((_) async => dataDir);
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);
      stubCachedTranscript();

      // 若被误调用会返回一个 m4a，从而让断言失败。
      final fakeFinalization = _FakeFinalizationService(
        result: const FinalizedAudio(
          relativePath: 'audios/imported/new-sha.m4a',
          sha256: 'new-sha',
          originalSha256: 'orig-sha',
          created: true,
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        finalizationService: fakeFinalization,
        // 抽音轨成功 → 上传临时 m4a（不触达真实 ffmpeg），原视频文件保持不动。
        audioExtractor: _FakeAudioExtractor(output: tmpAudio.path),
        audioItems: [videoItem],
      );
      await _seedAudioRows(database, [videoItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(videoItem, 'en', accessToken: 'token');

      // 关键：转码从未被调用。
      expect(fakeFinalization.calls, 0);
      final updated = container
          .read(audioLibraryProvider)
          .audioItems
          .singleWhere((item) => item.id == videoItem.id);
      // audioPath 仍是 mp4，isVideo 仍为 true。
      expect(updated.audioPath, videoRel);
      expect(updated.isVideo, isTrue);
      // 原始视频文件保留。
      expect(await videoFile.exists(), isTrue);
      // 字幕已保存、状态完成。
      expect(
        notifier.getTaskState('test-audio-1'),
        isA<TranscriptionCompleted>(),
      );
      final savedSrt = await database.audioItemDao.getTranscriptSrt(
        'test-audio-1',
      );
      expect(savedSrt, contains('Hello world'));

      container.dispose();
    });

    test('视频条目转录 — 只上传音轨、但缓存 key 仍用视频 sha、不计算音轨 sha、清理临时文件', () async {
      final dataDir = await Directory.systemTemp.createTemp(
        'tx_video_extract_',
      );
      addTearDown(() async {
        if (await dataDir.exists()) await dataDir.delete(recursive: true);
      });
      const videoRel = 'audios/imported/video-sha.mp4';
      final videoFile = File('${dataDir.path}/$videoRel');
      await videoFile.create(recursive: true);
      await videoFile.writeAsBytes([1, 2, 3]);

      // 抽出的临时音轨（.m4a）。
      final tmpAudio = File('${dataDir.path}/tmp/transcription/video-sha.m4a');
      await tmpAudio.create(recursive: true);
      await tmpAudio.writeAsBytes([4, 5, 6]);

      final videoItem = _testAudioItem(
        audioPath: videoRel,
        audioSha256: 'video-sha',
        originalAudioSha256: 'video-sha',
      );
      expect(videoItem.isVideo, isTrue);

      when(() => mockFileOps.getDataDir()).thenAnswer((_) async => dataDir);
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 512);

      // 音频未存在 → 需要上传。objectName/publicUrl 由服务端按视频 sha 派生。
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const UploadUrlResponse(
          audioExists: false,
          uploadUrl: 'https://r2.example.com/put',
          objectName: 'user-audio/video-sha.m4a',
          publicUrl: 'https://cdn.example.com/video-sha.m4a',
        ),
      );
      when(
        () => mockApi.uploadToR2(
          uploadUrl: any(named: 'uploadUrl'),
          filePath: any(named: 'filePath'),
          contentType: any(named: 'contentType'),
          cancelToken: any(named: 'cancelToken'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => SubmitTranscriptionResponse(
          cached: true,
          transcript: TranscriptResult(
            sentences: [
              TranscriptSentence(
                text: 'Hello world',
                startTime: Duration.zero,
                endTime: const Duration(seconds: 2),
              ),
            ],
            fullText: 'Hello world',
          ),
        ),
      );

      final extractor = _FakeAudioExtractor(output: tmpAudio.path);
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioExtractor: extractor,
        audioItems: [videoItem],
      );
      await _seedAudioRows(database, [videoItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(videoItem, 'en', accessToken: 'token');

      // 抽音轨被调用，入参是视频绝对路径。
      expect(extractor.calls, 1);
      expect(extractor.lastVideoPath, videoFile.path);

      // 上传的是临时音轨，而非原视频。
      verify(
        () => mockApi.uploadToR2(
          uploadUrl: 'https://r2.example.com/put',
          filePath: tmpAudio.path,
          contentType: 'audio/mp4',
          cancelToken: any(named: 'cancelToken'),
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);

      // 缓存 key 用稳定的视频 sha，绝不用设备侧音轨 sha；音轨 sha 不参与计算。
      verifyNever(() => mockFileOps.computeSha256(tmpAudio.path));
      verify(
        () => mockApi.getUploadUrl(
          sha256: 'video-sha',
          mimeType: 'audio/mp4',
          fileSize: 512,
          accessToken: 'token',
        ),
      ).called(1);
      verify(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: 'video-sha',
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: 'audio/mp4',
          fileSize: 512,
          language: 'en',
          accessToken: 'token',
        ),
      ).called(1);

      // 临时音轨在上传结束后被清理；原视频文件保留。
      expect(await tmpAudio.exists(), isFalse);
      expect(await videoFile.exists(), isTrue);

      expect(
        notifier.getTaskState('test-audio-1'),
        isA<TranscriptionCompleted>(),
      );

      container.dispose();
    });

    test('视频抽音轨失败 — 直接失败，不静默上传整段视频', () async {
      final dataDir = await Directory.systemTemp.createTemp('tx_video_fb_');
      addTearDown(() async {
        if (await dataDir.exists()) await dataDir.delete(recursive: true);
      });
      const videoRel = 'audios/imported/video-sha.mp4';
      final videoFile = File('${dataDir.path}/$videoRel');
      await videoFile.create(recursive: true);
      await videoFile.writeAsBytes([1, 2, 3]);

      final videoItem = _testAudioItem(
        audioPath: videoRel,
        audioSha256: 'video-sha',
        originalAudioSha256: 'video-sha',
      );

      when(() => mockFileOps.getDataDir()).thenAnswer((_) async => dataDir);
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 2048);
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const UploadUrlResponse(
          audioExists: false,
          uploadUrl: 'https://r2.example.com/put',
          objectName: 'user-audio/video-sha.mp4',
          publicUrl: 'https://cdn.example.com/video-sha.mp4',
        ),
      );
      when(
        () => mockApi.uploadToR2(
          uploadUrl: any(named: 'uploadUrl'),
          filePath: any(named: 'filePath'),
          contentType: any(named: 'contentType'),
          cancelToken: any(named: 'cancelToken'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => SubmitTranscriptionResponse(
          cached: true,
          transcript: TranscriptResult(
            sentences: [
              TranscriptSentence(
                text: 'Hello world',
                startTime: Duration.zero,
                endTime: const Duration(seconds: 2),
              ),
            ],
            fullText: 'Hello world',
          ),
        ),
      );

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        // 抽取失败。
        audioExtractor: _FakeAudioExtractor(),
        audioItems: [videoItem],
      );
      await _seedAudioRows(database, [videoItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(videoItem, 'en', accessToken: 'token');

      // 抽取失败直接失败：不上传原视频、不提交转录。
      verifyNever(
        () => mockApi.uploadToR2(
          uploadUrl: any(named: 'uploadUrl'),
          filePath: any(named: 'filePath'),
          contentType: any(named: 'contentType'),
          cancelToken: any(named: 'cancelToken'),
          onProgress: any(named: 'onProgress'),
        ),
      );
      verifyNever(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
        ),
      );

      final failState = notifier.getTaskState('test-audio-1');
      expect(failState, isA<TranscriptionFailed>());
      expect(
        (failState as TranscriptionFailed).message,
        'audioExtractionFailed',
      );
      // 原始视频文件保留，用户可重试。
      expect(await videoFile.exists(), isTrue);

      container.dispose();
    });

    test('音频条目不触发抽音轨', () async {
      final audioItem = _testAudioItem(audioSha256: 'abc123');

      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);
      stubCachedTranscript();

      final extractor = _FakeAudioExtractor(output: '/should/not/be/used.m4a');
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioExtractor: extractor,
        audioItems: [audioItem],
      );
      await _seedAudioRows(database, [audioItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'en', accessToken: 'token');

      // 音频条目不应抽音轨。
      expect(extractor.calls, 0);

      container.dispose();
    });

    test('_getMimeType 正确映射文件扩展名', () {
      // 通过反射测试静态方法（用公开间接方式验证）
      // 验证 .m4a 文件不会硬编码为 audio/mpeg
      expect(
        TranscriptionTaskManager.getMimeTypeForTest('test.mp3'),
        'audio/mpeg',
      );
      expect(
        TranscriptionTaskManager.getMimeTypeForTest('test.m4a'),
        'audio/mp4',
      );
      expect(
        TranscriptionTaskManager.getMimeTypeForTest('test.wav'),
        'audio/wav',
      );
      expect(
        TranscriptionTaskManager.getMimeTypeForTest('test.flac'),
        'audio/flac',
      );
      expect(
        TranscriptionTaskManager.getMimeTypeForTest('test.ogg'),
        'audio/ogg',
      );
      expect(
        TranscriptionTaskManager.getMimeTypeForTest('test.opus'),
        'audio/opus',
      );
      expect(
        TranscriptionTaskManager.getMimeTypeForTest('clip.avi'),
        'video/x-msvideo',
      );
      expect(
        TranscriptionTaskManager.getMimeTypeForTest('TEST.MP3'),
        'audio/mpeg',
      );
      expect(
        TranscriptionTaskManager.getMimeTypeForTest('unknown.xyz'),
        'audio/mpeg',
      );
    });
  });

  test('大文件压缩后仍用素材原始 sha256 作缓存标识（不换成压缩产物 sha）', () async {
    final audio = _testAudioItem(audioSha256: 'abc123');
    final transcode = _FakeTranscodeService();

    when(() => mockFileOps.computeSha256(any())).thenAnswer((inv) async {
      final path = inv.positionalArguments.first as String;
      return path.contains('transcription_upload') ? 'compressed999' : 'abc123';
    });
    when(() => mockFileOps.getFileSize(any())).thenAnswer((inv) async {
      final path = inv.positionalArguments.first as String;
      return path.contains('transcription_upload') ? 400 : 1024;
    });
    when(
      () => mockApi.getUploadUrl(
        sha256: any(named: 'sha256'),
        mimeType: any(named: 'mimeType'),
        fileSize: any(named: 'fileSize'),
        accessToken: any(named: 'accessToken'),
      ),
    ).thenAnswer(
      (_) async => const UploadUrlResponse(
        audioExists: true,
        objectName: 'user-audio/o.m4a',
        publicUrl: 'https://example.com/o.m4a',
      ),
    );
    when(
      () => mockApi.submitTranscription(
        durationSeconds: any(named: 'durationSeconds'),
        sha256: any(named: 'sha256'),
        fileName: any(named: 'fileName'),
        objectName: any(named: 'objectName'),
        publicUrl: any(named: 'publicUrl'),
        mimeType: any(named: 'mimeType'),
        fileSize: any(named: 'fileSize'),
        language: any(named: 'language'),
        accessToken: any(named: 'accessToken'),
        mergeSentences: any(named: 'mergeSentences'),
      ),
    ).thenAnswer(
      (_) async => SubmitTranscriptionResponse(
        cached: true,
        transcript: TranscriptResult(
          sentences: [
            TranscriptSentence(
              text: 'Hallo',
              startTime: Duration.zero,
              endTime: const Duration(seconds: 1),
            ),
          ],
          fullText: 'Hallo',
        ),
      ),
    );

    final container = _createContainer(
      mockApi: mockApi,
      mockFileOps: mockFileOps,
      database: database,
      audioItems: [audio],
      transcodeService: transcode,
      remoteLimits: const RemoteTranscriptionLimits(maxUploadBytes: 500),
    );
    final notifier = container.read(transcriptionTaskManagerProvider.notifier);

    await notifier.startTranscription(audio, 'de', accessToken: 'token');

    expect(transcode.calls, 1);
    final uploadShas = verify(
      () => mockApi.getUploadUrl(
        sha256: captureAny(named: 'sha256'),
        mimeType: any(named: 'mimeType'),
        fileSize: any(named: 'fileSize'),
        accessToken: any(named: 'accessToken'),
      ),
    ).captured;
    expect(uploadShas, ['abc123']);
    final submitShas = verify(
      () => mockApi.submitTranscription(
        durationSeconds: any(named: 'durationSeconds'),
        sha256: captureAny(named: 'sha256'),
        fileName: any(named: 'fileName'),
        objectName: any(named: 'objectName'),
        publicUrl: any(named: 'publicUrl'),
        mimeType: any(named: 'mimeType'),
        fileSize: any(named: 'fileSize'),
        language: any(named: 'language'),
        accessToken: any(named: 'accessToken'),
        mergeSentences: any(named: 'mergeSentences'),
      ),
    ).captured;
    expect(submitShas, ['abc123']);

    container.dispose();
  });

  group('长音频自动分段转录', () {
    const maxDurationSeconds = 1800;
    const maxUploadBytes = 25 * 1024 * 1024;
    const limits = RemoteTranscriptionLimits(
      maxDurationSeconds: maxDurationSeconds,
      maxUploadBytes: maxUploadBytes,
    );
    const range0 = (startMs: 0, endMs: 1800000);
    const range1 = (startMs: 1800000, endMs: 3600000);
    final segment0 = TranscriptionSegmentRange(
      index: 0,
      startMs: range0.startMs,
      endMs: range0.endMs,
    );
    final segment1 = TranscriptionSegmentRange(
      index: 1,
      startMs: range1.startMs,
      endMs: range1.endMs,
    );

    TranscriptResult segmentTranscript(String text, List<String> words) {
      return TranscriptResult(
        sentences: [
          TranscriptSentence(
            text: text,
            startTime: const Duration(seconds: 1),
            endTime: const Duration(seconds: 3),
            startWordIndex: 0,
            endWordIndex: words.length - 1,
          ),
        ],
        words: [
          for (var i = 0; i < words.length; i++)
            WordTimestamp(
              word: words[i],
              startTime: Duration(seconds: 1 + i),
              endTime: Duration(seconds: 2 + i),
            ),
        ],
        fullText: text,
      );
    }

    test('长音频按实际时长分段：上传、轮询、合并词句时间轴与索引并清理临时文件', () async {
      const audioId = 'long-audio';
      final audioItem = _testAudioItem(
        id: audioId,
        name: 'Long Audio',
        audioSha256: 'origsha',
      ).copyWith(totalDuration: 3600);
      final segmenter = _FakeAudioSegmenter(
        probeResult: const Duration(seconds: 3600),
        ranges: const [range0, range1],
      );
      final sha0 = TranscriptionSegmentPlanner.cacheSha256(
        parentSha256: 'origsha',
        range: segment0,
      );
      final sha1 = TranscriptionSegmentPlanner.cacheSha256(
        parentSha256: 'origsha',
        range: segment1,
      );

      final uploadShas = <String>[];
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer((invocation) async {
        final sha = invocation.namedArguments[#sha256] as String;
        uploadShas.add(sha);
        return UploadUrlResponse(
          audioExists: false,
          uploadUrl: 'https://r2.test/$sha',
          objectName: 'user-audio/$sha.m4a',
          publicUrl: 'https://cdn.test/$sha.m4a',
        );
      });

      final uploadedPaths = <String>[];
      when(
        () => mockApi.uploadToR2(
          uploadUrl: any(named: 'uploadUrl'),
          filePath: any(named: 'filePath'),
          contentType: any(named: 'contentType'),
          cancelToken: any(named: 'cancelToken'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((invocation) async {
        uploadedPaths.add(invocation.namedArguments[#filePath] as String);
        final onProgress =
            invocation.namedArguments[#onProgress] as void Function(int, int)?;
        onProgress?.call(64, 128);
        onProgress?.call(128, 128);
      });

      final submitCalls =
          <
            ({
              String sha,
              int? durationSeconds,
              String language,
              String? fileName,
              int? fileSize,
              bool mergeSentences,
              bool force,
            })
          >[];
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
          mergeSentences: any(named: 'mergeSentences'),
          force: any(named: 'force'),
        ),
      ).thenAnswer((invocation) async {
        final args = invocation.namedArguments;
        final sha = args[#sha256] as String;
        submitCalls.add((
          sha: sha,
          durationSeconds: args[#durationSeconds] as int?,
          language: args[#language] as String,
          fileName: args[#fileName] as String?,
          fileSize: args[#fileSize] as int?,
          mergeSentences: args[#mergeSentences] as bool,
          force: args[#force] as bool,
        ));
        return SubmitTranscriptionResponse(
          cached: false,
          jobId: sha == sha0 ? 'job-0' : 'job-1',
        );
      });

      final polledJobs = <String>[];
      when(
        () =>
            mockApi.getJobStatus(any(), accessToken: any(named: 'accessToken')),
      ).thenAnswer((invocation) async {
        final jobId = invocation.positionalArguments.first as String;
        polledJobs.add(jobId);
        return const JobStatusResponse(status: 'succeeded');
      });

      when(
        () => mockApi.getTranscript(
          any(),
          any(),
          accessToken: any(named: 'accessToken'),
          jobId: any(named: 'jobId'),
          mergeSentences: any(named: 'mergeSentences'),
        ),
      ).thenAnswer((invocation) async {
        final jobId = invocation.namedArguments[#jobId] as String?;
        if (jobId == null) throw dioError(404);
        return jobId == 'job-0'
            ? segmentTranscript('Erster Satz', ['Erster', 'Satz'])
            : segmentTranscript('Zweiter Satz', ['Zweiter', 'Satz']);
      });

      when(() => mockFileOps.getFileSize(any()))
          .thenAnswer((_) async => 26 * 1024 * 1024);
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
        audioSegmenter: segmenter,
        transcodeService: _FakeTranscodeService(),
        remoteLimits: limits,
      );
      addTearDown(container.dispose);
      await _seedAudioRows(database, [audioItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );
      final states = <TranscriptionTaskState>[];
      container.listen(
        transcriptionTaskManagerProvider.select((m) => m[audioId]),
        (_, next) {
          if (next != null) states.add(next);
        },
      );

      await notifier.startTranscription(audioItem, 'de', accessToken: 'token');

      expect(notifier.getTaskState(audioId), isA<TranscriptionCompleted>());
      expect(segmenter.probeCalls, 1);
      expect(segmenter.lastProbePath, contains('audios/test.mp3'));
      expect(segmenter.lastSourcePath, contains('audios/test.mp3'));
      expect(segmenter.lastKnownDuration, const Duration(seconds: 3600));
      expect(segmenter.lastMaxDurationSeconds, maxDurationSeconds);
      expect(segmenter.lastMaxUploadBytes, maxUploadBytes);
      expect(segmenter.prepareCalls, 1);

      expect(uploadShas, [sha0, sha1]);
      expect(uploadedPaths, hasLength(2));
      expect(uploadedPaths.first, endsWith('seg_0.m4a'));
      expect(uploadedPaths.last, endsWith('seg_1.m4a'));
      expect(submitCalls, hasLength(2));
      expect(submitCalls.map((call) => call.sha), [sha0, sha1]);
      for (final call in submitCalls) {
        expect(call.durationSeconds, 1800);
        expect(call.language, 'de');
        expect(call.fileSize, 128);
        expect(call.mergeSentences, isFalse);
        expect(call.force, isFalse);
      }
      expect(submitCalls[0].fileName, contains('(1/2)'));
      expect(submitCalls[1].fileName, contains('(2/2)'));
      expect(polledJobs, ['job-0', 'job-1']);

      expect(
        states.whereType<TranscriptionCompressing>().any(
          (state) => state.segmentCount == 2 && state.completedSegments == 2,
        ),
        isTrue,
      );
      expect(
        states.whereType<TranscriptionUploading>().any(
          (state) => state.segmentCount == 2 && state.segmentIndex == 1,
        ),
        isTrue,
      );
      expect(
        states.whereType<TranscriptionProcessing>().any(
          (state) =>
              state.segmentCount == 2 &&
              state.completedSegments == 0 &&
              state.jobId == 'job-0',
        ),
        isTrue,
      );

      final savedSrt = await database.audioItemDao.getTranscriptSrt(audioId);
      expect(savedSrt, isNotNull);
      expect(savedSrt, contains('Erster Satz'));
      expect(savedSrt, contains('Zweiter Satz'));
      expect(savedSrt, contains('00:30:01,000 --> 00:30:03,000'));

      final wordsJson = await database.audioItemDao.getWordTimestamps(audioId);
      final mergedWords = decodeWordTimestamps(wordsJson!)!;
      expect(mergedWords, hasLength(4));
      expect(mergedWords[0].startTime, const Duration(seconds: 1));
      expect(mergedWords[1].startTime, const Duration(seconds: 2));
      expect(mergedWords[2].startTime, const Duration(seconds: 1801));
      expect(mergedWords[3].startTime, const Duration(seconds: 1802));
      expect(mergedWords[2].word, 'Zweiter');

      // 分段临时目录（含 prepare 标记与分片文件）已清理。
      expect(await segmenter.lastOutputDir!.exists(), isFalse);
    });

    test('分片轮询失败不覆盖原字幕，状态失败且临时目录清理', () async {
      const audioId = 'long-fail';
      final audioItem = _testAudioItem(
        id: audioId,
        audioSha256: 'origsha',
      ).copyWith(totalDuration: 3600);
      final segmenter = _FakeAudioSegmenter(
        probeResult: const Duration(seconds: 3600),
        ranges: const [range0, range1],
      );
      await _seedAudioRows(database, [audioItem]);
      await database.audioItemDao.saveTranscriptContent(
        audioId,
        srt: 'OLD SUBTITLE',
        wordTimestampsJson: '[{"word":"old","startTime":0,"endTime":1}]',
      );

      final sha0 = TranscriptionSegmentPlanner.cacheSha256(
        parentSha256: 'origsha',
        range: segment0,
      );
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/seg.m4a',
          publicUrl: 'https://cdn.test/seg.m4a',
        ),
      );
      var submitCount = 0;
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
          mergeSentences: any(named: 'mergeSentences'),
          force: any(named: 'force'),
        ),
      ).thenAnswer((invocation) async {
        submitCount += 1;
        if (invocation.namedArguments[#sha256] == sha0) {
          return SubmitTranscriptionResponse(
            cached: true,
            transcript: segmentTranscript('Erster Satz', ['Erster', 'Satz']),
          );
        }
        return const SubmitTranscriptionResponse(
          cached: false,
          jobId: 'job-fail',
        );
      });
      when(
        () => mockApi.getJobStatus(
          'job-fail',
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const JobStatusResponse(
          status: 'failed',
          errorMessage: 'whisper failed',
        ),
      );

      when(() => mockFileOps.getFileSize(any()))
          .thenAnswer((_) async => 26 * 1024 * 1024);
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
        audioSegmenter: segmenter,
        transcodeService: _FakeTranscodeService(),
        remoteLimits: limits,
      );
      addTearDown(container.dispose);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'de', accessToken: 'token');

      expect(submitCount, 2);
      expect(notifier.getTaskState(audioId), isA<TranscriptionFailed>());
      final failed = notifier.getTaskState(audioId) as TranscriptionFailed;
      expect(failed.message, 'server');
      expect(
        await database.audioItemDao.getTranscriptSrt(audioId),
        'OLD SUBTITLE',
      );
      expect(
        await database.audioItemDao.getWordTimestamps(audioId),
        '[{"word":"old","startTime":0,"endTime":1}]',
      );
      verifyNever(
        () => mockApi.getTranscript(
          any(),
          any(),
          accessToken: any(named: 'accessToken'),
          jobId: 'job-fail',
          mergeSentences: any(named: 'mergeSentences'),
        ),
      );
      expect(await segmenter.lastOutputDir!.exists(), isFalse);
    });

    test('取消分段任务重置 Idle 且清理已准备的临时分片', () async {
      const audioId = 'long-cancel';
      final audioItem = _testAudioItem(
        id: audioId,
        audioSha256: 'origsha',
      ).copyWith(totalDuration: 3600);
      final started = Completer<void>();
      final gate = Completer<void>();
      final segmenter = _FakeAudioSegmenter(
        probeResult: const Duration(seconds: 3600),
        ranges: const [range0, range1],
        prepareStarted: started,
        prepareGate: gate,
      );
      when(() => mockFileOps.getFileSize(any()))
          .thenAnswer((_) async => 26 * 1024 * 1024);
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
        audioSegmenter: segmenter,
        transcodeService: _FakeTranscodeService(),
        remoteLimits: limits,
      );
      addTearDown(container.dispose);
      await _seedAudioRows(database, [audioItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      final future = notifier.startTranscription(
        audioItem,
        'de',
        accessToken: 'token',
      );
      await started.future.timeout(const Duration(seconds: 5));
      expect(segmenter.lastOutputDir, isNotNull);
      expect(await segmenter.lastOutputDir!.exists(), isTrue);

      notifier.cancelTranscription(audioId);
      gate.complete();
      await future.timeout(const Duration(seconds: 5));

      expect(notifier.getTaskState(audioId), isA<TranscriptionIdle>());
      expect(await segmenter.lastOutputDir!.exists(), isFalse);
      verifyNever(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      );
    });

    test('分段压缩失败后可重试，失败不覆盖原字幕，重试成功保存合并结果', () async {
      const audioId = 'long-retry';
      final audioItem = _testAudioItem(
        id: audioId,
        audioSha256: 'origsha',
      ).copyWith(totalDuration: 3600);
      final segmenter = _FakeAudioSegmenter(
        probeResult: const Duration(seconds: 3600),
        ranges: const [range0, range1],
        failFirstPrepare: true,
      );
      await _seedAudioRows(database, [audioItem]);
      await database.audioItemDao.saveTranscriptContent(
        audioId,
        srt: 'OLD SUBTITLE',
        wordTimestampsJson: null,
      );

      final sha0 = TranscriptionSegmentPlanner.cacheSha256(
        parentSha256: 'origsha',
        range: segment0,
      );
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/seg.m4a',
          publicUrl: 'https://cdn.test/seg.m4a',
        ),
      );
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
          mergeSentences: any(named: 'mergeSentences'),
          force: any(named: 'force'),
        ),
      ).thenAnswer((invocation) async {
        final sha = invocation.namedArguments[#sha256];
        return SubmitTranscriptionResponse(
          cached: true,
          transcript: sha == sha0
              ? segmentTranscript('Erster Satz', ['Erster', 'Satz'])
              : segmentTranscript('Zweiter Satz', ['Zweiter', 'Satz']),
        );
      });

      when(() => mockFileOps.getFileSize(any()))
          .thenAnswer((_) async => 26 * 1024 * 1024);
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
        audioSegmenter: segmenter,
        transcodeService: _FakeTranscodeService(),
        remoteLimits: limits,
      );
      addTearDown(container.dispose);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'de', accessToken: 'token');
      final failedState = notifier.getTaskState(audioId);
      expect(failedState, isA<TranscriptionFailed>());
      expect((failedState as TranscriptionFailed).message, 'compression');
      expect(await segmenter.outputDirs.first.exists(), isFalse);
      expect(
        await database.audioItemDao.getTranscriptSrt(audioId),
        'OLD SUBTITLE',
      );

      await notifier.startTranscription(audioItem, 'de', accessToken: 'token');
      expect(segmenter.prepareCalls, 2);
      expect(notifier.getTaskState(audioId), isA<TranscriptionCompleted>());
      final savedSrt = await database.audioItemDao.getTranscriptSrt(audioId);
      expect(savedSrt, contains('Erster Satz'));
      expect(savedSrt, contains('Zweiter Satz'));
      expect(savedSrt, isNot(contains('OLD SUBTITLE')));
      expect(await segmenter.outputDirs.last.exists(), isFalse);
    });

    test('长视频按抽出音轨的实际时长分段（不按素材元数据），保留视频原始指纹与德语地区语言', () async {
      const audioId = 'long-video';
      final video = _testAudioItem(
        id: audioId,
        name: 'Long Video',
        audioPath: 'videos/long.mp4',
        audioSha256: 'vsha',
        originalAudioSha256: 'vsha',
      ).copyWith(totalDuration: 7200);
      final extractor = _FakeAudioExtractor(
        output: '/tmp/extracted-long-audio.m4a',
      );
      final segmenter = _FakeAudioSegmenter(
        probeResult: const Duration(seconds: 3600),
        ranges: const [range0, range1],
      );
      final sha0 = TranscriptionSegmentPlanner.cacheSha256(
        parentSha256: 'vsha',
        range: segment0,
      );
      final sha1 = TranscriptionSegmentPlanner.cacheSha256(
        parentSha256: 'vsha',
        range: segment1,
      );
      final uploadShas = <String>[];
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer((invocation) async {
        final sha = invocation.namedArguments[#sha256] as String;
        uploadShas.add(sha);
        return const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/video-seg.m4a',
          publicUrl: 'https://cdn.test/video-seg.m4a',
        );
      });
      final submitCalls = <({String sha, String language, int? duration})>[];
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
          mergeSentences: any(named: 'mergeSentences'),
          force: any(named: 'force'),
        ),
      ).thenAnswer((invocation) async {
        final args = invocation.namedArguments;
        final sha = args[#sha256] as String;
        submitCalls.add((
          sha: sha,
          language: args[#language] as String,
          duration: args[#durationSeconds] as int?,
        ));
        return SubmitTranscriptionResponse(
          cached: true,
          transcript: sha == sha0
              ? segmentTranscript('Erster Satz', ['Erster', 'Satz'])
              : segmentTranscript('Zweiter Satz', ['Zweiter', 'Satz']),
        );
      });

      when(() => mockFileOps.getFileSize(any()))
          .thenAnswer((_) async => 26 * 1024 * 1024);
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [video],
        audioExtractor: extractor,
        audioSegmenter: segmenter,
        transcodeService: _FakeTranscodeService(),
        remoteLimits: limits,
        germanRegion: GermanRegion.austria,
      );
      addTearDown(container.dispose);
      await _seedAudioRows(database, [video]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(video, 'de', accessToken: 'token');

      expect(extractor.calls, 1);
      expect(extractor.lastVideoPath, endsWith('videos/long.mp4'));
      expect(segmenter.lastSourcePath, '/tmp/extracted-long-audio.m4a');
      expect(segmenter.lastKnownDuration, const Duration(seconds: 3600));
      expect(uploadShas, [sha0, sha1]);
      expect(submitCalls, hasLength(2));
      expect(submitCalls.every((call) => call.duration == 1800), isTrue);
      for (final call in submitCalls) {
        expect(call.language, 'de-AT');
        expect(call.sha, isNot('vsha'));
      }
      expect(notifier.getTaskState(audioId), isA<TranscriptionCompleted>());
      final savedSrt = await database.audioItemDao.getTranscriptSrt(audioId);
      expect(savedSrt, contains('Erster Satz'));
      expect(savedSrt, contains('Zweiter Satz'));
      expect(await segmenter.lastOutputDir!.exists(), isFalse);
    });

    test('超过 1800 秒的小文件不上传分片，直接交给网关按 300 秒切片', () async {
      const audioId = 'long-direct';
      final audioItem = _testAudioItem(
        id: audioId,
        name: 'Long Direct Audio',
        audioSha256: 'directsha',
      ).copyWith(totalDuration: 3600);
      final segmenter = _FakeAudioSegmenter(
        probeResult: const Duration(seconds: 3600),
      );
      final uploadShas = <String>[];
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer((invocation) async {
        uploadShas.add(invocation.namedArguments[#sha256] as String);
        return const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/directsha.m4a',
          publicUrl: 'https://cdn.test/directsha.m4a',
        );
      });
      int? submittedDuration;
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
          mergeSentences: any(named: 'mergeSentences'),
          force: any(named: 'force'),
        ),
      ).thenAnswer((invocation) async {
        submittedDuration =
            invocation.namedArguments[#durationSeconds] as int?;
        return SubmitTranscriptionResponse(
          cached: true,
          transcript: segmentTranscript('Lang', ['Lang']),
        );
      });
      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
        audioSegmenter: segmenter,
        remoteLimits: limits,
      );
      addTearDown(container.dispose);
      await _seedAudioRows(database, [audioItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'de', accessToken: 'token');

      expect(notifier.getTaskState(audioId), isA<TranscriptionCompleted>());
      expect(segmenter.probeCalls, 0);
      expect(segmenter.prepareCalls, 0);
      expect(uploadShas, ['directsha']);
      expect(submittedDuration, 3600);
    });

    test('短视频/短音频按实际时长走原单文件流程，不进入分段', () async {
      const audioId = 'short-video';
      final video = _testAudioItem(
        id: audioId,
        name: 'Short Video',
        audioPath: 'videos/short.mp4',
        audioSha256: 'vsha',
        originalAudioSha256: 'vsha',
      ).copyWith(totalDuration: 3600);
      final extractor = _FakeAudioExtractor(
        output: '/tmp/extracted-short-audio.m4a',
      );
      final segmenter = _FakeAudioSegmenter(
        probeResult: const Duration(seconds: 300),
      );
      final uploadShas = <String>[];
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer((invocation) async {
        uploadShas.add(invocation.namedArguments[#sha256] as String);
        return const UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/vsha.m4a',
          publicUrl: 'https://cdn.test/vsha.m4a',
        );
      });
      final submitCalls = <({String sha, int? duration, String language})>[];
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
          mergeSentences: any(named: 'mergeSentences'),
          force: any(named: 'force'),
        ),
      ).thenAnswer((invocation) async {
        final args = invocation.namedArguments;
        submitCalls.add((
          sha: args[#sha256] as String,
          duration: args[#durationSeconds] as int?,
          language: args[#language] as String,
        ));
        return SubmitTranscriptionResponse(
          cached: true,
          transcript: segmentTranscript('Kurz', ['Kurz']),
        );
      });

      when(() => mockFileOps.getFileSize(any()))
          .thenAnswer((_) async => 26 * 1024 * 1024);
      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [video],
        audioExtractor: extractor,
        audioSegmenter: segmenter,
        transcodeService: _FakeTranscodeService(),
        remoteLimits: limits,
        germanRegion: GermanRegion.austria,
      );
      addTearDown(container.dispose);
      await _seedAudioRows(database, [video]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);
      await notifier.startTranscription(video, 'de', accessToken: 'token');

      expect(segmenter.probeCalls, 1);
      expect(segmenter.prepareCalls, 0);
      expect(submitCalls, hasLength(1));
      expect(uploadShas, ['vsha']);
      expect(submitCalls.single.sha, 'vsha');
      expect(submitCalls.single.duration, 300);
      expect(submitCalls.single.language, 'de-AT');
      expect(notifier.getTaskState(audioId), isA<TranscriptionCompleted>());
    });

    test('整段压缩后仍超字节上限时自动分段完成，临时压缩文件清理', () async {
      const audioId = 'byte-limited';
      const smallLimits = RemoteTranscriptionLimits(
        maxDurationSeconds: 1800,
        maxUploadBytes: 1024 * 1024,
      );
      final audioItem = _testAudioItem(
        id: audioId,
        name: 'Byte Limited',
        audioSha256: 'bytsha',
      ).copyWith(totalDuration: 300);
      final transcode = _RecordingTranscodeService();
      final segmenter = _FakeAudioSegmenter(
        probeResult: const Duration(seconds: 300),
      );
      // 原文件与压缩后的整段文件都大于远程 1MiB 字节上限。
      when(() => mockFileOps.getFileSize(any()))
          .thenAnswer((_) async => 2 * 1024 * 1024);
      final uploadShas = <String>[];
      when(
        () => mockApi.getUploadUrl(
          sha256: any(named: 'sha256'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer((invocation) async {
        final sha = invocation.namedArguments[#sha256] as String;
        uploadShas.add(sha);
        return UploadUrlResponse(
          audioExists: true,
          objectName: 'user-audio/$sha.m4a',
          publicUrl: 'https://cdn.test/$sha.m4a',
        );
      });
      final submitDurations = <int?>[];
      when(
        () => mockApi.submitTranscription(
          durationSeconds: any(named: 'durationSeconds'),
          sha256: any(named: 'sha256'),
          fileName: any(named: 'fileName'),
          objectName: any(named: 'objectName'),
          publicUrl: any(named: 'publicUrl'),
          mimeType: any(named: 'mimeType'),
          fileSize: any(named: 'fileSize'),
          language: any(named: 'language'),
          accessToken: any(named: 'accessToken'),
          mergeSentences: any(named: 'mergeSentences'),
          force: any(named: 'force'),
        ),
      ).thenAnswer((invocation) async {
        submitDurations.add(
          invocation.namedArguments[#durationSeconds] as int?,
        );
        return SubmitTranscriptionResponse(
          cached: true,
          transcript: segmentTranscript('Teil', ['Teil']),
        );
      });

      final container = _createContainer(
        mockApi: mockApi,
        mockFileOps: mockFileOps,
        database: database,
        audioItems: [audioItem],
        transcodeService: transcode,
        audioSegmenter: segmenter,
        remoteLimits: smallLimits,
      );
      addTearDown(container.dispose);
      await _seedAudioRows(database, [audioItem]);
      final notifier = container.read(
        transcriptionTaskManagerProvider.notifier,
      );

      await notifier.startTranscription(audioItem, 'de', accessToken: 'token');

      expect(transcode.calls, 1);
      expect(transcode.outputs, hasLength(1));
      expect(await transcode.outputs.single.exists(), isFalse);
      expect(segmenter.prepareCalls, 1);
      expect(segmenter.lastSourcePath, contains('audios/test.mp3'));
      expect(segmenter.lastMaxUploadBytes, 1024 * 1024);
      expect(uploadShas, hasLength(2));
      expect(uploadShas.every((sha) => sha != 'bytsha'), isTrue);
      expect(submitDurations, [150, 150]);
      expect(notifier.getTaskState(audioId), isA<TranscriptionCompleted>());
      final savedSrt = await database.audioItemDao.getTranscriptSrt(audioId);
      expect(savedSrt, contains('00:00:01,000 --> 00:00:03,000'));
      expect(savedSrt, contains('00:02:31,000 --> 00:02:33,000'));
      expect(await segmenter.lastOutputDir!.exists(), isFalse);
    });
  });
}
