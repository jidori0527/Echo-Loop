/// 自定义 AI 模型列表拉取测试：响应解析、请求路径/鉴权头、错误映射。
library;

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:echo_loop/services/custom_ai_model_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.body, this.statusCode);

  final String body;
  final int statusCode;
  RequestOptions? lastOptions;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_StubAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://ignored.example'))
      ..httpClientAdapter = adapter;

void main() {
  group('parseModelIds', () {
    test('解析 OpenAI data 数组', () {
      expect(
        CustomAiModelCatalog.parseModelIds({
          'object': 'list',
          'data': [
            {'id': 'gpt-4o-mini', 'object': 'model'},
            {'id': 'deepseek-chat'},
          ],
        }),
        ['deepseek-chat', 'gpt-4o-mini'],
      );
    });

    test('兼容 models 数组与字符串数组', () {
      expect(
        CustomAiModelCatalog.parseModelIds({
          'models': ['b', 'a'],
        }),
        ['a', 'b'],
      );
      expect(CustomAiModelCatalog.parseModelIds(['z']), ['z']);
    });

    test('去重并过滤空白 id', () {
      expect(
        CustomAiModelCatalog.parseModelIds({
          'data': [
            {'id': 'm1'},
            {'id': ' m1 '},
            {'id': '  '},
            {'name': 'm2'},
          ],
        }),
        ['m1', 'm2'],
      );
    });

    test('非列表响应抛 FormatException', () {
      expect(
        () => CustomAiModelCatalog.parseModelIds({'unexpected': true}),
        throwsFormatException,
      );
    });
  });

  group('fetch', () {
    test('请求 {base}/models 并带 Bearer key', () async {
      final adapter = _StubAdapter(
        '{"data":[{"id":"m2"},{"id":"m1"}]}',
        200,
      );
      final models = await CustomAiModelCatalog.fetch(
        baseUrl: 'https://api.example.com/v1/',
        apiKey: ' sk-1 ',
        dio: _dio(adapter),
      );

      expect(models, ['m1', 'm2']);
      expect(adapter.lastOptions!.uri.toString(), 'https://api.example.com/v1/models');
      expect(adapter.lastOptions!.headers['Authorization'], 'Bearer sk-1');
    });

    test('API key 为空时不带 Authorization', () async {
      final adapter = _StubAdapter('{"data":[]}', 200);
      await CustomAiModelCatalog.fetch(
        baseUrl: 'https://api.example.com',
        apiKey: '',
        dio: _dio(adapter),
      );
      expect(adapter.lastOptions!.headers.containsKey('Authorization'), isFalse);
    });

    test('HTTP 401 抛出带状态码的异常', () async {
      final adapter = _StubAdapter('{"error":{"message":"bad key"}}', 401);
      await expectLater(
        CustomAiModelCatalog.fetch(
          baseUrl: 'https://api.example.com',
          apiKey: 'sk-bad',
          dio: _dio(adapter),
        ),
        throwsA(
          isA<CustomAiModelFetchException>()
              .having((error) => error.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('Base URL 为空时报错', () async {
      await expectLater(
        CustomAiModelCatalog.fetch(baseUrl: '  ', apiKey: 'sk-x'),
        throwsA(isA<CustomAiModelFetchException>()),
      );
    });
  });
}
