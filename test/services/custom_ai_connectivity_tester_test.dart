/// 自定义 AI 连通性测试与运行期模型回报测试。
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:echo_loop/services/custom_ai_connectivity_tester.dart';
import 'package:echo_loop/services/custom_ai_config.dart';
import 'package:echo_loop/services/custom_ai_runtime.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Object body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

Dio _dio(_StubAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://gateway.example'));
  dio.httpClientAdapter = adapter;
  return dio;
}

void main() {
  tearDown(() {
    CustomAiConfigStore.debugSetCurrent(null);
    CustomAiRuntimeStore.debugReset();
  });

  group('CustomAiRuntimeStore', () {
    test('从响应头读取配置模型与实际返回模型（大小写与 List 值兼容）', () {
      CustomAiRuntimeStore.recordFromHeaders({
        'X-AI-Configured-Model': ['deepseek-chat'],
        'X-AI-Actual-Model': ['deepseek-v3.2'],
        'X-AI-Provider': ['custom'],
        'X-AI-Cache': ['hit'],
      });
      final info = CustomAiRuntimeStore.last!;
      expect(info.configuredModel, 'deepseek-chat');
      expect(info.actualModel, 'deepseek-v3.2');
      expect(info.provider, 'custom');
      expect(info.cacheHit, isTrue);
    });

    test('从 NDJSON meta 帧读取并保留 baseUrl', () {
      CustomAiRuntimeStore.recordFromMeta({
        'ai': {
          'configuredModel': 'model-x',
          'actualModel': 'model-y',
          'provider': 'custom',
          'cacheHit': false,
          'baseUrl': 'https://api.example.com/v1',
        },
      });
      final info = CustomAiRuntimeStore.last!;
      expect(info.configuredModel, 'model-x');
      expect(info.actualModel, 'model-y');
      expect(info.baseUrl, 'https://api.example.com/v1');
    });

    test('同一配置的缓存命中不抹掉上次实际模型', () {
      CustomAiRuntimeStore.record(
        configuredModel: 'model-x',
        actualModel: 'model-y',
        provider: 'custom',
        baseUrl: 'https://api.example.com/v1',
      );
      CustomAiRuntimeStore.record(
        configuredModel: 'model-x',
        provider: 'custom',
        cacheHit: true,
        baseUrl: 'https://api.example.com/v1',
      );
      final info = CustomAiRuntimeStore.last!;
      expect(info.actualModel, 'model-y');
      expect(info.cacheHit, isTrue);
    });

    test('infoForConfig 在当前配置切换或使用默认模型时返回 null', () {
      CustomAiRuntimeStore.record(
        configuredModel: 'model-x',
        actualModel: 'model-y',
        provider: 'custom',
        baseUrl: 'https://api.example.com/v1',
      );
      const matching = CustomAiConfig(
        baseUrl: 'https://api.example.com/v1',
        apiKey: 'k',
        model: 'model-x',
      );
      const otherModel = CustomAiConfig(
        baseUrl: 'https://api.example.com/v1',
        apiKey: 'k',
        model: 'other',
      );
      const otherBase = CustomAiConfig(
        baseUrl: 'https://other.example.com/v1',
        apiKey: 'k',
        model: 'model-x',
      );
      expect(
        CustomAiRuntimeStore.infoForConfig(matching)?.actualModel,
        'model-y',
      );
      expect(CustomAiRuntimeStore.infoForConfig(otherModel), isNull);
      expect(CustomAiRuntimeStore.infoForConfig(otherBase), isNull);
      expect(CustomAiRuntimeStore.infoForConfig(null), isNull);

      CustomAiRuntimeStore.record(
        configuredModel: 'deepseek-v4.1-flash',
        actualModel: 'deepseek-v4.1-flash',
        provider: 'default',
      );
      expect(
        CustomAiRuntimeStore.infoForConfig(null)?.configuredModel,
        'deepseek-v4.1-flash',
      );
      expect(CustomAiRuntimeStore.infoForConfig(matching), isNull);
    });
  });

  group('CustomAiConnectivityTester', () {
    test('成功时返回配置模型与实际模型并写入运行期回报', () async {
      final adapter = _StubAdapter(
        (options) => _json(200, {
          'ok': true,
          'configuredModel': 'deepseek-chat',
          'actualModel': 'deepseek-v3.2',
          'provider': 'custom',
          'latencyMs': 321,
        }),
      );
      final result = await CustomAiConnectivityTester.test(
        baseUrl: ' https://api.deepseek.com/ ',
        apiKey: ' sk-test ',
        model: ' deepseek-chat ',
        dio: _dio(adapter),
      );

      expect(result.configuredModel, 'deepseek-chat');
      expect(result.actualModel, 'deepseek-v3.2');
      expect(result.actualDiffers, isTrue);
      expect(result.latencyMs, 321);
      expect(adapter.requests, hasLength(1));
      final options = adapter.requests.single;
      expect(options.path, CustomAiConnectivityTester.endpointPath);
      expect(
        options.headers[kCustomAiBaseUrlHeader],
        'https://api.deepseek.com',
      );
      expect(options.headers[kCustomAiApiKeyHeader], 'sk-test');
      expect(options.headers[kCustomAiModelHeader], 'deepseek-chat');
      expect(CustomAiRuntimeStore.last?.actualModel, 'deepseek-v3.2');
      expect(CustomAiRuntimeStore.last?.baseUrl, 'https://api.deepseek.com');
    });

    test('端点未返回模型名时 actualModel 为 null', () async {
      final adapter = _StubAdapter(
        (options) => _json(200, {
          'ok': true,
          'configuredModel': 'deepseek-chat',
          'provider': 'custom',
          'latencyMs': 88,
        }),
      );
      final result = await CustomAiConnectivityTester.test(
        baseUrl: 'https://api.deepseek.com',
        apiKey: 'sk-test',
        model: 'deepseek-chat',
        dio: _dio(adapter),
      );
      expect(result.actualModel, isNull);
      expect(result.actualDiffers, isFalse);
      expect(CustomAiRuntimeStore.last?.actualModel, isNull);
    });

    test('网关明确拒绝时抛出带 code 的清晰错误', () async {
      final adapter = _StubAdapter(
        (options) => _json(502, {
          'error': '自定义 AI 鉴权失败：HTTP 401，请检查 API Key',
          'code': 'custom_ai_upstream_auth',
          'detail': 'Invalid API key',
        }),
      );
      await expectLater(
        CustomAiConnectivityTester.test(
          baseUrl: 'https://api.deepseek.com',
          apiKey: 'sk-bad',
          model: 'deepseek-chat',
          dio: _dio(adapter),
        ),
        throwsA(
          isA<CustomAiConnectivityException>()
              .having((e) => e.code, 'code', 'custom_ai_upstream_auth')
              .having((e) => e.statusCode, 'statusCode', 502)
              .having((e) => e.message, 'message', contains('HTTP 401')),
        ),
      );
      expect(CustomAiRuntimeStore.last, isNull);
    });

    test('配置不完整时本地直接报错，不发起请求', () async {
      final adapter = _StubAdapter((options) => _json(200, const {}));
      await expectLater(
        CustomAiConnectivityTester.test(
          baseUrl: '   ',
          apiKey: 'sk-test',
          model: 'm',
          dio: _dio(adapter),
        ),
        throwsA(
          isA<CustomAiConnectivityException>().having(
            (e) => e.message,
            'message',
            '请先填写 Base URL',
          ),
        ),
      );
      await expectLater(
        CustomAiConnectivityTester.test(
          baseUrl: 'https://api.deepseek.com',
          apiKey: 'sk-test',
          model: '  ',
          dio: _dio(adapter),
        ),
        throwsA(
          isA<CustomAiConnectivityException>().having(
            (e) => e.message,
            'message',
            '请先填写模型名称',
          ),
        ),
      );
      expect(adapter.requests, isEmpty);
    });

    test('网络异常映射为可读错误', () async {
      final adapter = _StubAdapter((options) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: 'connection refused',
        );
      });
      await expectLater(
        CustomAiConnectivityTester.test(
          baseUrl: 'https://api.deepseek.com',
          apiKey: 'sk-test',
          model: 'm',
          dio: _dio(adapter),
        ),
        throwsA(
          isA<CustomAiConnectivityException>().having(
            (e) => e.message,
            'message',
            contains('无法连接自建网关'),
          ),
        ),
      );
    });

    test('200 但 ok=false 或格式错误时明确失败', () async {
      final adapter = _StubAdapter(
        (options) => _json(200, {
          'ok': false,
          'code': 'custom_ai_upstream_empty_response',
          'error': '自定义 AI 返回空响应',
        }),
      );
      await expectLater(
        CustomAiConnectivityTester.test(
          baseUrl: 'https://api.deepseek.com',
          apiKey: 'sk-test',
          model: 'm',
          dio: _dio(adapter),
        ),
        throwsA(
          isA<CustomAiConnectivityException>()
              .having(
                (e) => e.code,
                'code',
                'custom_ai_upstream_empty_response',
              )
              .having((e) => e.message, 'message', '自定义 AI 返回空响应'),
        ),
      );
    });
  });
}
