import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:echo_loop/config/regional_service_endpoints.dart';
import 'package:echo_loop/services/pronunciation/word_audio_identity.dart';
import 'package:echo_loop/services/pronunciation/speak_word_api_client.dart';
import 'package:echo_loop/services/pronunciation/word_audio_repository.dart';
import 'package:echo_loop/services/reliable_http_downloader.dart';
import 'package:echo_loop/services/runtime_endpoint_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const _audioBytes = <int>[0xFF, 0xFB, 0x90, 0x64, 0, 0, 0, 0, 0, 0, 0, 0];
const _audioBytes2 = <int>[0xFF, 0xFB, 0x90, 0x64, 1, 1, 1, 1, 1, 1, 1, 1];

const _cdn = 'https://cdn.example.test';
const _hello = 'Hello';

/// 可编排结果的假下载器：成功时写入字节，失败时抛出指定异常。
class _FakeDownloader implements ReliableHttpDownloader {
  final requestedUris = <Uri>[];
  Object? failure;
  Completer<void>? gate;

  @override
  Future<ReliableDownloadResult> download({
    required Uri uri,
    required String savePath,
    Map<String, String> headers = const <String, String>{},
    int? expectedSize,
    String? identityKey,
    bool allowResume = true,
    CancelToken? cancelToken,
    void Function(int receivedBytes, int? totalBytes)? onProgress,
  }) async {
    requestedUris.add(uri);
    await gate?.future;
    final error = failure;
    if (error != null) throw error;
    final file = File(savePath)..createSync(recursive: true);
    file.writeAsBytesSync(_audioBytes);
    return ReliableDownloadResult(
      savePath: savePath,
      bytesWritten: 3,
      resumed: false,
    );
  }
}

void main() {
  late Directory tempDir;
  late _FakeDownloader downloader;
  late WordAudioRepository repository;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('word_audio_repository_');
    downloader = _FakeDownloader();
    final router = RuntimeEndpointRouter(
      endpoints: const RegionalServiceEndpoints(
        globalApiBaseUrl: '',
        chinaApiBaseUrl: '',
        globalStaticCdnBaseUrl: _cdn,
        chinaStaticCdnBaseUrl: '',
      ),
    )..updateFromUserRegion(isChinaUser: false);
    repository = WordAudioRepository(
      downloader: downloader,
      resolveCacheDir: () async => tempDir,
      endpointRouter: router,
    );
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  test('speak-word 允许 1–5 个词，不接受 6 词或超长文本', () {
    expect(WordAudioRepository.supportsSpeakWordText('timid'), isTrue);
    expect(
      WordAudioRepository.supportsSpeakWordText('certain children are timid'),
      isTrue,
    );
    expect(
      WordAudioRepository.supportsSpeakWordText('one two three four five'),
      isTrue,
    );
    expect(
      WordAudioRepository.supportsSpeakWordText('one two three four five six'),
      isFalse,
    );
    expect(WordAudioRepository.supportsSpeakWordText('a' * 101), isFalse);
    expect(
      WordAudioRepository.supportsSpeakWordText('hello${' ' * 100}'),
      isFalse,
    );
  });

  String cachePathFor(String word) =>
      p.join(tempDir.path, 'word_audio', 'de-DE', wordAudioFileName(word)!);

  test('缓存未命中时从 CDN 下载并落盘，之后直接命中缓存', () async {
    final first = await repository.resolve(_hello);
    final second = await repository.resolve(_hello);

    expect(first, cachePathFor(_hello));
    expect(second, first);
    expect(File(first!).readAsBytesSync(), _audioBytes);
    expect(downloader.requestedUris, hasLength(1));
    expect(
      downloader.requestedUris.single.toString(),
      '$_cdn/words/de-DE/${wordAudioFileName(_hello)}',
    );
  });

  test('已存在非空缓存文件时不发起网络请求', () async {
    final path = cachePathFor(_hello);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(_audioBytes);

    expect(await repository.resolve(_hello), path);
    expect(downloader.requestedUris, isEmpty);
  });

  test('0 字节缓存文件视为损坏，删除后重新下载', () async {
    final path = cachePathFor(_hello);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync([]);

    expect(await repository.resolve(_hello), path);
    expect(downloader.requestedUris, hasLength(1));
    expect(File(path).readAsBytesSync(), _audioBytes);
  });

  test('CDN 返回 404 时返回 null，且本进程内不再重复请求同一个词', () async {
    downloader.failure = const ReliableDownloadException(
      'not found',
      kind: ReliableDownloadFailure.httpStatus,
      statusCode: 404,
    );

    expect(await repository.resolve(_hello), isNull);
    expect(await repository.resolve(_hello), isNull);
    expect(downloader.requestedUris, hasLength(1));
  });

  test('网络错误返回 null，且不做负缓存，下次仍会重试', () async {
    downloader.failure = const ReliableDownloadException(
      'offline',
      kind: ReliableDownloadFailure.network,
    );
    expect(await repository.resolve(_hello), isNull);

    downloader.failure = null;
    expect(await repository.resolve(_hello), cachePathFor(_hello));
    expect(downloader.requestedUris, hasLength(2));
  });

  test('同一个词的并发请求共享同一次下载', () async {
    downloader.gate = Completer<void>();

    final pending = Future.wait([
      repository.resolve(_hello),
      repository.resolve(_hello),
    ]);
    downloader.gate!.complete();
    final results = await pending;

    expect(results, [cachePathFor(_hello), cachePathFor(_hello)]);
    expect(downloader.requestedUris, hasLength(1));
  });

  test('清理旧 M4A 与 speak-word MP3 缓存并重置 CDN 404 记录', () async {
    downloader.failure = const ReliableDownloadException(
      'not found',
      kind: ReliableDownloadFailure.httpStatus,
      statusCode: 404,
    );
    expect(await repository.resolve(_hello), isNull);
    expect(downloader.requestedUris, hasLength(1));

    final m4aPath = cachePathFor(_hello);
    File(m4aPath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(_audioBytes);
    final mp3Path = p.join(tempDir.path, 'speak_word', 'en-US', 'cached.mp3');
    File(mp3Path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(_audioBytes2);

    expect(await repository.clearLocalCache(), _audioBytes.length * 2);
    expect(File(m4aPath).existsSync(), isFalse);
    expect(File(mp3Path).existsSync(), isFalse);

    downloader.failure = null;
    expect(await repository.resolve(_hello), m4aPath);
    expect(downloader.requestedUris, hasLength(2));
  });

  test('不合规的输入直接返回 null，不发起请求', () async {
    expect(await repository.resolve('two words'), isNull);
    expect(await repository.resolve('a1'), isNull);
    expect(downloader.requestedUris, isEmpty);
  });

  test('API 返回音频字节时立即写入本地缓存，后续直接读取本地文件', () async {
    var apiCalls = 0;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            apiCalls++;
            expect(options.data, {'text': 'hello', 'locale': 'en-US'});
            handler.resolve(
              Response(
                requestOptions: options,
                data: {'audioBase64': '//uQZAAAAAAAAAAA', 'locale': 'en-US'},
              ),
            );
          },
        ),
      );
    downloader.failure = const ReliableDownloadException(
      'not found',
      kind: ReliableDownloadFailure.httpStatus,
      statusCode: 404,
    );
    repository = WordAudioRepository(
      downloader: downloader,
      resolveCacheDir: () async => tempDir,
      endpointRouter: RuntimeEndpointRouter(
        endpoints: const RegionalServiceEndpoints(
          globalApiBaseUrl: '',
          chinaApiBaseUrl: '',
          globalStaticCdnBaseUrl: _cdn,
          chinaStaticCdnBaseUrl: '',
        ),
      )..updateFromUserRegion(isChinaUser: false),
      speakWordApi: SpeakWordApiClient(dio),
    );

    final first = await repository.resolveWithSpeakWordApi(
      _hello,
      locale: 'en-US',
    );
    final second = await repository.resolveWithSpeakWordApi(
      _hello,
      locale: 'en-US',
    );

    expect(first, isNotNull);
    expect(second, first);
    expect(File(first!).readAsBytesSync(), _audioBytes);
    expect(apiCalls, 1);
  });

  test('德语非默认音色：跳过共享 CDN，按音色分目录缓存并向 API 传 voice', () async {
    final payloads = <Object?>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            payloads.add(options.data);
            handler.resolve(
              Response(
                requestOptions: options,
                data: {'audioBase64': '//uQZAAAAAAAAAAA', 'locale': 'de-DE'},
              ),
            );
          },
        ),
      );
    repository = WordAudioRepository(
      downloader: downloader,
      resolveCacheDir: () async => tempDir,
      endpointRouter: RuntimeEndpointRouter(
        endpoints: const RegionalServiceEndpoints(
          globalApiBaseUrl: '',
          chinaApiBaseUrl: '',
          globalStaticCdnBaseUrl: _cdn,
          chinaStaticCdnBaseUrl: '',
        ),
      )..updateFromUserRegion(isChinaUser: false),
      speakWordApi: SpeakWordApiClient(dio),
    );

    final path = await repository.resolveWithSpeakWordApi(
      'Hallo',
      locale: 'de-DE',
      voice: 'de2',
    );

    expect(path, isNotNull);
    expect(downloader.requestedUris, isEmpty);
    expect(payloads, [
      {'text': 'hallo', 'locale': 'de-DE', 'voice': 'de2'},
    ]);
    expect(path, contains(p.join('de-DE', 'voice_de2')));
  });
}