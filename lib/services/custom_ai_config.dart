/// 自定义 AI 模型（BYOK）配置与请求头注入。
///
/// 用户填入自己的 OpenAI 兼容端点（Base URL / API Key / 模型名）后：
/// - 发往自建网关的 AI 请求附带 `x-custom-ai-*` 头，网关按这套配置直连用户模型；
/// - 模型列表由 [CustomAiModelCatalog] 直接请求 `{baseUrl}/models` 拉取。
library;

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'app_logger.dart';

/// 自定义 AI 请求头：网关读取后按请求覆盖默认模型配置。
const String kCustomAiBaseUrlHeader = 'x-custom-ai-base-url';
const String kCustomAiApiKeyHeader = 'x-custom-ai-api-key';
const String kCustomAiModelHeader = 'x-custom-ai-model';

const String _customAiStorageKey = 'custom_ai_config_v1';

/// 去掉首尾空白、尾部斜杠；容忍直接粘贴完整的 `/chat/completions` 地址。
String normalizeCustomAiBaseUrl(String raw) {
  var base = raw.trim();
  while (base.endsWith('/')) {
    base = base.substring(0, base.length - 1);
  }
  const chatSuffix = '/chat/completions';
  if (base.toLowerCase().endsWith(chatSuffix)) {
    base = base.substring(0, base.length - chatSuffix.length);
    while (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
  }
  return base;
}

/// 用户自备的 AI 模型配置。`model` 为空时视为未配置。
@immutable
class CustomAiConfig {
  const CustomAiConfig({
    required this.baseUrl,
    required this.apiKey,
    required this.model,
  });

  final String baseUrl;
  final String apiKey;
  final String model;

  bool get isComplete {
    final normalized = normalizedConfig;
    return normalized.baseUrl.isNotEmpty && normalized.model.isNotEmpty;
  }

  /// 规范化后的副本（Base URL 去空白/尾部斜杠，模型名去空白）。
  CustomAiConfig get normalizedConfig => CustomAiConfig(
    baseUrl: normalizeCustomAiBaseUrl(baseUrl),
    apiKey: apiKey.trim(),
    model: model.trim(),
  );

  Map<String, Object?> toJson() => {
    'baseUrl': baseUrl,
    'apiKey': apiKey,
    'model': model,
  };

  static CustomAiConfig? fromJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final config = CustomAiConfig(
        baseUrl: (decoded['baseUrl'] as String?) ?? '',
        apiKey: (decoded['apiKey'] as String?) ?? '',
        model: (decoded['model'] as String?) ?? '',
      );
      return config.isComplete ? config.normalizedConfig : null;
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is CustomAiConfig &&
      other.baseUrl == baseUrl &&
      other.apiKey == apiKey &&
      other.model == model;

  @override
  int get hashCode => Object.hash(baseUrl, apiKey, model);
}

/// 自定义 AI 配置的本地存储。
///
/// 存在 [FlutterSecureStorage]（Keychain / Android Keystore）里，因为 API Key
/// 是凭据；[notifier] 供设置页与当前配置展示实时刷新。
class CustomAiConfigStore {
  CustomAiConfigStore._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static final ValueNotifier<CustomAiConfig?> notifier =
      ValueNotifier<CustomAiConfig?>(null);
  static Future<void>? _pendingLoad;

  /// 当前生效配置（进程内快照）；发请求时同步读取。
  static CustomAiConfig? get current => notifier.value;

  /// 启动期读取一次；重复调用复用同一个 Future。
  static Future<void> load() => _pendingLoad ??= _read();

  static Future<void> _read() async {
    try {
      final raw = await _storage.read(key: _customAiStorageKey);
      if (raw == null || raw.isEmpty) return;
      final config = CustomAiConfig.fromJsonString(raw);
      if (config != null) notifier.value = config;
    } catch (error) {
      AppLogger.log('CustomAI', '读取自定义 AI 配置失败: $error');
    }
  }

  static Future<void> save(CustomAiConfig config) async {
    final normalized = config.normalizedConfig;
    await _storage.write(
      key: _customAiStorageKey,
      value: jsonEncode(normalized.toJson()),
    );
    notifier.value = normalized;
  }

  static Future<void> clear() async {
    await _storage.delete(key: _customAiStorageKey);
    notifier.value = null;
  }

  /// 测试用：直接替换内存中的当前配置。
  @visibleForTesting
  static void debugSetCurrent(CustomAiConfig? config) {
    notifier.value = config;
  }
}

/// 把自定义模型配置注入发往自建网关的 AI 请求。
///
/// 只对 AI 路径（`/api/v1/stream/`、`/api/v1/evaluate`）附带，其余请求不带，
/// 避免把用户密钥发给无关接口。
class CustomAiHeadersInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final config = CustomAiConfigStore.current;
    if (config != null && config.isComplete && _isAiRequestPath(options.path)) {
      final normalized = config.normalizedConfig;
      options.headers[kCustomAiBaseUrlHeader] = normalized.baseUrl;
      options.headers[kCustomAiApiKeyHeader] = normalized.apiKey;
      options.headers[kCustomAiModelHeader] = normalized.model;
    }
    handler.next(options);
  }

  static bool _isAiRequestPath(String path) =>
      path.contains('/api/v1/stream/') || path.contains('/api/v1/evaluate');
}
