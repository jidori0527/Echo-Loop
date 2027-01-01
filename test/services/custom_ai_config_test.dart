/// 自定义 AI 配置测试：URL 归一化、配置模型、AI 请求头注入。
library;

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:echo_loop/services/custom_ai_config.dart';
import 'package:echo_loop/utils/text_normalize.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<Map<String, dynamic>> headers = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    headers.add(Map<String, dynamic>.from(options.headers));
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dioWithInterceptor(_RecordingAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://gateway.example'));
  dio.httpClientAdapter = adapter;
  dio.interceptors.add(CustomAiHeadersInterceptor());
  return dio;
}

void main() {
  tearDown(() => CustomAiConfigStore.debugSetCurrent(null));

  group('normalizeCustomAiBaseUrl', () {
    test('去掉首尾空白与尾部斜杠', () {
      expect(
        normalizeCustomAiBaseUrl('  https://api.deepseek.com/  '),
        'https://api.deepseek.com',
      );
    });

    test('保留 /v1 路径', () {
      expect(
        normalizeCustomAiBaseUrl('https://api.openai.com/v1/'),
        'https://api.openai.com/v1',
      );
    });

    test('粘贴完整 chat/completions 地址时截断到根路径', () {
      expect(
        normalizeCustomAiBaseUrl(
          'https://api.deepseek.com/v1/chat/completions',
        ),
        'https://api.deepseek.com/v1',
      );
    });
  });

  group('CustomAiConfig', () {
    test('模型为空时未完成', () {
      expect(
        const CustomAiConfig(
          baseUrl: 'https://api.deepseek.com',
          apiKey: 'sk-x',
          model: '  ',
        ).isComplete,
        isFalse,
      );
    });

    test('Base URL 与模型都有时算完成', () {
      expect(
        const CustomAiConfig(
          baseUrl: 'https://api.deepseek.com',
          apiKey: 'sk-x',
          model: 'deepseek-chat',
        ).isComplete,
        isTrue,
      );
    });

    test('JSON 往返并规范化', () {
      const original = CustomAiConfig(
        baseUrl: 'https://api.deepseek.com/',
        apiKey: 'sk-x',
        model: ' deepseek-chat ',
      );
      final parsed = CustomAiConfig.fromJsonString(
        '{"baseUrl":"https://api.deepseek.com/","apiKey":"sk-x","model":" deepseek-chat "}',
      );
      expect(parsed, original.normalizedConfig);
      expect(parsed!.model, 'deepseek-chat');
      expect(parsed.baseUrl, 'https://api.deepseek.com');
    });
  });

  group('CustomAiHeadersInterceptor', () {
    test('仅在 AI 路径上附带自定义模型头', () async {
      CustomAiConfigStore.debugSetCurrent(
        const CustomAiConfig(
          baseUrl: 'https://api.deepseek.com/',
          apiKey: 'sk-test',
          model: 'deepseek-chat',
        ),
      );
      final adapter = _RecordingAdapter();
      final dio = _dioWithInterceptor(adapter);

      await dio.post<Object?>('/api/v1/stream/translate', data: {'text': 'x'});
      expect(
        adapter.headers.last[kCustomAiBaseUrlHeader],
        'https://api.deepseek.com',
      );
      expect(adapter.headers.last[kCustomAiApiKeyHeader], 'sk-test');
      expect(adapter.headers.last[kCustomAiModelHeader], 'deepseek-chat');

      await dio.post<Object?>('/api/v1/evaluate-review-basic');
      expect(adapter.headers.last.containsKey(kCustomAiApiKeyHeader), isFalse);
      expect(adapter.headers.last.containsKey(kCustomAiBaseUrlHeader), isFalse);
      expect(adapter.headers.last.containsKey(kCustomAiModelHeader), isFalse);

      await dio.get<Object?>('/api/v1/me');
      expect(adapter.headers.last.containsKey(kCustomAiApiKeyHeader), isFalse);
    });

    test('只向 AI 路径发送密钥：ASR、TTS 与其它请求一律不带', () async {
      CustomAiConfigStore.debugSetCurrent(
        const CustomAiConfig(
          baseUrl: 'https://api.deepseek.com',
          apiKey: 'sk-secret',
          model: 'deepseek-chat',
        ),
      );
      final adapter = _RecordingAdapter();
      final dio = _dioWithInterceptor(adapter);

      const nonAiPaths = [
        '/api/v1/evaluate-listen-repeat',
        '/api/v1/evaluate-review-basic',
        '/api/v1/evaluate-review-basic-transcript',
        '/api/v1/evaluate-review/realtime-session',
        '/api/v1/evaluate-listen-repeat/realtime-session',
        '/api/v1/speak-word',
        '/api/v1/speak-sentence',
        '/v1/audio/speech',
        '/api/v2/speech/transcribe',
        '/api/v2/user-audio/submit-transcription',
        '/api/entitlements',
        '/api/v1/me',
      ];
      for (final path in nonAiPaths) {
        await dio.post<Object?>(path, data: {});
        expect(
          adapter.headers.last.containsKey(kCustomAiApiKeyHeader),
          isFalse,
          reason: '$path 不得携带用户 API Key',
        );
        expect(
          adapter.headers.last.containsKey(kCustomAiBaseUrlHeader),
          isFalse,
          reason: '$path 不得携带自定义 Base URL',
        );
        expect(
          adapter.headers.last.containsKey(kCustomAiModelHeader),
          isFalse,
          reason: '$path 不得携带自定义模型',
        );
      }

      const aiPaths = [
        '/api/v1/stream/translate',
        '/api/v1/stream/analyze',
        '/api/v1/stream/sense-groups',
        '/api/v1/stream/chat/sentence',
        '/api/v1/stream/lookup-word',
        '/api/v1/stream/lookup-phrase',
        '/api/v1/stream/evaluate-review-transcript',
        '/api/v1/stream/connectivity-test',
        '/api/v1/dictionary/de_zh?word=Hund',
      ];
      for (final path in aiPaths) {
        await dio.post<Object?>(path, data: {});
        expect(
          adapter.headers.last[kCustomAiApiKeyHeader],
          'sk-secret',
          reason: '$path 应携带自定义密钥',
        );
        expect(adapter.headers.last[kCustomAiModelHeader], 'deepseek-chat');
      }
    });

    test('已显式带自定义头时不覆盖调用方选择', () async {
      CustomAiConfigStore.debugSetCurrent(
        const CustomAiConfig(
          baseUrl: 'https://saved.example.com',
          apiKey: 'sk-saved',
          model: 'saved-model',
        ),
      );
      final adapter = _RecordingAdapter();
      final dio = _dioWithInterceptor(adapter);

      await dio.post<Object?>(
        '/api/v1/stream/connectivity-test',
        data: {},
        options: Options(
          headers: {
            kCustomAiBaseUrlHeader: 'https://test.example.com',
            kCustomAiApiKeyHeader: 'sk-test',
            kCustomAiModelHeader: 'test-model',
          },
        ),
      );
      expect(
        adapter.headers.last[kCustomAiBaseUrlHeader],
        'https://test.example.com',
      );
      expect(adapter.headers.last[kCustomAiApiKeyHeader], 'sk-test');
      expect(adapter.headers.last[kCustomAiModelHeader], 'test-model');
    });

    test('isAiRequestPath 精确匹配前缀，不误伤 evaluate-* 与 realtime', () {
      expect(
        CustomAiHeadersInterceptor.isAiRequestPath('/api/v1/stream/translate'),
        isTrue,
      );
      expect(
        CustomAiHeadersInterceptor.isAiRequestPath(
          '/api/v1/dictionary/de_zh?word=Hund',
        ),
        isTrue,
      );
      expect(
        CustomAiHeadersInterceptor.isAiRequestPath(
          '/api/v1/evaluate-review-basic',
        ),
        isFalse,
      );
      expect(
        CustomAiHeadersInterceptor.isAiRequestPath(
          '/api/v1/evaluate-listen-repeat',
        ),
        isFalse,
      );
      expect(
        CustomAiHeadersInterceptor.isAiRequestPath(
          '/api/v1/stream/../evaluate-review-basic',
        ),
        isFalse,
      );
    });

    test('未配置时不附带自定义模型头', () async {
      final adapter = _RecordingAdapter();
      final dio = _dioWithInterceptor(adapter);

      await dio.post<Object?>('/api/v1/stream/translate', data: {'text': 'x'});
      expect(adapter.headers.last.containsKey(kCustomAiApiKeyHeader), isFalse);
    });
  });

  group('customAiCacheTag', () {
    test('默认模型返回空串，不改写既有缓存键', () {
      CustomAiConfigStore.debugSetCurrent(null);
      expect(customAiCacheTag(), '');
      expect(withAiModelTag('abc', customAiCacheTag()), 'abc');
    });

    test('同 baseUrl+model 指纹稳定，换 apiKey 不变，换模型即变', () {
      const a = CustomAiConfig(
        baseUrl: 'https://api.deepseek.com',
        apiKey: 'k1',
        model: 'deepseek-chat',
      );
      const b = CustomAiConfig(
        baseUrl: 'https://api.deepseek.com',
        apiKey: 'k2',
        model: 'deepseek-chat',
      );
      const c = CustomAiConfig(
        baseUrl: 'https://api.deepseek.com',
        apiKey: 'k1',
        model: 'deepseek-reasoner',
      );
      expect(customAiCacheTag(a), startsWith('ai-'));
      expect(customAiCacheTag(a), customAiCacheTag(b));
      expect(customAiCacheTag(a), isNot(customAiCacheTag(c)));
      expect(
        withAiModelTag('abc', customAiCacheTag(a)),
        isNot(withAiModelTag('abc', customAiCacheTag(c))),
      );
    });

    test('缺 model 的配置视为未启用', () {
      const incomplete = CustomAiConfig(
        baseUrl: 'https://api.deepseek.com',
        apiKey: 'k1',
        model: ' ',
      );
      expect(customAiCacheTag(incomplete), '');
    });
  });
}
