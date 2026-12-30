/// App 版本更新检查服务
///
/// 所有平台（含 iOS）统一从自建远程静态 JSON（`version.json`）获取版本信息。
/// 德语版通过 GitHub Release 分发，且 bundleId 与上游相同，因此**不**使用
/// App Store Lookup，避免把用户引去安装上游英文版。
/// Android 按安装来源区分 Google Play 与 APK；macOS / Windows 使用各自平台的
/// 安装包配置。
/// 使用独立 Dio 实例（不复用 AI API 的 Dio），失败时返回 null 并写日志。
library;

import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../config/api_config.dart';
import '../models/app_update_info.dart';
import 'android_update_bridge.dart';
import 'app_logger.dart';
import 'client_info.dart';
import 'runtime_endpoint_router.dart';

/// App Store Lookup API endpoint。
/// 日志 tag
const _logTag = 'AppUpdateChecker';

/// 德语版发布仓库：自建 version.json 不可用时用它的 Release 兜底。
const _githubRepo = 'jidori0527/Echo-Loop';
const _githubReleasesLatest =
    'https://api.github.com/repos/$_githubRepo/releases/latest';

/// App 版本更新检查器
///
/// 版本检查 URL 通过运行时地区路由选择；未注入路由时使用 [apiBaseUrl]。
class AppUpdateChecker {
  static const _chinaPackageProbeTimeout = Duration(seconds: 5);

  final Dio _dio;
  final String _url;
  final RuntimeEndpointRouter? _endpointRouter;
  final AppUpdateRuntimePlatform _platform;
  final AndroidUpdateBridge _androidBridge;

  /// 使用默认配置创建检查器
  AppUpdateChecker({this._endpointRouter})
    : _dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
        ),
      ),
      _url = '$apiBaseUrl/version.json',
      _platform = _currentPlatform(),
      _androidBridge = const MethodChannelAndroidUpdateBridge();

  /// 用于测试的构造函数，允许注入 Dio 实例和配置
  ///
  /// [forceIosPlatform] 强制走 iOS 路径（host 测试机 Platform.isIOS=false，
  /// 测试时需显式开启）。
  AppUpdateChecker.withDio(
    this._dio, {
    this._url = '',
    bool forceIosPlatform = false,
    AppUpdateRuntimePlatform? platform,
    this._endpointRouter,
    this._androidBridge =
        const MethodChannelAndroidUpdateBridge(),
  }) : _platform =
           platform ??
           (forceIosPlatform
               ? AppUpdateRuntimePlatform.ios
               : AppUpdateRuntimePlatform.other);

  /// 检查远程版本信息
  ///
  /// 所有平台：拉取远程 version.json。
  /// 失败时返回 null（网络错误、JSON 解析失败等均静默处理）。
  Future<AppUpdateInfo?> check() async {
    if (_platform == AppUpdateRuntimePlatform.ios) {
      return _checkIos();
    }
    if (_platform == AppUpdateRuntimePlatform.android) {
      return _checkAndroid();
    }
    if (_platform == AppUpdateRuntimePlatform.macos ||
        _platform == AppUpdateRuntimePlatform.windows) {
      return _checkDesktop();
    }
    return _checkVersionJson();
  }

  /// iOS：一律取自建 `version.json`。
  ///
  /// 德语版通过 GitHub Release 分发，且 bundleId 与上游相同（`top.echo-loop`）。
  /// 若继续用 App Store Lookup，会把德语版用户引去安装上游英文版，故此处不再
  /// 查询 App Store，只认自建清单里的 `platforms.ios`。
  Future<AppUpdateInfo?> _checkIos() async {
    final manifest = await _checkVersionJson();
    if (manifest == null) return null;

    final ios = manifest.platforms.ios;
    final latestVersion = ios.latestVersion ?? manifest.latestVersion;
    final minimumVersion = ios.minimumVersion ?? '0.0.0';
    final downloadUrl =
        ios.downloadUrl ??
        manifest.downloadUrl['ios'] ??
        manifest.downloadUrl['fallback'] ??
        '';
    AppLogger.log(
      _logTag,
      'iOS manifest done: latest=$latestVersion min=$minimumVersion',
    );

    return AppUpdateInfo(
      latestVersion: latestVersion,
      minimumVersion: minimumVersion,
      releaseNotes: manifest.releaseNotes,
      downloadUrl: {
        ...manifest.downloadUrl,
        if (downloadUrl.isNotEmpty) ...{
          'ios': downloadUrl,
          'fallback': downloadUrl,
        },
      },
      platforms: manifest.platforms,
      channel: AppUpdateChannel.iosDirect,
    );
  }

  /// Android：按安装来源选择 Google Play 或 APK 渠道。
  Future<AppUpdateInfo?> _checkAndroid() async {
    final manifest = await _checkVersionJson();
    if (manifest == null) return null;

    final installer = await _androidBridge.installerPackageName();
    AppLogger.log(_logTag, 'android installer=${installer ?? "(null)"}');

    if (installer == 'com.android.vending') {
      return AppUpdateInfo(
        latestVersion: manifest.latestVersion,
        // 只认渠道级 minimumVersion；顶层仅供旧版本 App 兼容，新版本忽略。
        minimumVersion:
            manifest.platforms.android.googlePlay.minimumVersion ?? '0.0.0',
        releaseNotes: manifest.releaseNotes,
        downloadUrl: _googlePlayDownloadUrl(manifest),
        platforms: manifest.platforms,
        channel: AppUpdateChannel.androidGooglePlay,
      );
    }

    final apk = manifest.platforms.android.apk;
    final apkUrl = await _packageUrlForCurrentRegion(
      apk,
      legacyUrl:
          manifest.downloadUrl['androidApk'] ?? manifest.downloadUrl['android'],
    );
    return _directUpdateInfo(
      manifest,
      config: apk,
      channel: AppUpdateChannel.androidApk,
      packageUrls: {
        if (apkUrl != null) 'android': apkUrl,
        if (apkUrl != null) 'androidApk': apkUrl,
      },
    );
  }

  /// macOS / Windows：读取各自平台的安装包配置，缺失时使用顶层版本和下载地址。
  Future<AppUpdateInfo?> _checkDesktop() async {
    final manifest = await _checkVersionJson();
    if (manifest == null) return null;

    final isMacos = _platform == AppUpdateRuntimePlatform.macos;
    final config = isMacos
        ? manifest.platforms.macos
        : manifest.platforms.windows;
    final urlKey = isMacos ? 'macos' : 'windows';
    final packageUrl = await _packageUrlForCurrentRegion(
      config,
      legacyUrl: manifest.downloadUrl[urlKey],
    );
    return _directUpdateInfo(
      manifest,
      config: config,
      channel: AppUpdateChannel.desktopDirect,
      packageUrls: {if (packageUrl != null) urlKey: packageUrl},
    );
  }

  /// 组装安装包直链渠道的更新信息。
  AppUpdateInfo _directUpdateInfo(
    AppUpdateInfo manifest, {
    required DirectUpdateConfig config,
    required AppUpdateChannel channel,
    required Map<String, String> packageUrls,
  }) {
    return AppUpdateInfo(
      latestVersion: config.latestVersion ?? manifest.latestVersion,
      // 只认渠道级 minimumVersion；顶层仅供旧版本 App 兼容，新版本忽略。
      minimumVersion: config.minimumVersion ?? '0.0.0',
      releaseNotes: manifest.releaseNotes,
      downloadUrl: {...manifest.downloadUrl, ...packageUrls},
      platforms: manifest.platforms,
      channel: channel,
    );
  }

  /// 非 iOS 平台：拉取远程 version.json
  Future<AppUpdateInfo?> _checkVersionJson() async {
    try {
      final endpointRouter = _endpointRouter;
      final url = endpointRouter?.apiUri('/version.json').toString() ?? _url;
      AppLogger.log(_logTag, 'version.json start: url=$url');
      // 仅本请求打自家后端，per-request 携带平台/渠道标识（同一 _dio 还用于打
      // 存在外部请求的可能，故不在 BaseOptions 全局注入，避免把标识外泄）。
      final response = await _dio.get<Map<String, dynamic>>(
        url,
        options: Options(headers: clientInfoHeaders()),
      );
      final data = response.data;
      if (data == null) {
        AppLogger.log(_logTag, 'version.json empty body，尝试 GitHub Release 兜底');
        return await _checkGithubRelease();
      }
      final info = AppUpdateInfo.fromJson(data);
      AppLogger.log(
        _logTag,
        'version.json done: latest=${info.latestVersion} min=${info.minimumVersion}',
      );
      return info;
    } catch (e) {
      AppLogger.log(_logTag, 'version.json failed: $e，尝试 GitHub Release 兜底');
      return await _checkGithubRelease();
    }
  }

  /// 自建 version.json 不可用时的兜底：读 GitHub 最新 Release。
  ///
  /// 只提供版本号与安装包地址，没有最小版本配置，因此不会触发强制更新。
  /// 未认证请求每小时 60 次，检查更新频率远低于此。
  Future<AppUpdateInfo?> _checkGithubRelease() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        _githubReleasesLatest,
        options: Options(
          headers: const {'Accept': 'application/vnd.github+json'},
        ),
      );
      final data = response.data;
      if (data == null) return null;

      final rawTag = data['tag_name'];
      if (rawTag is! String || rawTag.isEmpty) {
        AppLogger.log(_logTag, 'github release missing tag_name');
        return null;
      }
      // tag 形如 v1.1.4-de，取纯版本号
      final version = rawTag.replaceFirst(RegExp(r'^v'), '').split('-').first;
      if (version.isEmpty) return null;

      final assets = data['assets'];
      String? ipaUrl;
      String? apkUrl;
      if (assets is List) {
        for (final asset in assets) {
          if (asset is! Map) continue;
          final name = asset['name'];
          final url = asset['browser_download_url'];
          if (name is! String || url is! String) continue;
          final lower = name.toLowerCase();
          if (lower.endsWith('.ipa') && ipaUrl == null) ipaUrl = url;
          if (lower.endsWith('.apk') && apkUrl == null) apkUrl = url;
        }
      }

      final body = data['body'];
      final notes = body is String && body.isNotEmpty
          ? {'zh': body, 'en': body}
          : <String, String>{};

      AppLogger.log(
        _logTag,
        'github release done: tag=$rawTag version=$version ipa=${ipaUrl != null}',
      );
      return AppUpdateInfo(
        latestVersion: version,
        minimumVersion: '0.0.0',
        releaseNotes: notes,
        downloadUrl: {
          if (ipaUrl != null) ...{'ios': ipaUrl, 'fallback': ipaUrl},
          if (apkUrl != null) ...{'androidApk': apkUrl},
        },
        channel: AppUpdateChannel.generic,
      );
    } catch (e) {
      AppLogger.log(_logTag, 'github release failed: $e');
      return null;
    }
  }

  /// 释放资源
  void dispose() => _dio.close();

  Map<String, String> _googlePlayDownloadUrl(AppUpdateInfo manifest) {
    const packageName = 'app.echoloop';
    final storeUrl =
        manifest.platforms.android.googlePlay.storeUrl ??
        'market://details?id=$packageName';
    final fallbackUrl =
        manifest.platforms.android.googlePlay.fallbackUrl ??
        'https://play.google.com/store/apps/details?id=$packageName';
    return {
      ...manifest.downloadUrl,
      'android': storeUrl,
      'fallback': fallbackUrl,
    };
  }

  /// 按用户地区选择安装包地址；[legacyUrl] 是渠道未配置时的顶层下载地址。
  Future<String?> _packageUrlForCurrentRegion(
    DirectUpdateConfig config, {
    required String? legacyUrl,
  }) async {
    final defaultUrl = config.downloadUrl ?? legacyUrl;
    final chinaUrl = config.downloadUrlChina;
    if (_endpointRouter?.isChinaUser != true ||
        chinaUrl == null ||
        chinaUrl.trim().isEmpty) {
      return defaultUrl;
    }

    if (await _chinaPackageIsMissing(chinaUrl)) {
      AppLogger.log(
        _logTag,
        'China package missing: using default download URL',
      );
      return defaultUrl;
    }
    return chinaUrl;
  }

  /// 仅把明确的 404/410 当作中国区安装包不存在；其他探测失败保留原链接。
  Future<bool> _chinaPackageIsMissing(String url) async {
    try {
      final response = await _dio.head<void>(
        url.trim(),
        options: Options(
          connectTimeout: _chinaPackageProbeTimeout,
          receiveTimeout: _chinaPackageProbeTimeout,
          followRedirects: true,
          validateStatus: (_) => true,
        ),
      );
      final statusCode = response.statusCode;
      AppLogger.log(
        _logTag,
        'China package HEAD status=${statusCode ?? "null"}',
      );
      return statusCode == 404 || statusCode == 410;
    } catch (error) {
      AppLogger.log(_logTag, 'China package HEAD failed: $error');
      return false;
    }
  }
}

/// 运行平台，用于测试注入。
enum AppUpdateRuntimePlatform { ios, android, macos, windows, other }

AppUpdateRuntimePlatform _currentPlatform() {
  if (kIsWeb) return AppUpdateRuntimePlatform.other;
  if (Platform.isIOS) return AppUpdateRuntimePlatform.ios;
  if (Platform.isAndroid) return AppUpdateRuntimePlatform.android;
  if (Platform.isMacOS) return AppUpdateRuntimePlatform.macos;
  if (Platform.isWindows) return AppUpdateRuntimePlatform.windows;
  return AppUpdateRuntimePlatform.other;
}
