// 德语长串句界恢复：转录 Provider 端到端单测（合成数据，不引入真实网关响应）。
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:echo_loop/database/app_database.dart' as db;
import 'package:echo_loop/database/app_database.dart'
    show configureAppDatabaseConnection;
import 'package:echo_loop/database/providers.dart';
import 'package:echo_loop/features/subscription/providers/subscription_controller.dart'
    show entitlementQuotaDivergenceHandlerProvider;
import 'package:echo_loop/models/audio_item.dart';
import 'package:echo_loop/models/word_timestamp.dart';
import 'package:echo_loop/providers/audio_library_provider.dart';
import 'package:echo_loop/providers/transcription_task_provider.dart';
import 'package:echo_loop/services/native_audio_decoder.dart';
import 'package:echo_loop/services/subtitle_auto_align_service.dart';
import 'package:echo_loop/services/transcription_api_client.dart';
import 'package:echo_loop/utils/srt_generator.dart';
import 'package:flutter_riverpod/misc.dart';

import '../helpers/mock_providers.dart';

class _MockTranscriptionApiClient extends Mock
    implements TranscriptionApiClient {}

class _MockTranscriptionFileOps extends Mock implements TranscriptionFileOps {}

class _FakeAudioItem extends Fake implements AudioItem {}

class _FakePcmDecoder implements NativeAudioDecoder {
  _FakePcmDecoder(this.data);

  final DecodedAudioData data;
  int calls = 0;

  @override
  bool get isSupported => true;

  @override
  Future<DecodedAudioData?> decode(String audioPath) async {
    calls++;
    return data;
  }
}

/// 6 段德语短语，每段 4 词，段间 0.6s 纯静音；相邻词时间戳重叠 50ms。
/// 总时长 9.3s，整段合并为一条无标点长句。
({DecodedAudioData audio, TranscriptResult transcript})
_buildSyntheticGermanTranscript() {
  const wordsPerPhrase = 4;
  const phraseCount = 6;
  const wordStepMs = 250;
  const wordDurationMs = 300;
  const phraseStartStepMs = 1650;
  const speechDurationMs = 1050;

  const tokens = [
    'guten',
    'tag',
    'wie',
    'geht',
    'es',
    'ihnen',
    'heute',
    'gut',
    'ich',
    'hätte',
    'gern',
    'einen',
    'kaffee',
    'und',
    'ein',
    'stück',
    'kuchen',
    'bitte',
    'ohne',
    'zucker',
    'das',
    'klingt',
    'wirklich',
    'angenehm',
  ];
  expect(tokens.length, wordsPerPhrase * phraseCount);

  final words = <WordTimestamp>[];
  for (var p = 0; p < phraseCount; p++) {
    final phraseStart = p * phraseStartStepMs;
    for (var j = 0; j < wordsPerPhrase; j++) {
      final start = phraseStart + j * wordStepMs;
      words.add(
        WordTimestamp(
          word: tokens[p * wordsPerPhrase + j],
          startTime: Duration(milliseconds: start),
          endTime: Duration(milliseconds: start + wordDurationMs),
        ),
      );
    }
  }
  final endMs = (phraseCount - 1) * phraseStartStepMs + speechDurationMs;

  final samples = Float32List(endMs);
  for (var p = 0; p < phraseCount; p++) {
    final start = p * phraseStartStepMs;
    final end = start + speechDurationMs;
    for (var i = start; i < end; i++) {
      samples[i] = 0.4;
    }
  }

  return (
    audio: DecodedAudioData(samples: samples, sampleRate: 1000),
    transcript: TranscriptResult(
      sentences: [
        TranscriptSentence(
          text: tokens.join(' '),
          startTime: Duration.zero,
          endTime: Duration(milliseconds: endMs),
        ),
      ],
      words: words,
      fullText: tokens.join(' '),
    ),
  );
}

AudioItem _audioItem({String id = 'de-audio-1'}) => AudioItem(
  id: id,
  name: 'Synthetic German',
  audioPath: 'audios/synthetic_de.m4a',
  addedDate: DateTime(2026),
  totalDuration: 10,
  audioSha256: 'sha-de',
);

/// 常规德语缓存字幕：多句、带标点，不应触发句界恢复，也不应额外解码。
TranscriptResult _buildNormalGermanTranscript() {
  const tokens = ['guten', 'tag', 'wie', 'geht', 'es', 'ihnen'];
  final words = <WordTimestamp>[
    for (var i = 0; i < tokens.length; i++)
      WordTimestamp(
        word: tokens[i],
        startTime: Duration(milliseconds: i * 300),
        endTime: Duration(milliseconds: i * 300 + 250),
      ),
  ];
  return TranscriptResult(
    sentences: const [
      TranscriptSentence(
        text: 'guten tag.',
        startTime: Duration.zero,
        endTime: Duration(milliseconds: 550),
      ),
      TranscriptSentence(
        text: 'wie geht es ihnen?',
        startTime: Duration(milliseconds: 600),
        endTime: Duration(milliseconds: 1450),
      ),
    ],
    words: words,
    fullText: 'guten tag. wie geht es ihnen?',
  );
}

/// 常规德语单条短句缓存：词数与时长均不满足异常长串条件。
TranscriptResult _buildNormalShortGermanTranscript() {
  const tokens = ['guten', 'tag', 'wie', 'geht'];
  final words = <WordTimestamp>[
    for (var i = 0; i < tokens.length; i++)
      WordTimestamp(
        word: tokens[i],
        startTime: Duration(milliseconds: i * 250),
        endTime: Duration(milliseconds: i * 250 + 250),
      ),
  ];
  return TranscriptResult(
    sentences: const [
      TranscriptSentence(
        text: 'guten tag wie geht',
        startTime: Duration.zero,
        endTime: Duration(milliseconds: 1000),
      ),
    ],
    words: words,
    fullText: 'guten tag wie geht',
  );
}

ProviderContainer _createContainer({
  required _MockTranscriptionApiClient mockApi,
  required _MockTranscriptionFileOps mockFileOps,
  required db.AppDatabase database,
  required DecodedAudioData audio,
  _FakePcmDecoder? decoder,
}) {
  final effectiveDecoder = decoder ?? _FakePcmDecoder(audio);
  final overrides = <Override>[
    transcriptionApiClientProvider.overrideWithValue(mockApi),
    transcriptionFileOpsProvider.overrideWithValue(mockFileOps),
    appDatabaseProvider.overrideWithValue(database),
    audioLibraryProvider.overrideWith(TestAudioLibrary.new),
    entitlementQuotaDivergenceHandlerProvider.overrideWithValue((_) {}),
    analyticsOverride(),
    subtitleAutoAlignServiceProvider.overrideWithValue(
      SubtitleAutoAlignService(decoder: effectiveDecoder),
    ),
  ];
  return ProviderContainer(overrides: overrides);
}

Future<void> _seedAudioRow(db.AppDatabase database, AudioItem item) async {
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

DioException _notFound() {
  final request = RequestOptions();
  return DioException.badResponse(
    statusCode: 404,
    requestOptions: request,
    response: Response<Map<String, Object?>>(
      requestOptions: request,
      statusCode: 404,
      data: {'error': 'Transcript not found'},
    ),
  );
}

void _stubFreshTranscriptFlow({
  required _MockTranscriptionApiClient mockApi,
  required _MockTranscriptionFileOps mockFileOps,
  required TranscriptResult transcript,
  required String language,
}) {
  when(() => mockFileOps.getDataDir())
      .thenAnswer((_) async => Directory.systemTemp);
  when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);
  when(
    () => mockApi.getTranscript(
      any(),
      any(),
      accessToken: any(named: 'accessToken'),
      mergeSentences: any(named: 'mergeSentences'),
    ),
  ).thenThrow(_notFound());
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
      objectName: 'user-audio/sha-de.m4a',
      publicUrl: 'https://example.com/sha-de.m4a',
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
    (_) async =>
        const SubmitTranscriptionResponse(cached: false, jobId: 'job-de-1'),
  );
  when(
    () => mockApi.getJobStatus(
      'job-de-1',
      accessToken: any(named: 'accessToken'),
    ),
  ).thenAnswer((_) async => const JobStatusResponse(status: 'succeeded'));
  when(
    () => mockApi.getTranscript(
      'sha-de',
      language,
      accessToken: any(named: 'accessToken'),
      jobId: 'job-de-1',
      mergeSentences: any(named: 'mergeSentences'),
    ),
  ).thenAnswer((_) async => transcript);
}

Future<void> _runFreshFlow({
  required _MockTranscriptionApiClient mockApi,
  required _MockTranscriptionFileOps mockFileOps,
  required db.AppDatabase database,
  required AudioItem item,
  required DecodedAudioData audio,
  required TranscriptResult transcript,
  required String language,
  required bool autoMergeShortSentences,
}) async {
  _stubFreshTranscriptFlow(
    mockApi: mockApi,
    mockFileOps: mockFileOps,
    transcript: transcript,
    language: language,
  );
  final container = _createContainer(
    mockApi: mockApi,
    mockFileOps: mockFileOps,
    database: database,
    audio: audio,
  );
  addTearDown(container.dispose);
  await _seedAudioRow(database, item);
  (container.read(audioLibraryProvider.notifier) as TestAudioLibrary).setItems([
    item,
  ]);
  final notifier = container.read(transcriptionTaskManagerProvider.notifier);

  var finished = false;
  fakeAsync((async) {
    unawaited(
      notifier
          .startTranscription(
            item,
            language,
            accessToken: 'token',
            autoMergeShortSentences: autoMergeShortSentences,
          )
          .then((_) => finished = true),
    );
    async.elapse(const Duration(seconds: 3));
  });
  expect(finished, isTrue);
  expect(notifier.getTaskState(item.id), isA<TranscriptionCompleted>());
}

Future<List<TranscriptSentence>> _savedSentencesFromSrt(
  db.AppDatabase database,
  String audioId,
) async {
  final srt = await database.audioItemDao.getTranscriptSrt(audioId);
  expect(srt, isNotNull);
  final blocks = srt!.trim().split(RegExp(r'\n\s*\n'));
  return [
    for (final block in blocks)
      if (block.trim().isNotEmpty)
        TranscriptSentence(
          text: block.split('\n').skip(2).join('\n').trim(),
          startTime: Duration.zero,
          endTime: Duration.zero,
        ),
  ];
}

/// 断言长串确实被分句，同时存库词数、词序与每个词时间逐项与云端原始词一致。
Future<void> _expectSavedGermanSplitWithOriginalWords(
  db.AppDatabase database,
  AudioItem item,
  TranscriptResult transcript,
) async {
  final srt = await database.audioItemDao.getTranscriptSrt(item.id);
  expect(srt, isNotNull);
  expect(
    RegExp('-->').allMatches(srt!).length,
    greaterThan(1),
    reason: '德语未合并长串应按明显停顿拆成多条字幕',
  );
  final savedSentences = await _savedSentencesFromSrt(database, item.id);
  expect(savedSentences.map((s) => s.text).join(' '), transcript.fullText);

  final encodedWords = await database.audioItemDao.getWordTimestamps(item.id);
  expect(encodedWords, isNotNull);
  final savedWords = decodeWordTimestamps(encodedWords!);
  expect(savedWords, isNotNull);
  expect(savedWords!.length, transcript.words!.length, reason: '存库词数应保持不变');
  final expectedWords = [
    for (final word in transcript.words!)
      '${word.word}:${word.startTime.inMilliseconds}-${word.endTime.inMilliseconds}',
  ];
  final actualWords = [
    for (final word in savedWords)
      '${word.word}:${word.startTime.inMilliseconds}-${word.endTime.inMilliseconds}',
  ];
  expect(actualWords, expectedWords, reason: '存库词序与词时间应逐项保持不变');
}

Future<void> _runPrefetchCacheHitFlow({
  required _MockTranscriptionApiClient mockApi,
  required _MockTranscriptionFileOps mockFileOps,
  required db.AppDatabase database,
  required AudioItem item,
  required DecodedAudioData audio,
  required TranscriptResult transcript,
  required String language,
  required bool autoMergeShortSentences,
  required _FakePcmDecoder decoder,
}) async {
  final container = _createContainer(
    mockApi: mockApi,
    mockFileOps: mockFileOps,
    database: database,
    audio: audio,
    decoder: decoder,
  );
  addTearDown(container.dispose);
  await _seedAudioRow(database, item);
  (container.read(audioLibraryProvider.notifier) as TestAudioLibrary).setItems([
    item,
  ]);

  when(() => mockFileOps.getDataDir())
      .thenAnswer((_) async => Directory.systemTemp);
  when(
    () => mockApi.getTranscript(
      any(),
      any(),
      accessToken: any(named: 'accessToken'),
      mergeSentences: any(named: 'mergeSentences'),
    ),
  ).thenAnswer((_) async => transcript);

  final notifier = container.read(transcriptionTaskManagerProvider.notifier);
  var finished = false;
  fakeAsync((async) {
    unawaited(
      notifier
          .startTranscription(
            item,
            language,
            accessToken: 'token',
            autoMergeShortSentences: autoMergeShortSentences,
          )
          .then((_) => finished = true),
    );
    async.elapse(const Duration(seconds: 1));
  });
  expect(finished, isTrue);
  expect(notifier.getTaskState(item.id), isA<TranscriptionCompleted>());
}

Future<void> _runSubmitCacheHitFlow({
  required _MockTranscriptionApiClient mockApi,
  required _MockTranscriptionFileOps mockFileOps,
  required db.AppDatabase database,
  required AudioItem item,
  required DecodedAudioData audio,
  required TranscriptResult transcript,
  required String language,
  required bool autoMergeShortSentences,
  required _FakePcmDecoder decoder,
}) async {
  final container = _createContainer(
    mockApi: mockApi,
    mockFileOps: mockFileOps,
    database: database,
    audio: audio,
    decoder: decoder,
  );
  addTearDown(container.dispose);
  await _seedAudioRow(database, item);
  (container.read(audioLibraryProvider.notifier) as TestAudioLibrary).setItems([
    item,
  ]);

  when(() => mockFileOps.getDataDir())
      .thenAnswer((_) async => Directory.systemTemp);
  when(() => mockFileOps.getFileSize(any())).thenAnswer((_) async => 1024);
  when(
    () => mockApi.getTranscript(
      any(),
      any(),
      accessToken: any(named: 'accessToken'),
      mergeSentences: any(named: 'mergeSentences'),
    ),
  ).thenThrow(_notFound());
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
      objectName: 'user-audio/sha-de.m4a',
      publicUrl: 'https://example.com/sha-de.m4a',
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
    (_) async =>
        SubmitTranscriptionResponse(cached: true, transcript: transcript),
  );

  final notifier = container.read(transcriptionTaskManagerProvider.notifier);
  var finished = false;
  fakeAsync((async) {
    unawaited(
      notifier
          .startTranscription(
            item,
            language,
            accessToken: 'token',
            autoMergeShortSentences: autoMergeShortSentences,
          )
          .then((_) => finished = true),
    );
    async.elapse(const Duration(seconds: 1));
  });
  expect(finished, isTrue);
  expect(notifier.getTaskState(item.id), isA<TranscriptionCompleted>());
}

void _verifyNoUploadUrlOrSubmit(_MockTranscriptionApiClient mockApi) {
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
  _verifyNoR2Upload(mockApi);
}

void _verifyNoR2Upload(_MockTranscriptionApiClient mockApi) {
  verifyNever(
    () => mockApi.uploadToR2(
      uploadUrl: any(named: 'uploadUrl'),
      filePath: any(named: 'filePath'),
      contentType: any(named: 'contentType'),
      cancelToken: any(named: 'cancelToken'),
      onProgress: any(named: 'onProgress'),
    ),
  );
}

void main() {
  late _MockTranscriptionApiClient mockApi;
  late _MockTranscriptionFileOps mockFileOps;
  late db.AppDatabase database;

  setUpAll(() {
    registerFallbackValue(_FakeAudioItem());
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockApi = _MockTranscriptionApiClient();
    mockFileOps = _MockTranscriptionFileOps();
    database = db.AppDatabase(
      NativeDatabase.memory(setup: configureAppDatabaseConnection),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('德语 merge=false：新转录的单条无标点超长串按明显静音恢复句界且不改词时间', () async {
    final fixture = _buildSyntheticGermanTranscript();
    final item = _audioItem();

    await _runFreshFlow(
      mockApi: mockApi,
      mockFileOps: mockFileOps,
      database: database,
      item: item,
      audio: fixture.audio,
      transcript: fixture.transcript,
      language: 'de',
      autoMergeShortSentences: false,
    );

    final srt = await database.audioItemDao.getTranscriptSrt(item.id);
    expect(srt, isNotNull);
    expect(
      RegExp('-->').allMatches(srt!).length,
      greaterThan(1),
      reason: '长串应被拆成多条字幕，而不是保留 1 条 9.3 秒字幕',
    );
    final savedSentences = await _savedSentencesFromSrt(database, item.id);
    expect(
      savedSentences.map((s) => s.text).join(' '),
      fixture.transcript.fullText,
    );

    final encodedWords = await database.audioItemDao.getWordTimestamps(item.id);
    expect(encodedWords, isNotNull);
    final savedWords = decodeWordTimestamps(encodedWords!);
    expect(savedWords, isNotNull);
    expect(savedWords!.length, fixture.transcript.words!.length);
    for (var i = 0; i < savedWords.length; i++) {
      final expected = fixture.transcript.words![i];
      expect(savedWords[i].word, expected.word);
      expect(savedWords[i].startTime, expected.startTime);
      expect(savedWords[i].endTime, expected.endTime);
    }
  });

  test('德语 merge=true：保持原样不拆分', () async {
    final fixture = _buildSyntheticGermanTranscript();
    final item = _audioItem(id: 'de-merge-true');

    await _runFreshFlow(
      mockApi: mockApi,
      mockFileOps: mockFileOps,
      database: database,
      item: item,
      audio: fixture.audio,
      transcript: fixture.transcript,
      language: 'de',
      autoMergeShortSentences: true,
    );

    final srt = await database.audioItemDao.getTranscriptSrt(item.id);
    expect(srt, isNotNull);
    expect(RegExp('-->').allMatches(srt!).length, 1);
    expect(srt, generateSrtContent(fixture.transcript.sentences));
  });

  test('其他语种：同样输入保持原样不拆分', () async {
    final fixture = _buildSyntheticGermanTranscript();
    final item = _audioItem(id: 'en-audio');

    await _runFreshFlow(
      mockApi: mockApi,
      mockFileOps: mockFileOps,
      database: database,
      item: item,
      audio: fixture.audio,
      transcript: fixture.transcript,
      language: 'en',
      autoMergeShortSentences: false,
    );

    final srt = await database.audioItemDao.getTranscriptSrt(item.id);
    expect(srt, isNotNull);
    expect(RegExp('-->').allMatches(srt!).length, 1);
    expect(srt, generateSrtContent(fixture.transcript.sentences));
  });

  test('上传前命中远端原始缓存（德语 merge=false 长串）：同样恢复句界且词时间不变、不上传', () async {
    final fixture = _buildSyntheticGermanTranscript();
    final item = _audioItem(id: 'de-prefetch-cache');
    final decoder = _FakePcmDecoder(fixture.audio);

    await _runPrefetchCacheHitFlow(
      mockApi: mockApi,
      mockFileOps: mockFileOps,
      database: database,
      item: item,
      audio: fixture.audio,
      transcript: fixture.transcript,
      language: 'de',
      autoMergeShortSentences: false,
      decoder: decoder,
    );

    await _expectSavedGermanSplitWithOriginalWords(
      database,
      item,
      fixture.transcript,
    );
    expect(decoder.calls, 1, reason: '句界恢复只解码一次');
    _verifyNoUploadUrlOrSubmit(mockApi);
  });

  test('提交命中云端缓存（德语 merge=false 长串）：同样恢复句界且词时间不变、不上传', () async {
    final fixture = _buildSyntheticGermanTranscript();
    final item = _audioItem(id: 'de-submit-cache');
    final decoder = _FakePcmDecoder(fixture.audio);

    await _runSubmitCacheHitFlow(
      mockApi: mockApi,
      mockFileOps: mockFileOps,
      database: database,
      item: item,
      audio: fixture.audio,
      transcript: fixture.transcript,
      language: 'de',
      autoMergeShortSentences: false,
      decoder: decoder,
    );

    await _expectSavedGermanSplitWithOriginalWords(
      database,
      item,
      fixture.transcript,
    );
    expect(decoder.calls, 1, reason: '句界恢复只解码一次');
    verify(
      () => mockApi.getUploadUrl(
        sha256: any(named: 'sha256'),
        mimeType: any(named: 'mimeType'),
        fileSize: any(named: 'fileSize'),
        accessToken: any(named: 'accessToken'),
      ),
    ).called(1);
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
        mergeSentences: any(named: 'mergeSentences'),
      ),
    ).called(1);
    verifyNever(
      () => mockApi.getJobStatus(any(), accessToken: any(named: 'accessToken')),
    );
    _verifyNoR2Upload(mockApi);
  });

  test('上传前命中缓存（德语 merge=true）：长串保持原样且不额外解码', () async {
    final fixture = _buildSyntheticGermanTranscript();
    final item = _audioItem(id: 'de-prefetch-merge-true');
    final decoder = _FakePcmDecoder(fixture.audio);

    await _runPrefetchCacheHitFlow(
      mockApi: mockApi,
      mockFileOps: mockFileOps,
      database: database,
      item: item,
      audio: fixture.audio,
      transcript: fixture.transcript,
      language: 'de',
      autoMergeShortSentences: true,
      decoder: decoder,
    );

    final srt = await database.audioItemDao.getTranscriptSrt(item.id);
    expect(srt, isNotNull);
    expect(RegExp('-->').allMatches(srt!).length, 1);
    expect(srt, generateSrtContent(fixture.transcript.sentences));
    expect(decoder.calls, 0);
    _verifyNoUploadUrlOrSubmit(mockApi);
  });

  test('正常缓存（多句德语）：原字幕不改且不额外解码或上传', () async {
    final fixture = _buildSyntheticGermanTranscript();
    final normal = _buildNormalGermanTranscript();
    final item = _audioItem(id: 'de-normal-cache');
    final decoder = _FakePcmDecoder(fixture.audio);

    await _runPrefetchCacheHitFlow(
      mockApi: mockApi,
      mockFileOps: mockFileOps,
      database: database,
      item: item,
      audio: fixture.audio,
      transcript: normal,
      language: 'de',
      autoMergeShortSentences: false,
      decoder: decoder,
    );

    final srt = await database.audioItemDao.getTranscriptSrt(item.id);
    expect(srt, isNotNull);
    expect(srt, generateSrtContent(normal.sentences));
    expect(decoder.calls, 0);
    _verifyNoUploadUrlOrSubmit(mockApi);
  });

  test('正常缓存（德语单条短句）：原字幕不改且不额外解码', () async {
    final fixture = _buildSyntheticGermanTranscript();
    final short = _buildNormalShortGermanTranscript();
    final item = _audioItem(id: 'de-short-cache');
    final decoder = _FakePcmDecoder(fixture.audio);

    await _runPrefetchCacheHitFlow(
      mockApi: mockApi,
      mockFileOps: mockFileOps,
      database: database,
      item: item,
      audio: fixture.audio,
      transcript: short,
      language: 'de',
      autoMergeShortSentences: false,
      decoder: decoder,
    );

    final srt = await database.audioItemDao.getTranscriptSrt(item.id);
    expect(srt, isNotNull);
    expect(srt, generateSrtContent(short.sentences));
    expect(decoder.calls, 0);
    _verifyNoUploadUrlOrSubmit(mockApi);
  });
}
