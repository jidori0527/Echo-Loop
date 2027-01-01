import 'dart:ui' show Locale;
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:echo_loop/config/regional_service_endpoints.dart';
import 'package:echo_loop/features/remote_config/remote_config.dart';
import 'package:echo_loop/features/remote_config/study_tab_banner.dart';
import 'package:echo_loop/features/remote_config/remote_config_providers.dart';
import 'package:echo_loop/features/remote_config/remote_config_service.dart';
import 'package:echo_loop/features/remote_config/remote_config_store.dart';
import 'package:echo_loop/features/user_region/user_region_bootstrapper.dart';
import 'package:echo_loop/features/user_region/user_region_providers.dart';
import 'package:echo_loop/services/backend_dio.dart';
import 'package:echo_loop/services/runtime_endpoint_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/mock_providers.dart';

class _MockDio extends Mock implements Dio {}

class _QueuedResponse {
  const _QueuedResponse({this.statusCode = 200, this.body, this.errorType});

  final int statusCode;
  final Object? body;
  final DioExceptionType? errorType;
}

class _QueueAdapter implements HttpClientAdapter {
  _QueueAdapter(this._responses);

  final List<_QueuedResponse> _responses;
  final requestUris = <Uri>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestUris.add(options.uri);
    final response = _responses.removeAt(0);
    final errorType = response.errorType;
    if (errorType != null) {
      throw DioException(
        requestOptions: options,
        type: errorType,
        error: StateError('simulated transport failure'),
      );
    }
    return ResponseBody.fromString(
      jsonEncode(response.body),
      response.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _CancellationAdapter implements HttpClientAdapter {
  final cancelled = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final cancellation = cancelFuture;
    if (cancellation == null) {
      throw StateError('expected a cancellable request');
    }
    await cancellation;
    cancelled.complete();
    throw DioException(requestOptions: options, type: DioExceptionType.cancel);
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> _remoteConfigBody(String countryCode) => {
  'version': RemoteConfig.currentVersion,
  'ttlSeconds': 120,
  'context': {'countryCode': countryCode},
  'features': RemoteConfigFeatures.defaults.toJson(),
};

RemoteConfig _config(String countryCode) => RemoteConfig(
  version: RemoteConfig.currentVersion,
  ttlSeconds: 120,
  context: RemoteConfigContext(countryCode: countryCode),
  features: RemoteConfigFeatures.defaults,
);

void main() {
  test('学习页横幅保留相对路径、缺省和下线语义', () {
    expect(RemoteConfig.fromJson({'version': 1}).studyTabBanners, isEmpty);
    expect(
      RemoteConfig.fromJson({'studyTabBanners': []}).toJson(),
      containsPair('studyTabBanners', []),
    );
    Map<String, Object?> payload(String path) => {
      'studyTabBanners': [
        {
          'id': 'promo-1',
          'forceShow': true,
          'translations': {
            'zh-CN': {'title': '指南', 'path': '/zh-CN/guide'},
            'zh-TW': {'title': '指南', 'path': '/zh-TW/guide'},
            'en': {'title': 'Guide', 'path': path},
          },
        },
      ],
    };
    final active = RemoteConfig.fromJson(
      payload('/en/guide?source=study#join'),
    );
    expect(
      RemoteConfig.fromJson(active.toJson()).studyTabBanners.single.en.path,
      '/en/guide?source=study#join',
    );
    final banner = active.studyTabBanners.single;
    expect(
      banner
          .translationFor(const Locale('zh', 'CN'), const Locale('zh', 'TW'))
          .title,
      '指南',
    );
    expect(
      banner
          .translationFor(const Locale('zh', 'CN'), const Locale('zh', 'CN'))
          .title,
      '指南',
    );
    expect(
      banner.translationFor(const Locale('en'), const Locale('zh', 'TW')).title,
      'Guide',
    );
    for (final path in ['//external.example', '/https://external.example']) {
      final invalid = RemoteConfig.fromJson(payload(path));
      expect(invalid.studyTabBanners, isEmpty);
    }
  });

  test('带站内动作的旧横幅被忽略，无法从缓存恢复', () {
    RemoteConfig parse(String? action) => RemoteConfig.fromJson({
      'studyTabBanners': [
        {
          'id': 'offer',
          'action': ?action,
          'translations': {
            for (final locale in ['zh-CN', 'zh-TW', 'en'])
              locale: {'title': 'Offer'},
          },
        },
      ],
    });
    final restored = RemoteConfig.fromJson(parse('open_paywall').toJson());
    expect(restored.studyTabBanners, isEmpty);
    expect(parse('unknown').studyTabBanners, isEmpty);
    expect(parse(null).studyTabBanners, isEmpty);
  });

  Response<Object?> response(Object? data) => Response<Object?>(
    requestOptions: RequestOptions(path: '/api/v1/client/config'),
    statusCode: 200,
    data: data,
  );

  group('RemoteConfig', () {
    test('解析 V1 schema 并读取 AI 聊天助手开关，忽略已移除的功能开关', () {
      final config = RemoteConfig.fromJson({
        'version': 1,
        'ttlSeconds': 600,
        'context': {
          'countryCode': 'CN',
          'platform': 'ios',
          'channel': 'app_store',
        },
        'features': {
          'aiChatAssistant': {'enabled': false, 'ignored': 'x'},
          // 已移除功能的旧开关：后端仍可能下发，客户端忽略。
          'cloudDriveImport': {'enabled': true},
          'showStoreWebCheckoutFallback': {'enabled': true},
          'inAppReview': {'enabled': true},
          'userSync': {'enabled': true},
          'levelAssessment': {'enabled': true},
        },
        'limits': {
          'transcription': {
            'maxDurationSeconds': 3600,
            'maxUploadBytes': 104857600,
          },
        },
        'ignoredRoot': true,
      });

      expect(config.version, 1);
      expect(config.ttlSeconds, 600);
      expect(config.context.countryCode, 'CN');
      expect(config.isEnabled(RemoteFeature.aiChatAssistant), isFalse);
      expect(
        RemoteConfig.fromJson(config.toJson())
            .isEnabled(RemoteFeature.aiChatAssistant),
        isFalse,
      );
      // 默认开启 AI 聊天助手，未声明时使用默认值。
      expect(
        RemoteConfig.defaults.isEnabled(RemoteFeature.aiChatAssistant),
        isTrue,
      );
      expect(
        RemoteConfig.fromJson({
          'version': 1,
          'features': {'aiChatAssistant': {'enabled': 'yes'}},
        }).isEnabled(RemoteFeature.aiChatAssistant),
        isTrue,
      );
      // 序列化不再输出已移除的功能开关。
      final featuresJson = config.toJson()['features']! as Map<String, Object?>;
      expect(featuresJson.keys, ['aiChatAssistant']);
      expect(config.transcriptionLimits.maxDurationSeconds, 3600);
      expect(config.transcriptionLimits.maxUploadBytes, 104857600);
    });

    test('countryCode 缺失、无效或 unknown 时保留为未知', () {
      expect(RemoteConfig.fromJson({}).context.countryCode, isNull);

      final contexts = <Map<String, Object?>>[
        {},
        {'countryCode': null},
        {'countryCode': 123},
        {'countryCode': ''},
        {'countryCode': '  '},
        {'countryCode': 'unknown'},
        {'countryCode': 'UNKNOWN'},
      ];

      for (final context in contexts) {
        final config = RemoteConfig.fromJson({'context': context});
        expect(config.context.countryCode, isNull, reason: '$context');
      }

      final validCountry = RemoteConfig.fromJson({
        'context': {'countryCode': ' CN '},
      });
      expect(validCountry.context.countryCode, 'CN');
    });

    test('缺字段和未知版本回退本地默认', () {
      final missing = RemoteConfig.fromJson({'version': 1});
      expect(missing.isEnabled(RemoteFeature.aiChatAssistant), isTrue);
      expect(missing.ttlSeconds, RemoteConfig.defaultTtlSeconds);
      expect(RemoteConfig.defaultTtlSeconds, 86400);
      expect(
        missing.transcriptionLimits.maxDurationSeconds,
        RemoteTranscriptionLimits.defaultMaxDurationSeconds,
      );
      expect(
        missing.transcriptionLimits.maxUploadBytes,
        RemoteTranscriptionLimits.defaultMaxUploadBytes,
      );

      final unknownVersion = RemoteConfig.fromJson({
        'version': 99,
        'features': {
          'aiChatAssistant': {'enabled': false},
        },
      });
      expect(unknownVersion.isEnabled(RemoteFeature.aiChatAssistant), isTrue);
    });

    test('转录限制字段非法时逐项回退本地默认', () {
      final config = RemoteConfig.fromJson({
        'version': 1,
        'limits': {
          'transcription': {'maxDurationSeconds': 0, 'maxUploadBytes': 1024},
        },
      });

      expect(
        config.transcriptionLimits.maxDurationSeconds,
        RemoteTranscriptionLimits.defaultMaxDurationSeconds,
      );
      expect(config.transcriptionLimits.maxUploadBytes, 1024);
    });
  });

  group('RemoteConfigStore', () {
    test('TTL 内命中缓存，过期后不返回', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = RemoteConfigStore(prefs);
      final now = DateTime(2026, 7, 19, 14);
      await store.write(
        const RemoteConfig(
          version: 1,
          ttlSeconds: 60,
          context: RemoteConfigContext(countryCode: 'CN'),
          features: RemoteConfigFeatures(
            aiChatAssistant: RemoteFeatureConfig(enabled: true),
          ),
        ),
        now: now,
      );

      expect(
        store
            .readCached(now: now.add(const Duration(seconds: 59)))
            ?.isEnabled(RemoteFeature.aiChatAssistant),
        isTrue,
      );
      expect(
        store.readCached(now: now.add(const Duration(seconds: 61))),
        isNull,
      );
      expect(
        store
            .readCached(
              now: now.add(const Duration(seconds: 61)),
              allowExpired: true,
            )
            ?.isEnabled(RemoteFeature.aiChatAssistant),
        isTrue,
      );
    });
  });

  group('RemoteConfigService', () {
    test('启动初始加载使用过期缓存且不触发后端请求', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = RemoteConfigStore(prefs);
      await store.write(
        const RemoteConfig(
          version: 1,
          ttlSeconds: 1,
          context: RemoteConfigContext(countryCode: 'CN'),
          features: RemoteConfigFeatures(
            aiChatAssistant: RemoteFeatureConfig(enabled: true),
          ),
        ),
        now: DateTime(2026, 7, 19, 14),
      );

      final dio = _MockDio();
      final service = RemoteConfigService(
        dio: dio,
        store: store,
        now: () => DateTime(2026, 7, 19, 14, 1),
      );

      final config = service.loadInitialFromCache();

      expect(config.context.countryCode, 'CN');
      expect(config.isEnabled(RemoteFeature.aiChatAssistant), isTrue);
      verifyNever(
        () => dio.get<Object?>(
          '/api/v1/client/config',
          queryParameters: any(named: 'queryParameters'),
        ),
      );
    });

    test('启动初始加载在缓存缺失或损坏时回退默认值', () async {
      SharedPreferences.setMockInitialValues({});
      final emptyPrefs = await SharedPreferences.getInstance();
      final emptyService = RemoteConfigService(
        dio: _MockDio(),
        store: RemoteConfigStore(emptyPrefs),
      );

      expect(emptyService.loadInitialFromCache(), RemoteConfig.defaults);

      SharedPreferences.setMockInitialValues({
        'remote_config_payload_v1': '{broken json',
        'remote_config_fetched_at_ms_v1': DateTime(
          2026,
          7,
          19,
          14,
        ).millisecondsSinceEpoch,
      });
      final brokenPrefs = await SharedPreferences.getInstance();
      final brokenService = RemoteConfigService(
        dio: _MockDio(),
        store: RemoteConfigStore(brokenPrefs),
      );

      expect(brokenService.loadInitialFromCache(), RemoteConfig.defaults);
    });

    test('缓存过期后请求后端并写入新配置', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dio = _MockDio();
      when(
        () => dio.get<Object?>(
          '/api/v1/client/config',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => response({
          'version': 1,
          'ttlSeconds': 3600,
          'context': {'countryCode': 'CN'},
          'features': {
            'cloudDriveImport': {'enabled': true},
          },
        }),
      );

      final service = RemoteConfigService(
        dio: dio,
        store: RemoteConfigStore(prefs),
        now: () => DateTime(2026, 7, 19, 14),
      );

      final config = await service.load();

      expect(config.isEnabled(RemoteFeature.aiChatAssistant), isTrue);
      expect(
        RemoteConfigStore(prefs).readCached(now: DateTime(2026, 7, 19, 14, 30)),
        isNotNull,
      );
    });

    test('网络失败时使用过期缓存，无缓存时回退默认', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = RemoteConfigStore(prefs);
      await store.write(
        const RemoteConfig(
          version: 1,
          ttlSeconds: 1,
          context: RemoteConfigContext(countryCode: 'CN'),
          features: RemoteConfigFeatures(
            aiChatAssistant: RemoteFeatureConfig(enabled: true),
          ),
        ),
        now: DateTime(2026, 7, 19, 14),
      );

      final dio = _MockDio();
      when(
        () => dio.get<Object?>(
          '/api/v1/client/config',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(DioException(requestOptions: RequestOptions(path: '/')));

      final service = RemoteConfigService(
        dio: dio,
        store: store,
        now: () => DateTime(2026, 7, 19, 14, 1),
      );

      final expired = await service.load();
      expect(expired.isEnabled(RemoteFeature.aiChatAssistant), isTrue);

      SharedPreferences.setMockInitialValues({});
      final emptyPrefs = await SharedPreferences.getInstance();
      final fallback = await RemoteConfigService(
        dio: dio,
        store: RemoteConfigStore(emptyPrefs),
        now: () => DateTime(2026, 7, 19, 14, 1),
      ).load();
      expect(fallback.isEnabled(RemoteFeature.aiChatAssistant), isTrue);
    });

    test('fetchRemote 直接触网并覆盖未过期缓存', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = RemoteConfigStore(prefs);
      await store.write(
        const RemoteConfig(
          version: 1,
          ttlSeconds: 3600,
          context: RemoteConfigContext(countryCode: 'US'),
          features: RemoteConfigFeatures(
            aiChatAssistant: RemoteFeatureConfig(enabled: false),
          ),
        ),
        now: DateTime(2026, 7, 19, 14),
      );

      final dio = _MockDio();
      when(
        () => dio.get<Object?>(
          '/api/v1/client/config',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => response({
          'version': 1,
          'ttlSeconds': 120,
          'context': {'countryCode': 'CN'},
          'features': {
            'cloudDriveImport': {'enabled': true},
          },
        }),
      );
      final service = RemoteConfigService(
        dio: dio,
        store: store,
        now: () => DateTime(2026, 7, 19, 14, 1),
      );

      final config = await service.fetchRemote();

      expect(config.context.countryCode, 'CN');
      expect(config.isEnabled(RemoteFeature.aiChatAssistant), isTrue);
      verify(
        () => dio.get<Object?>(
          '/api/v1/client/config',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).called(1);
    });

    test('指定 base URL 请求不经过运行时地区改写', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final adapter = _QueueAdapter([
        _QueuedResponse(body: _remoteConfigBody('CN')),
      ]);
      final dio = createBackendDio(baseUrl: 'https://default.example')
        ..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final service = RemoteConfigService(
        dio: dio,
        store: RemoteConfigStore(prefs),
      );

      final config = await service.fetchRemoteFromBaseUrl(
        'https://china.example/',
        timeout: const Duration(seconds: 5),
      );

      expect(adapter.requestUris.single.host, 'china.example');
      expect(config.context.countryCode, 'CN');
    });

    test('启动请求超时会取消正在执行的 HTTP 请求', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final adapter = _CancellationAdapter();
      final dio = createBackendDio(baseUrl: 'https://default.example')
        ..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final service = RemoteConfigService(
        dio: dio,
        store: RemoteConfigStore(prefs),
      );

      await expectLater(
        service.fetchRemoteFromBaseUrl(
          'https://china.example',
          timeout: const Duration(milliseconds: 20),
        ),
        throwsA(isA<TimeoutException>()),
      );
      await adapter.cancelled.future;
    });

    test(
      '503 from the selected China API does not retry another region',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final router = RuntimeEndpointRouter(
          endpoints: const RegionalServiceEndpoints(
            globalApiBaseUrl: 'https://global-api.example',
            chinaApiBaseUrl: 'https://china-api.example',
            globalStaticCdnBaseUrl: 'https://global-cdn.example',
            chinaStaticCdnBaseUrl: 'https://china-cdn.example',
          ),
        )..updateFromUserRegion(isChinaUser: true);
        final adapter = _QueueAdapter([
          _QueuedResponse(statusCode: 503, body: {'error': 'unavailable'}),
        ]);
        final dio = createBackendDio(
          baseUrl: 'https://global-api.example',
          endpointRouter: router,
        )..httpClientAdapter = adapter;
        addTearDown(dio.close);
        final service = RemoteConfigService(
          dio: dio,
          store: RemoteConfigStore(prefs),
        );

        await expectLater(service.fetchRemote(), throwsA(isA<DioException>()));

        expect(adapter.requestUris.map((uri) => uri.host), [
          'china-api.example',
        ]);
        expect(router.apiRegion, ServiceEndpointRegion.china);
      },
    );

    test('client errors do not fall back to the alternate API', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final router = RuntimeEndpointRouter(
        endpoints: const RegionalServiceEndpoints(
          globalApiBaseUrl: 'https://global-api.example',
          chinaApiBaseUrl: 'https://china-api.example',
          globalStaticCdnBaseUrl: 'https://global-cdn.example',
          chinaStaticCdnBaseUrl: 'https://china-cdn.example',
        ),
      )..updateFromUserRegion(isChinaUser: true);
      final adapter = _QueueAdapter([
        _QueuedResponse(statusCode: 401, body: {'error': 'unauthorized'}),
      ]);
      final dio = createBackendDio(
        baseUrl: 'https://global-api.example',
        endpointRouter: router,
      )..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final service = RemoteConfigService(
        dio: dio,
        store: RemoteConfigStore(prefs),
      );

      await expectLater(service.fetchRemote(), throwsA(isA<DioException>()));

      expect(adapter.requestUris, hasLength(1));
      expect(adapter.requestUris.single.host, 'china-api.example');
      expect(router.apiRegion, ServiceEndpointRegion.china);
    });

    test('transport failure does not retry the alternate API', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final router = RuntimeEndpointRouter(
        endpoints: const RegionalServiceEndpoints(
          globalApiBaseUrl: 'https://global-api.example',
          chinaApiBaseUrl: 'https://china-api.example',
          globalStaticCdnBaseUrl: 'https://global-cdn.example',
          chinaStaticCdnBaseUrl: 'https://china-cdn.example',
        ),
      )..updateFromUserRegion(isChinaUser: true);
      final adapter = _QueueAdapter([
        _QueuedResponse(errorType: DioExceptionType.connectionError),
      ]);
      final dio = createBackendDio(
        baseUrl: 'https://global-api.example',
        endpointRouter: router,
      )..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final service = RemoteConfigService(
        dio: dio,
        store: RemoteConfigStore(prefs),
      );

      await expectLater(service.fetchRemote(), throwsA(isA<DioException>()));

      expect(adapter.requestUris.map((uri) => uri.host), ['china-api.example']);
      expect(router.apiRegion, ServiceEndpointRegion.china);
    });

    test('selected API failure preserves the cached config without crossing regions', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = RemoteConfigStore(prefs);
      await store.write(_config('US'), now: DateTime(2026, 1));
      final router = RuntimeEndpointRouter(
        endpoints: const RegionalServiceEndpoints(
          globalApiBaseUrl: 'https://global-api.example',
          chinaApiBaseUrl: 'https://china-api.example',
          globalStaticCdnBaseUrl: 'https://global-cdn.example',
          chinaStaticCdnBaseUrl: 'https://china-cdn.example',
        ),
      )..updateFromUserRegion(isChinaUser: true);
      final adapter = _QueueAdapter([
        _QueuedResponse(statusCode: 503, body: {'error': 'unavailable'}),
      ]);
      final dio = createBackendDio(
        baseUrl: 'https://global-api.example',
        endpointRouter: router,
      )..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final service = RemoteConfigService(
        dio: dio,
        store: store,
        now: () => DateTime(2026, 1, 1, 0, 3),
      );

      final config = await service.load();

      expect(adapter.requestUris, hasLength(1));
      expect(adapter.requestUris.single.host, 'china-api.example');
      expect(router.apiRegion, ServiceEndpointRegion.china);
      expect(config.context.countryCode, 'US');
      expect(store.readCached(allowExpired: true)?.context.countryCode, 'US');
    });
  });

  group('RemoteConfigController', () {
    test('TTL 内 refreshIfStale 不触发后端请求', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = RemoteConfigStore(prefs);
      await store.write(
        const RemoteConfig(
          version: 1,
          ttlSeconds: 60,
          context: RemoteConfigContext(countryCode: 'US'),
          features: RemoteConfigFeatures(
            aiChatAssistant: RemoteFeatureConfig(enabled: false),
          ),
        ),
        now: DateTime(2026, 7, 19, 14),
      );

      final dio = _MockDio();
      final service = RemoteConfigService(
        dio: dio,
        store: store,
        now: () => DateTime(2026, 7, 19, 14, 0, 30),
      );
      final controller = RemoteConfigController(
        readService: () => service,
        initialConfig: const RemoteConfig(
          version: 1,
          ttlSeconds: 60,
          context: RemoteConfigContext(countryCode: 'US'),
          features: RemoteConfigFeatures(
            aiChatAssistant: RemoteFeatureConfig(enabled: false),
          ),
        ),
        now: () => DateTime(2026, 7, 19, 14, 0, 30),
      );

      await controller.refreshIfStale();

      expect(controller.state.isEnabled(RemoteFeature.aiChatAssistant), false);
      verifyNever(
        () => dio.get<Object?>(
          '/api/v1/client/config',
          queryParameters: any(named: 'queryParameters'),
        ),
      );
      controller.dispose();
    });

    test('startPeriodicRefresh forceFirst 会忽略未过期 TTL 刷新一次', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = RemoteConfigStore(prefs);
      await store.write(
        const RemoteConfig(
          version: 1,
          ttlSeconds: 60,
          context: RemoteConfigContext(countryCode: 'US'),
          features: RemoteConfigFeatures(
            aiChatAssistant: RemoteFeatureConfig(enabled: false),
          ),
        ),
        now: DateTime(2026, 7, 19, 14),
      );

      final dio = _MockDio();
      when(
        () => dio.get<Object?>(
          '/api/v1/client/config',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => response({
          'version': 1,
          'ttlSeconds': 120,
          'context': {'countryCode': 'CN'},
          'features': {
            'cloudDriveImport': {'enabled': true},
          },
        }),
      );
      final service = RemoteConfigService(
        dio: dio,
        store: store,
        now: () => DateTime(2026, 7, 19, 14, 0, 30),
      );
      final controller = RemoteConfigController(
        readService: () => service,
        initialConfig: const RemoteConfig(
          version: 1,
          ttlSeconds: 60,
          context: RemoteConfigContext(countryCode: 'US'),
          features: RemoteConfigFeatures(
            aiChatAssistant: RemoteFeatureConfig(enabled: false),
          ),
        ),
        now: () => DateTime(2026, 7, 19, 14, 0, 30),
      );

      controller.startPeriodicRefresh(forceFirst: true);
      await pumpEventQueue();

      expect(controller.state.context.countryCode, 'CN');
      expect(controller.state.isEnabled(RemoteFeature.aiChatAssistant), true);
      verify(
        () => dio.get<Object?>(
          '/api/v1/client/config',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).called(1);
      controller.dispose();
    });

    test('启动配置被采用后可跳过重复首轮请求', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dio = _MockDio();
      final service = RemoteConfigService(
        dio: dio,
        store: RemoteConfigStore(prefs),
      );
      final controller = RemoteConfigController(
        readService: () => service,
        initialConfig: RemoteConfig.defaults,
      );
      final startupConfig = _config('CN');

      controller.adoptStartupConfig(startupConfig);
      controller.startPeriodicRefresh(skipInitialRequest: true);
      await pumpEventQueue();

      expect(controller.state, startupConfig);
      verifyNever(
        () => dio.get<Object?>(
          '/api/v1/client/config',
          queryParameters: any(named: 'queryParameters'),
        ),
      );
      controller.dispose();
    });

    test('TTL 过期后刷新成功会更新 feature provider', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dio = _MockDio();
      when(
        () => dio.get<Object?>(
          '/api/v1/client/config',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => response({
          'version': 1,
          'ttlSeconds': 120,
          'context': {'countryCode': 'CN'},
          'features': {
            'cloudDriveImport': {'enabled': true},
          },
        }),
      );
      final service = RemoteConfigService(
        dio: dio,
        store: RemoteConfigStore(prefs),
        now: () => DateTime(2026, 7, 19, 14, 2),
      );
      final container = ProviderContainer(
        overrides: dedupeOverrides([
          initialRemoteConfigProvider.overrideWithValue(
            const RemoteConfig(
              version: 1,
              ttlSeconds: 120,
              context: RemoteConfigContext(countryCode: 'US'),
              features: RemoteConfigFeatures(
                aiChatAssistant: RemoteFeatureConfig(enabled: false),
              ),
            ),
          ),
          remoteConfigServiceProvider.overrideWithValue(service),
        ]),
      );
      addTearDown(container.dispose);

      expect(
        container.read(
          remoteFeatureEnabledProvider(RemoteFeature.aiChatAssistant),
        ),
        isFalse,
      );

      await container.read(remoteConfigProvider.notifier).refreshIfStale();

      expect(
        container.read(
          remoteFeatureEnabledProvider(RemoteFeature.aiChatAssistant),
        ),
        isTrue,
      );
    });

    test('Client Config 国家码不会覆盖系统 Region 路由', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final router = RuntimeEndpointRouter(
        endpoints: const RegionalServiceEndpoints(
          globalApiBaseUrl: 'https://global-api.example',
          chinaApiBaseUrl: 'https://china-api.example',
          globalStaticCdnBaseUrl: 'https://global-cdn.example',
          chinaStaticCdnBaseUrl: 'https://china-cdn.example',
        ),
      )..updateFromUserRegion(isChinaUser: false);
      final adapter = _QueueAdapter([
        _QueuedResponse(body: _remoteConfigBody('CN')),
      ]);
      final dio = createBackendDio(
        baseUrl: 'https://global-api.example',
        endpointRouter: router,
      )..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final service = RemoteConfigService(
        dio: dio,
        store: RemoteConfigStore(prefs),
      );
      final container = ProviderContainer(
        overrides: dedupeOverrides([
          initialRemoteConfigProvider.overrideWithValue(_config('US')),
          remoteConfigServiceProvider.overrideWithValue(service),
          userRegionDeviceCountryCodeProvider.overrideWithValue(() => 'US'),
          userRegionBootstrapProvider.overrideWith(
            (ref) => Completer<UserRegionBootstrapResult>().future,
          ),
        ]),
      );
      addTearDown(container.dispose);

      expect(container.read(isChinaUserProvider), isFalse);
      expect(router.apiRegion, ServiceEndpointRegion.global);
      expect(router.staticCdnRegion, ServiceEndpointRegion.global);

      await container
          .read(remoteConfigProvider.notifier)
          .refreshIfStale(force: true);

      expect(container.read(remoteConfigProvider).context.countryCode, 'CN');
      expect(container.read(isChinaUserProvider), isFalse);
      expect(adapter.requestUris.map((uri) => uri.host), [
        'global-api.example',
      ]);
      expect(router.apiRegion, ServiceEndpointRegion.global);
      expect(router.staticCdnRegion, ServiceEndpointRegion.global);
    });

    test('transcription limits provider 暴露远程限制值', () {
      final container = ProviderContainer(
        overrides: dedupeOverrides([
          initialRemoteConfigProvider.overrideWithValue(
            const RemoteConfig(
              version: 1,
              ttlSeconds: 60,
              context: RemoteConfigContext(countryCode: 'US'),
              features: RemoteConfigFeatures.defaults,
              transcriptionLimits: RemoteTranscriptionLimits(
                maxDurationSeconds: 300,
                maxUploadBytes: 1048576,
              ),
            ),
          ),
        ]),
      );
      addTearDown(container.dispose);

      final limits = container.read(remoteTranscriptionLimitsProvider);

      expect(limits.maxDurationSeconds, 300);
      expect(limits.maxUploadBytes, 1048576);
    });

    test('feature provider 暴露 AI 聊天助手开关', () {
      final container = ProviderContainer(
        overrides: dedupeOverrides([
          initialRemoteConfigProvider.overrideWithValue(
            const RemoteConfig(
              version: 1,
              ttlSeconds: 60,
              context: RemoteConfigContext(countryCode: 'US'),
              features: RemoteConfigFeatures(
                aiChatAssistant: RemoteFeatureConfig(enabled: false),
              ),
            ),
          ),
        ]),
      );
      addTearDown(container.dispose);

      expect(
        container.read(
          remoteFeatureEnabledProvider(RemoteFeature.aiChatAssistant),
        ),
        isFalse,
      );
    });

    test('远程配置只解析 AI 聊天助手开关，旧版评分提醒开关不再生效', () {
      final config = RemoteConfig.fromJson({
        'version': 1,
        'features': {
          'inAppReview': {'enabled': true},
          'aiChatAssistant': {'enabled': false},
        },
      });
      final container = ProviderContainer(
        overrides: dedupeOverrides([
          initialRemoteConfigProvider.overrideWithValue(config),
        ]),
      );
      addTearDown(container.dispose);

      expect(
        container.read(
          remoteFeatureEnabledProvider(RemoteFeature.aiChatAssistant),
        ),
        isFalse,
      );
      expect(
        config.toJson()['features'],
        isA<Map<String, Object?>>().having(
          (features) => features.keys,
          'keys',
          ['aiChatAssistant'],
        ),
      );
    });

    test('并发刷新只发起一次后端请求', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dio = _MockDio();
      final completer = Completer<Response<Object?>>();
      when(
        () => dio.get<Object?>(
          '/api/v1/client/config',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer((_) => completer.future);
      final service = RemoteConfigService(
        dio: dio,
        store: RemoteConfigStore(prefs),
        now: () => DateTime(2026, 7, 19, 14, 2),
      );
      final controller = RemoteConfigController(
        readService: () => service,
        initialConfig: RemoteConfig.defaults,
        now: () => DateTime(2026, 7, 19, 14, 2),
      );

      final first = controller.refreshIfStale();
      final second = controller.refreshIfStale();
      completer.complete(
        response({
          'version': 1,
          'ttlSeconds': 120,
          'context': {'countryCode': 'CN'},
          'features': {
            'cloudDriveImport': {'enabled': true},
          },
        }),
      );
      await Future.wait([first, second]);

      verify(
        () => dio.get<Object?>(
          '/api/v1/client/config',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).called(1);
      expect(controller.state.isEnabled(RemoteFeature.aiChatAssistant), true);
      controller.dispose();
    });

    test('网络失败时保留旧内存配置', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dio = _MockDio();
      when(
        () => dio.get<Object?>(
          '/api/v1/client/config',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(DioException(requestOptions: RequestOptions(path: '/')));
      final service = RemoteConfigService(
        dio: dio,
        store: RemoteConfigStore(prefs),
        now: () => DateTime(2026, 7, 19, 14, 2),
      );
      final controller = RemoteConfigController(
        readService: () => service,
        initialConfig: const RemoteConfig(
          version: 1,
          ttlSeconds: 60,
          context: RemoteConfigContext(countryCode: 'CN'),
          features: RemoteConfigFeatures(
            aiChatAssistant: RemoteFeatureConfig(enabled: true),
          ),
        ),
        now: () => DateTime(2026, 7, 19, 14, 2),
      );

      await controller.refreshIfStale();

      expect(controller.state.isEnabled(RemoteFeature.aiChatAssistant), true);
      controller.dispose();
    });
  });
}
