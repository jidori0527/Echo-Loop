/// 拉取用户自备 OpenAI 兼容端点的模型列表：`GET {baseUrl}/models`。
library;

import 'package:dio/dio.dart';

import 'custom_ai_config.dart';

/// 模型列表拉取失败（展示给用户的原因）。
class CustomAiModelFetchException implements Exception {
  const CustomAiModelFetchException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class CustomAiModelCatalog {
  CustomAiModelCatalog._();

  /// 请求 `{baseUrl}/models` 并解析为模型 id 列表（去重、排序）。
  ///
  /// 兼容 OpenAI 的 `{"data":[{"id": "..."}]}`，也兼容 `{"models": [...]}` 与
  /// 字符串数组。失败抛出 [CustomAiModelFetchException]。
  static Future<List<String>> fetch({
    required String baseUrl,
    required String apiKey,
    Dio? dio,
    Duration connectTimeout = const Duration(seconds: 10),
    Duration receiveTimeout = const Duration(seconds: 15),
  }) async {
    final base = normalizeCustomAiBaseUrl(baseUrl);
    if (base.isEmpty) {
      throw const CustomAiModelFetchException('请先填写 Base URL');
    }
    final uri = '$base/models';
    final client =
        dio ??
        Dio(
          BaseOptions(
            connectTimeout: connectTimeout,
            receiveTimeout: receiveTimeout,
            // 模型列表可能是大对象，但不需要 cookie。
          ),
        );
    try {
      final response = await client.get<Object?>(
        uri,
        options: Options(
          validateStatus: (_) => true,
          headers: {
            'Accept': 'application/json',
            if (apiKey.trim().isNotEmpty)
              'Authorization': 'Bearer ${apiKey.trim()}',
          },
        ),
      );
      final status = response.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw CustomAiModelFetchException(
          '刷新失败：HTTP $status',
          statusCode: status,
        );
      }
      return parseModelIds(response.data);
    } on CustomAiModelFetchException {
      rethrow;
    } on DioException catch (error) {
      throw CustomAiModelFetchException(_describeDioError(error));
    } on FormatException catch (error) {
      throw CustomAiModelFetchException('刷新失败：${error.message}');
    } finally {
      if (dio == null) client.close();
    }
  }

  /// 解析模型列表响应；格式不对时抛 [FormatException]。
  static List<String> parseModelIds(Object? payload) {
    Object? list;
    if (payload is Map) {
      list = payload['data'] ?? payload['models'];
    } else if (payload is List) {
      list = payload;
    }
    if (list is! List) {
      throw const FormatException('返回的不是 OpenAI 模型列表');
    }
    final ids = <String>{};
    for (final item in list) {
      if (item is String) {
        ids.add(item.trim());
      } else if (item is Map) {
        final id = item['id'] ?? item['name'] ?? item['model'];
        if (id is String) ids.add(id.trim());
      }
    }
    ids.remove('');
    final sorted = ids.toList()..sort();
    return sorted;
  }

  static String _describeDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return '刷新失败：连接超时';
      case DioExceptionType.badCertificate:
        return '刷新失败：证书校验不通过';
      case DioExceptionType.cancel:
        return '刷新已取消';
      case DioExceptionType.connectionError:
        return '刷新失败：无法连接（检查 Base URL 与网络）';
      case DioExceptionType.badResponse:
        return '刷新失败：HTTP ${error.response?.statusCode ?? 0}';
      case DioExceptionType.unknown:
        return '刷新失败：${error.message ?? '网络错误'}';
    }
  }
}
