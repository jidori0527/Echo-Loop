import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/config/regional_service_endpoints.dart';
import 'package:echo_loop/models/app_update_info.dart';
import 'package:echo_loop/services/android_update_bridge.dart';
import 'package:echo_loop/services/app_update_checker.dart';
import 'package:echo_loop/services/runtime_endpoint_router.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

class FakeAndroidUpdateBridge implements AndroidUpdateBridge {
  String? installer;

  @override
  Future<String?> installerPackageName() async => installer;
}

void main() {
  late MockDio mockDio;
  late AppUpdateChecker checker;

  setUp(() {
    mockDio = MockDio();
    checker = AppUpdateChecker.withDio(mockDio);
  });

  group('AppUpdateChecker.check', () {
    test('成功解析有效 JSON', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(),
          data: {
            'latestVersion': '1.1.0',
            'minimumVersion': '1.0.0',
            'releaseNotes': {'en': 'Bug fixes'},
            'downloadUrl': {'fallback': 'https://example.com'},
          },
        ),
      );

      final result = await checker.check();

      expect(result, isNotNull);
      expect(result!.latestVersion, '1.1.0');
      expect(result.minimumVersion, '1.0.0');
    });

    test('网络错误返回 null', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      final result = await checker.check();
      expect(result, isNull);
    });

    test('响应数据为 null 返回 null', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(),
          data: null,
        ),
      );

      final result = await checker.check();
      expect(result, isNull);
    });

    test('JSON 格式错误返回 null', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(),
          data: <String, dynamic>{'invalid': true},
        ),
      );

      final result = await checker.check();
      expect(result, isNull);
    });

    test('DNS 解析失败返回 null', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.unknown,
          error: 'Failed host lookup',
        ),
      );

      final result = await checker.check();
      expect(result, isNull);
    });
  });

  group('AppUpdateChecker.check iOS（自建 version.json）', () {
    late AppUpdateChecker iosChecker;

    setUp(() {
      iosChecker = AppUpdateChecker.withDio(mockDio, forceIosPlatform: true);
    });

    void stubManifest(Object data) {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(),
          data: data as Map<String, dynamic>,
        ),
      );
    }

    test('优先使用 platforms.ios.latestVersion 与渠道下载地址', () async {
      stubManifest({
        'latestVersion': '1.1.0',
        'minimumVersion': '1.0.0',
        'releaseNotes': {'zh': '修复若干问题', 'en': 'Bug fixes'},
        'downloadUrl': {'ios': 'https://example.com/fallback.ipa'},
        'platforms': {
          'ios': {
            'latestVersion': '1.1.4',
            'minimumVersion': '1.1.0',
            'downloadUrl': 'https://github.com/x/y/releases/download/v1.1.4/a.ipa',
          },
        },
      });

      final result = await iosChecker.check();

      expect(result, isNotNull);
      expect(result!.latestVersion, '1.1.4');
      expect(result.minimumVersion, '1.1.0');
      expect(result.channel, AppUpdateChannel.iosDirect);
      expect(
        result.downloadUrl['ios'],
        'https://github.com/x/y/releases/download/v1.1.4/a.ipa',
      );
      expect(result.downloadUrl['fallback'], result.downloadUrl['ios']);
      expect(result.releaseNotes['zh'], '修复若干问题');
    });

    test('platforms.ios 缺失 latestVersion 时回退顶层', () async {
      stubManifest({
        'latestVersion': '1.1.4',
        'minimumVersion': '1.0.0',
        'platforms': {'ios': {'minimumVersion': '1.0.0'}},
      });

      final result = await iosChecker.check();

      expect(result, isNotNull);
      expect(result!.latestVersion, '1.1.4');
      expect(result.minimumVersion, '1.0.0');
    });

    test('下载地址回退顺序：ios.downloadUrl → downloadUrl.ios → fallback', () async {
      stubManifest({
        'latestVersion': '1.1.4',
        'minimumVersion': '1.0.0',
        'downloadUrl': {'fallback': 'https://example.com/f.ipa'},
      });

      final result = await iosChecker.check();

      expect(result!.downloadUrl['ios'], 'https://example.com/f.ipa');
    });

    test('无任何下载地址时 downloadUrl 不含 ios 键', () async {
      stubManifest({'latestVersion': '1.1.4', 'minimumVersion': '1.0.0'});

      final result = await iosChecker.check();

      expect(result, isNotNull);
      expect(result!.downloadUrl.containsKey('ios'), isFalse);
    });

    test('仅顶层 minimumVersion 不波及 iOS（新版本忽略顶层）', () async {
      stubManifest({'latestVersion': '1.1.4', 'minimumVersion': '1.0.10'});

      final result = await iosChecker.check();

      expect(result, isNotNull);
      expect(result!.minimumVersion, '0.0.0');
    });

    test('不再请求 App Store Lookup', () async {
      stubManifest({'latestVersion': '1.1.4', 'minimumVersion': '1.0.0'});

      await iosChecker.check();

      verifyNever(
        () => mockDio.get<String>(
          any(),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      );
    });

    test('version.json 网络错误返回 null', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      final result = await iosChecker.check();

      expect(result, isNull);
    });

    test('version.json 空响应返回 null', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(),
          data: null,
        ),
      );

      final result = await iosChecker.check();

      expect(result, isNull);
    });
  });

  group('AppUpdateChecker GitHub Release 兜底', () {
    late AppUpdateChecker fallbackChecker;

    setUp(() {
      fallbackChecker = AppUpdateChecker.withDio(mockDio, forceIosPlatform: true);
    });

    void stubJson(Object? manifest, Object? release) {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer((invocation) async {
        final url = invocation.positionalArguments.first;
        final isGithub = url.toString().contains('api.github.com');
        return Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: url.toString()),
          data: (isGithub ? release : manifest) as Map<String, dynamic>?,
        );
      });
    }

    test('version.json 404 时回退 GitHub Release 并解析 ipa', () async {
      stubJson(null, {
        'tag_name': 'v1.1.4-de',
        'body': '- 修复若干问题',
        'assets': [
          {'name': 'EchoLoop-1.1.4.ipa', 'browser_download_url': 'https://dl/a.ipa'},
          {'name': 'EchoLoop-1.1.4.apk', 'browser_download_url': 'https://dl/a.apk'},
        ],
      });

      final result = await fallbackChecker.check();

      expect(result, isNotNull);
      expect(result!.latestVersion, '1.1.4');
      expect(result.minimumVersion, '0.0.0');
      expect(result.downloadUrl['ios'], 'https://dl/a.ipa');
      expect(result.downloadUrl['androidApk'], 'https://dl/a.apk');
      expect(result.releaseNotes['zh'], contains('修复'));
    });

    test('version.json 抛错时也回退，且无 ipa 资源时不含 ios 键', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer((invocation) async {
        final url = invocation.positionalArguments.first.toString();
        if (url.contains('api.github.com')) {
          return Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: url),
            data: {'tag_name': 'v1.1.5-de', 'assets': <dynamic>[]},
          );
        }
        throw DioException(requestOptions: RequestOptions(path: url));
      });

      final result = await fallbackChecker.check();

      expect(result, isNotNull);
      expect(result!.latestVersion, '1.1.5');
      expect(result.downloadUrl.containsKey('ios'), isFalse);
    });

    test('GitHub Release 也失败时返回 null', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenThrow(DioException(requestOptions: RequestOptions()));

      final result = await fallbackChecker.check();

      expect(result, isNull);
    });

    test('tag 缺少版本号时返回 null', () async {
      stubJson(null, {'tag_name': '-de'});

      final result = await fallbackChecker.check();

      expect(result, isNull);
    });
  });

  group('AppUpdateChecker.check Android channels', () {
    late FakeAndroidUpdateBridge bridge;
    late AppUpdateChecker androidChecker;

    RuntimeEndpointRouter buildRouter({required bool isChinaUser}) {
      return RuntimeEndpointRouter(
        endpoints: const RegionalServiceEndpoints(
          globalApiBaseUrl: 'https://global-api.example',
          chinaApiBaseUrl: 'https://china-api.example',
          globalStaticCdnBaseUrl: 'https://global-cdn.example',
          chinaStaticCdnBaseUrl: 'https://china-cdn.example',
        ),
      )..updateFromUserRegion(isChinaUser: isChinaUser);
    }

    AppUpdateChecker buildAndroidChecker({required bool isChinaUser}) {
      return AppUpdateChecker.withDio(
        mockDio,
        platform: AppUpdateRuntimePlatform.android,
        endpointRouter: buildRouter(isChinaUser: isChinaUser),
        androidBridge: bridge,
      );
    }

    setUp(() {
      bridge = FakeAndroidUpdateBridge();
      androidChecker = buildAndroidChecker(isChinaUser: false);
    });

    void stubManifest({bool includeChinaUrl = false}) {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(),
          data: {
            'latestVersion': '2.0.0',
            'minimumVersion': '1.5.0',
            'releaseNotes': {'en': 'Bug fixes'},
            'downloadUrl': {
              'android': 'https://cdn.example.com/legacy.apk',
              'androidApk': 'https://cdn.example.com/app.apk',
              'fallback': 'https://example.com',
            },
            'platforms': {
              'android': {
                'googlePlay': {
                  'minimumVersion': '1.6.0',
                  'storeUrl': 'market://details?id=app.echoloop',
                  'fallbackUrl':
                      'https://play.google.com/store/apps/details?id=app.echoloop',
                },
                'apk': {
                  'latestVersion': '2.0.1',
                  'minimumVersion': '1.7.0',
                  'downloadUrl': 'https://cdn.example.com/app-2.0.1.apk',
                  if (includeChinaUrl)
                    'downloadUrlChina':
                        'https://cdn-cn.example.com/app-2.0.1.apk',
                },
              },
            },
          },
        ),
      );
    }

    void stubChinaApkHead({required int statusCode}) {
      when(
        () => mockDio.head<void>(any(), options: any(named: 'options')),
      ).thenAnswer(
        (_) async => Response<void>(
          requestOptions: RequestOptions(
            path: 'https://cdn-cn.example.com/app-2.0.1.apk',
          ),
          statusCode: statusCode,
        ),
      );
    }

    test('Google Play 安装来源使用商店渠道配置', () async {
      stubManifest(includeChinaUrl: true);
      bridge.installer = 'com.android.vending';

      final result = await androidChecker.check();

      expect(result, isNotNull);
      expect(result!.channel, AppUpdateChannel.androidGooglePlay);
      expect(result.latestVersion, '2.0.0');
      expect(result.minimumVersion, '1.6.0');
      expect(result.downloadUrl['android'], 'market://details?id=app.echoloop');
      verifyNever(
        () => mockDio.head<void>(any(), options: any(named: 'options')),
      );
    });

    test('非 Google Play 安装来源使用 APK 渠道配置', () async {
      stubManifest(includeChinaUrl: true);
      bridge.installer = null;

      final result = await androidChecker.check();

      expect(result, isNotNull);
      expect(result!.channel, AppUpdateChannel.androidApk);
      expect(result.latestVersion, '2.0.1');
      expect(result.minimumVersion, '1.7.0');
      expect(
        result.downloadUrl['android'],
        'https://cdn.example.com/app-2.0.1.apk',
      );
      verifyNever(
        () => mockDio.head<void>(any(), options: any(named: 'options')),
      );
    });

    test('中国用户链接可用时优先使用中国 APK 地址', () async {
      stubManifest(includeChinaUrl: true);
      stubChinaApkHead(statusCode: 200);
      bridge.installer = null;
      final chinaChecker = buildAndroidChecker(isChinaUser: true);

      final result = await chinaChecker.check();

      expect(result, isNotNull);
      expect(
        result?.downloadUrl['android'],
        'https://cdn-cn.example.com/app-2.0.1.apk',
      );
      expect(
        result?.downloadUrl['androidApk'],
        'https://cdn-cn.example.com/app-2.0.1.apk',
      );
      verify(
        () => mockDio.head<void>(
          'https://cdn-cn.example.com/app-2.0.1.apk',
          options: any(named: 'options'),
        ),
      ).called(1);
    });

    for (final statusCode in [404, 410]) {
      test('中国 APK 返回 $statusCode 时回退到默认地址', () async {
        stubManifest(includeChinaUrl: true);
        stubChinaApkHead(statusCode: statusCode);
        bridge.installer = null;
        final chinaChecker = buildAndroidChecker(isChinaUser: true);

        final result = await chinaChecker.check();

        expect(result, isNotNull);
        expect(
          result?.downloadUrl['android'],
          'https://cdn.example.com/app-2.0.1.apk',
        );
      });
    }

    test('中国 APK 地址缺失时使用默认地址且不探测', () async {
      stubManifest();
      bridge.installer = null;
      final chinaChecker = buildAndroidChecker(isChinaUser: true);

      final result = await chinaChecker.check();

      expect(result, isNotNull);
      expect(
        result?.downloadUrl['android'],
        'https://cdn.example.com/app-2.0.1.apk',
      );
      verifyNever(
        () => mockDio.head<void>(any(), options: any(named: 'options')),
      );
    });

    test('中国 APK 探测遇到非 404 状态时保留中国地址', () async {
      stubManifest(includeChinaUrl: true);
      stubChinaApkHead(statusCode: 500);
      bridge.installer = null;
      final chinaChecker = buildAndroidChecker(isChinaUser: true);

      final result = await chinaChecker.check();

      expect(result, isNotNull);
      expect(
        result?.downloadUrl['android'],
        'https://cdn-cn.example.com/app-2.0.1.apk',
      );
    });

    test('中国 APK 探测网络异常时保留中国地址', () async {
      stubManifest(includeChinaUrl: true);
      when(
        () => mockDio.head<void>(any(), options: any(named: 'options')),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(
            path: 'https://cdn-cn.example.com/app-2.0.1.apk',
          ),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      bridge.installer = null;
      final chinaChecker = buildAndroidChecker(isChinaUser: true);

      final result = await chinaChecker.check();

      expect(result, isNotNull);
      expect(
        result?.downloadUrl['android'],
        'https://cdn-cn.example.com/app-2.0.1.apk',
      );
    });

    test('仅顶层 minimumVersion 不波及 Android 各渠道（新版本忽略顶层）', () async {
      // 只有顶层 minimumVersion，无 platforms.android.*.minimumVersion
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(),
          data: {
            'latestVersion': '2.0.0',
            'minimumVersion': '1.9.0',
            'downloadUrl': {'androidApk': 'https://cdn.example.com/app.apk'},
          },
        ),
      );

      bridge.installer = 'com.android.vending';
      final playResult = await androidChecker.check();
      expect(playResult!.channel, AppUpdateChannel.androidGooglePlay);
      expect(playResult.minimumVersion, '0.0.0');

      bridge.installer = null;
      final apkResult = await androidChecker.check();
      expect(apkResult!.channel, AppUpdateChannel.androidApk);
      expect(apkResult.minimumVersion, '0.0.0');
    });
  });

  group('AppUpdateChecker.check 桌面渠道', () {
    const packages = {
      AppUpdateRuntimePlatform.macos: ('macos', 'dmg'),
      AppUpdateRuntimePlatform.windows: ('windows', 'exe'),
    };

    void stubManifest(Map<String, dynamic> manifest) {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(),
          data: manifest,
        ),
      );
    }

    Map<String, dynamic> packageConfig(String extension) => {
      'latestVersion': '2.0.1',
      'minimumVersion': '1.7.0',
      'downloadUrl': 'https://cdn.example.com/app.$extension',
      'downloadUrlChina': 'https://cdn-cn.example.com/app.$extension',
    };

    AppUpdateChecker buildChecker(
      AppUpdateRuntimePlatform platform, {
      required bool isChinaUser,
    }) {
      return AppUpdateChecker.withDio(
        mockDio,
        platform: platform,
        endpointRouter: RuntimeEndpointRouter(
          endpoints: const RegionalServiceEndpoints(
            globalApiBaseUrl: 'https://global-api.example',
            chinaApiBaseUrl: 'https://china-api.example',
            globalStaticCdnBaseUrl: 'https://global-cdn.example',
            chinaStaticCdnBaseUrl: 'https://china-cdn.example',
          ),
        )..updateFromUserRegion(isChinaUser: isChinaUser),
      );
    }

    for (final MapEntry(key: platform, value: (urlKey, extension))
        in packages.entries) {
      final manifest = {
        'latestVersion': '2.0.0',
        'minimumVersion': '1.9.0',
        'downloadUrl': {
          urlKey: 'https://cdn.example.com/legacy.$extension',
          'fallback': 'https://example.com',
        },
        'platforms': {
          'macos': packageConfig('dmg'),
          'windows': packageConfig('exe'),
        },
      };

      test('$urlKey 使用本平台的版本、最低版本和安装包', () async {
        stubManifest(manifest);

        final result = await buildChecker(platform, isChinaUser: false).check();

        expect(result!.channel, AppUpdateChannel.desktopDirect);
        expect(result.latestVersion, '2.0.1');
        expect(result.minimumVersion, '1.7.0');
        expect(
          result.downloadUrl[urlKey],
          'https://cdn.example.com/app.$extension',
        );
      });

      for (final (statusCode, host) in [
        (200, 'cdn-cn.example.com'),
        (404, 'cdn.example.com'),
      ]) {
        test('$urlKey 中国安装包返回 $statusCode 时使用 $host', () async {
          stubManifest(manifest);
          when(
            () => mockDio.head<void>(any(), options: any(named: 'options')),
          ).thenAnswer(
            (_) async => Response<void>(
              requestOptions: RequestOptions(),
              statusCode: statusCode,
            ),
          );

          final result = await buildChecker(
            platform,
            isChinaUser: true,
          ).check();

          expect(result!.downloadUrl[urlKey], 'https://$host/app.$extension');
        });
      }

      test('$urlKey 平台配置缺失时使用顶层版本和地址，忽略顶层最低版本', () async {
        stubManifest({...manifest}..remove('platforms'));

        final result = await buildChecker(platform, isChinaUser: true).check();

        expect(result!.latestVersion, '2.0.0');
        expect(result.minimumVersion, '0.0.0');
        expect(
          result.downloadUrl[urlKey],
          'https://cdn.example.com/legacy.$extension',
        );
      });
    }
  });
}
