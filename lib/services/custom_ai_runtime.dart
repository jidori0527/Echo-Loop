/// 最近一次 AI 响应回报的模型信息：区分配置模型与上游实际返回模型。
library;

import 'package:flutter/foundation.dart';

import 'custom_ai_config.dart';

/// 单次 AI 响应携带的模型元信息（来自响应头或 NDJSON meta 帧）。
@immutable
class CustomAiModelInfo {
  const CustomAiModelInfo({
    required this.configuredModel,
    required this.actualModel,
    required this.provider,
    required this.cacheHit,
    this.baseUrl,
  });

  /// 请求时使用的模型名（用户配置或内置默认）。
  final String configuredModel;

  /// 上游响应里实际返回的模型名；上游未返回时为 null。
  final String? actualModel;

  /// `custom` 或 `default`。
  final String provider;

  /// 是否命中缓存（命中时 actualModel 来自缓存里记录的上游返回值）。
  final bool cacheHit;

  /// 自定义端点的 Base URL（仅 custom 时有值，用于匹配当前配置）。
  final String? baseUrl;

  bool get isCustom => provider == 'custom';
}

/// 进程内保存最近一次 AI 调用的模型回报，供设置页与连通测试展示。
class CustomAiRuntimeStore {
  CustomAiRuntimeStore._();

  static final ValueNotifier<CustomAiModelInfo?> lastNotifier =
      ValueNotifier<CustomAiModelInfo?>(null);

  static CustomAiModelInfo? get last => lastNotifier.value;

  static void record({
    required String configuredModel,
    String? actualModel,
    required String provider,
    bool cacheHit = false,
    String? baseUrl,
  }) {
    final trimmedConfigured = configuredModel.trim();
    final trimmedActual = actualModel?.trim();
    final normalizedActual = (trimmedActual != null && trimmedActual.isNotEmpty)
        ? trimmedActual
        : null;
    final normalizedBase = baseUrl?.trim();
    final previous = lastNotifier.value;
    var resolvedActual = normalizedActual;
    if (resolvedActual == null &&
        previous != null &&
        previous.configuredModel == trimmedConfigured &&
        previous.provider == provider &&
        (normalizedBase == null || previous.baseUrl == normalizedBase)) {
      // 缓存命中/旧网关不带 actual 时，保留同一配置上次已知的实际模型。
      resolvedActual = previous.actualModel;
    }
    lastNotifier.value = CustomAiModelInfo(
      configuredModel: trimmedConfigured,
      actualModel: resolvedActual,
      provider: provider,
      cacheHit: cacheHit,
      baseUrl: normalizedBase,
    );
  }

  /// 从响应头读取（网关在 AI 响应上返回 X-AI-*）。
  static void recordFromHeaders(
    Map<String, dynamic>? headers, {
    String? baseUrl,
  }) {
    if (headers == null || headers.isEmpty) return;
    final normalized = <String, String>{};
    for (final entry in headers.entries) {
      final value = entry.value;
      final text = value is List
          ? (value.isEmpty ? '' : '${value.first}')
          : '$value';
      normalized[entry.key.toLowerCase()] = text.trim();
    }
    final configured = normalized['x-ai-configured-model'];
    final actual = normalized['x-ai-actual-model'];
    final provider = normalized['x-ai-provider'];
    if ((configured == null || configured.isEmpty) &&
        (actual == null || actual.isEmpty)) {
      return;
    }
    record(
      configuredModel: configured ?? actual ?? '',
      actualModel: actual,
      provider: (provider == null || provider.isEmpty) ? 'default' : provider,
      cacheHit: normalized['x-ai-cache'] == 'hit',
      baseUrl: baseUrl,
    );
  }

  /// 从 NDJSON meta 帧读取：`{"meta": {"ai": {...}}}`。
  static void recordFromMeta(Object? meta) {
    if (meta is! Map) return;
    final ai = meta['ai'];
    if (ai is! Map) return;
    final configured = ai['configuredModel'];
    final actual = ai['actualModel'];
    final provider = ai['provider'];
    final baseUrl = ai['baseUrl'];
    if (configured is! String || configured.trim().isEmpty) return;
    record(
      configuredModel: configured,
      actualModel: actual is String ? actual : null,
      provider: provider is String && provider.isNotEmpty
          ? provider
          : 'default',
      cacheHit: ai['cacheHit'] == true,
      baseUrl: baseUrl is String ? baseUrl : null,
    );
  }

  /// 当前配置对应的最近实际模型；配置切换后旧回报自动失效。
  static CustomAiModelInfo? infoForConfig(CustomAiConfig? activeConfig) {
    final info = lastNotifier.value;
    if (info == null) return null;
    if (activeConfig == null) {
      return info.provider == 'default' ? info : null;
    }
    final normalized = activeConfig.normalizedConfig;
    if (!info.isCustom) return null;
    if (info.configuredModel != normalized.model) return null;
    if (info.baseUrl != null && info.baseUrl != normalized.baseUrl) return null;
    return info;
  }

  @visibleForTesting
  static void debugReset() {
    lastNotifier.value = null;
  }
}
