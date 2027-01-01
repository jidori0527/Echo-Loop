/// 自定义 AI 模型（BYOK）配置与请求头注入。
///
/// 用户可以保存多套 OpenAI 兼容端点（Base URL / API Key / 模型名），
/// 在设置页随时切换当前生效的一套；发往自建网关的 AI 请求附带
/// `x-custom-ai-*` 头，网关按这套配置直连用户模型。
/// 模型列表由 [CustomAiModelCatalog] 直接请求 `{baseUrl}/models` 拉取。
library;

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'app_logger.dart';
import 'custom_ai_runtime.dart';
import '../utils/text_normalize.dart';

/// 自定义 AI 请求头：网关读取后按请求覆盖默认模型配置。
const String kCustomAiBaseUrlHeader = 'x-custom-ai-base-url';
const String kCustomAiApiKeyHeader = 'x-custom-ai-api-key';
const String kCustomAiModelHeader = 'x-custom-ai-model';

/// 旧版本单配置存储键；首次加载时迁移成一条 profile。
const String _legacyStorageKey = 'custom_ai_config_v1';
const String _profilesStorageKey = 'custom_ai_profiles_v1';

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

/// 名称为空时的默认配置名：优先取 Base URL 的域名，其次模型名。
String defaultCustomAiProfileName(CustomAiConfig config) {
  final host = Uri.tryParse(config.baseUrl)?.host ?? '';
  if (host.isNotEmpty) return host;
  return config.model;
}

/// 一条已保存的自定义 AI 配置（可保存多套并切换）。
@immutable
class CustomAiProfile {
  const CustomAiProfile({
    required this.id,
    required this.name,
    required this.config,
  });

  final String id;
  final String name;
  final CustomAiConfig config;

  /// 列表中显示的名称；名称为空时回退到模型名。
  String get label {
    final trimmed = name.trim();
    return trimmed.isEmpty ? config.model : trimmed;
  }

  Map<String, Object?> toJson() => {'id': id, 'name': name, ...config.toJson()};

  static CustomAiProfile? fromMap(Map<dynamic, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) return null;
    final config = CustomAiConfig(
      baseUrl: (json['baseUrl'] as String?) ?? '',
      apiKey: (json['apiKey'] as String?) ?? '',
      model: (json['model'] as String?) ?? '',
    ).normalizedConfig;
    if (!config.isComplete) return null;
    return CustomAiProfile(
      id: id,
      name: (json['name'] as String?)?.trim() ?? '',
      config: config,
    );
  }
}

/// 已保存配置列表 + 当前生效配置 id（供页面监听刷新）。
@immutable
class CustomAiProfilesSnapshot {
  const CustomAiProfilesSnapshot({
    required this.profiles,
    required this.activeId,
  });

  final List<CustomAiProfile> profiles;
  final String? activeId;

  CustomAiProfile? get activeProfile {
    for (final profile in profiles) {
      if (profile.id == activeId) return profile;
    }
    return null;
  }

  /// 当前生效的是内置默认模型（没有选中任何自定义配置）。
  bool get isUsingDefault => activeProfile == null;
}

/// 当前生效的自定义 AI 模型指纹，用于隔离模型相关缓存键。
///
/// 未配置或配置不完整（默认模型）时返回空串——缓存键保持旧值；
/// 启用自定义模型时返回由 baseUrl + model 决定的短指纹，切换模型即换键。
/// apiKey 不进指纹（避免凭据派生进缓存键）；同模型换 key 不换缓存。
String customAiCacheTag([CustomAiConfig? config]) {
  final raw = config ?? CustomAiConfigStore.current;
  if (raw == null) return '';
  final c = raw.normalizedConfig;
  if (!c.isComplete) return '';
  final digest = hashText('${c.baseUrl}|${c.model}');
  return 'ai-${digest.substring(0, 16)}';
}

/// 自定义 AI 配置的本地存储（可多套保存、随时切换）。
///
/// 存在 [FlutterSecureStorage]（Keychain / Android Keystore）里，因为 API Key
/// 是凭据；[notifier] 暴露当前生效配置，[profilesNotifier] 暴露完整列表。
class CustomAiConfigStore {
  CustomAiConfigStore._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static final ValueNotifier<CustomAiConfig?> notifier =
      ValueNotifier<CustomAiConfig?>(null);
  static final ValueNotifier<CustomAiProfilesSnapshot> profilesNotifier =
      ValueNotifier(
        const CustomAiProfilesSnapshot(profiles: [], activeId: null),
      );
  static Future<void>? _pendingLoad;
  static int _idSequence = 0;

  /// 当前生效配置（进程内快照）；发请求时同步读取。
  static CustomAiConfig? get current => notifier.value;

  static CustomAiProfilesSnapshot get snapshot => profilesNotifier.value;
  static List<CustomAiProfile> get profiles => snapshot.profiles;
  static CustomAiProfile? get activeProfile => snapshot.activeProfile;

  /// 启动期读取一次；重复调用复用同一个 Future。
  static Future<void> load() => _pendingLoad ??= _read();

  static Future<void> _read() async {
    try {
      final raw = await _storage.read(key: _profilesStorageKey);
      final decoded = raw == null ? null : _decodeProfiles(raw);
      if (decoded != null) {
        _publish(decoded.profiles, decoded.activeId);
        return;
      }
      await _migrateLegacyConfig();
    } catch (error) {
      AppLogger.log('CustomAI', '读取自定义 AI 配置失败: $error');
    }
  }

  /// 旧版只有一套配置（`custom_ai_config_v1`）→ 转成一条可切换的 profile。
  static Future<void> _migrateLegacyConfig() async {
    final legacyRaw = await _storage.read(key: _legacyStorageKey);
    final legacy = legacyRaw == null
        ? null
        : CustomAiConfig.fromJsonString(legacyRaw);
    if (legacy == null) return;
    final profile = CustomAiProfile(
      id: _newProfileId(),
      name: defaultCustomAiProfileName(legacy),
      config: legacy,
    );
    await _persist([profile], profile.id);
    await _storage.delete(key: _legacyStorageKey);
  }

  static ({List<CustomAiProfile> profiles, String? activeId})? _decodeProfiles(
    String raw,
  ) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final rawProfiles = decoded['profiles'];
      if (rawProfiles is! List) return null;
      final list = <CustomAiProfile>[];
      for (final item in rawProfiles) {
        if (item is! Map) continue;
        final profile = CustomAiProfile.fromMap(item);
        if (profile != null) list.add(profile);
      }
      final activeId = decoded['activeId'];
      return (profiles: list, activeId: activeId is String ? activeId : null);
    } catch (_) {
      return null;
    }
  }

  /// 保存一条配置：`id` 为空则新增，否则覆盖同 id 项。
  ///
  /// 默认 `activate: true`，保存后立即切换到这套配置。
  static Future<CustomAiProfile> saveProfile({
    String? id,
    required String name,
    required CustomAiConfig config,
    bool activate = true,
  }) async {
    final normalizedConfig = config.normalizedConfig;
    if (!normalizedConfig.isComplete) {
      throw ArgumentError('自定义 AI 配置需要 Base URL 与模型');
    }
    final trimmedName = name.trim();
    final profile = CustomAiProfile(
      id: (id == null || id.isEmpty) ? _newProfileId() : id,
      name: trimmedName.isEmpty
          ? defaultCustomAiProfileName(normalizedConfig)
          : trimmedName,
      config: normalizedConfig,
    );
    final list = [...profiles];
    final index = list.indexWhere((p) => p.id == profile.id);
    if (index >= 0) {
      list[index] = profile;
    } else {
      list.add(profile);
    }
    final activeId = activate ? profile.id : snapshot.activeId;
    await _persist(list, activeId);
    return profile;
  }

  /// 切换当前生效配置（列表里点一下即可）。
  static Future<void> setActiveProfile(String profileId) async {
    if (snapshot.activeId == profileId) return;
    if (!profiles.any((p) => p.id == profileId)) return;
    await _persist([...profiles], profileId);
  }

  /// 切回自建默认模型：保留全部已保存配置，仅取消当前选择。
  static Future<void> useDefault() async {
    if (snapshot.activeId == null) return;
    await _persist([...profiles], null);
  }

  /// 删除一条配置；删的是当前项时自动选剩余的第一条（再没有就回到默认模型）。
  static Future<void> deleteProfile(String profileId) async {
    final list = [...profiles]..removeWhere((p) => p.id == profileId);
    final wasActive = snapshot.activeId == profileId;
    final activeId = wasActive
        ? (list.isEmpty ? null : list.first.id)
        : snapshot.activeId;
    await _persist(list, activeId);
  }

  /// 兼容旧调用：保存/更新当前生效配置（没有则新增一条）。
  static Future<void> save(CustomAiConfig config) async {
    final active = activeProfile;
    await saveProfile(id: active?.id, name: active?.name ?? '', config: config);
  }

  /// 清除全部保存的配置，AI 功能回到默认模型。
  static Future<void> clear() async {
    await _storage.delete(key: _profilesStorageKey);
    await _storage.delete(key: _legacyStorageKey);
    _publish(const [], null);
  }

  static Future<void> _persist(
    List<CustomAiProfile> profiles,
    String? activeId,
  ) async {
    final payload = jsonEncode({
      'profiles': [for (final profile in profiles) profile.toJson()],
      'activeId': activeId,
    });
    await _storage.write(key: _profilesStorageKey, value: payload);
    _publish(profiles, activeId);
  }

  static void _publish(List<CustomAiProfile> profiles, String? activeId) {
    // activeId == null 表示「使用内置默认模型」；只有指向不存在的配置时才归零。
    var selected = activeId;
    if (selected != null && !profiles.any((p) => p.id == selected)) {
      selected = null;
    }
    CustomAiProfile? active;
    for (final profile in profiles) {
      if (profile.id == selected) active = profile;
    }
    profilesNotifier.value = CustomAiProfilesSnapshot(
      profiles: List.unmodifiable(profiles),
      activeId: selected,
    );
    notifier.value = active?.config;
  }

  static String _newProfileId() {
    _idSequence += 1;
    final micros = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    return '$micros-${_idSequence.toRadixString(36)}';
  }

  /// 测试用：直接替换内存中的当前配置。
  @visibleForTesting
  static void debugSetCurrent(CustomAiConfig? config) {
    notifier.value = config;
  }

  /// 测试用：清空内存状态并允许重新 load（不动底层 mock 存储）。
  @visibleForTesting
  static void debugReset() {
    _pendingLoad = null;
    _publish(const [], null);
  }
}

/// 把自定义模型配置注入发往自建网关的 AI 请求，并记录响应里的实际模型。
///
/// 只对 AI 路径（`/api/v1/stream/`、`/api/v1/dictionary/`）附带；ASR/TTS 等
/// 无关链路一律不带，避免把用户密钥发给不调用 AI 的接口。
class CustomAiHeadersInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final hasExplicitCustomHeaders =
        options.headers.containsKey(kCustomAiBaseUrlHeader) ||
        options.headers.containsKey(kCustomAiApiKeyHeader) ||
        options.headers.containsKey(kCustomAiModelHeader);
    final config = CustomAiConfigStore.current;
    if (!hasExplicitCustomHeaders &&
        config != null &&
        config.isComplete &&
        isAiRequestPath(options.path)) {
      final normalized = config.normalizedConfig;
      options.headers[kCustomAiBaseUrlHeader] = normalized.baseUrl;
      options.headers[kCustomAiApiKeyHeader] = normalized.apiKey;
      options.headers[kCustomAiModelHeader] = normalized.model;
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (isAiRequestPath(response.requestOptions.path)) {
      final baseHeader =
          response.requestOptions.headers[kCustomAiBaseUrlHeader];
      CustomAiRuntimeStore.recordFromHeaders(
        response.headers.map,
        baseUrl: baseHeader is String ? baseHeader : null,
      );
    }
    handler.next(response);
  }

  /// 只有真正调用 AI 的路径才允许携带用户 API Key。
  /// 注意：`/api/v1/evaluate-review-basic`、`/api/v1/evaluate-listen-repeat`、
  /// realtime-session 等是 ASR/本地评分链路，绝不能匹配。
  static bool isAiRequestPath(String path) {
    final uri = Uri.tryParse(path);
    final normalized = uri != null ? uri.normalizePath().path : path;
    return normalized.startsWith('/api/v1/stream/') ||
        normalized.startsWith('/api/v1/dictionary/');
  }
}
