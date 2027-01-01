/// 自定义 AI 连通性测试：经自建网关真实调用一次用户配置的 OpenAI 兼容端点，
/// 返回「配置模型」与「上游实际返回模型」，并给出可展示的失败原因。
library;

import 'package:dio/dio.dart';

import 'backend_dio.dart';
import 'custom_ai_config.dart';
import 'custom_ai_error.dart';
import 'custom_ai_runtime.dart';
import 'runtime_endpoint_router.dart';

/// 连通测试成功结果。
class CustomAiConnectivityResult {
  const CustomAiConnectivityResult({
    required this.configuredModel,
    required this.actualModel,
    required this.latencyMs,
    this.provider = 'custom',
  });

  /// 用户配置（发送给上游）的模型名。
  final String configuredModel;

  /// 上游响应里实际返回的模型名；端点未返回时为 null。
  final String? actualModel;

  final int latencyMs;
  final String provider;

  bool get actualDiffers =>
      actualModel != null && actualModel != configuredModel;
}

/// 连通测试失败（含网关明确返回的 custom_ai_* 错误）。
class CustomAiConnectivityException implements Exception, AiErrorMessage {
  const CustomAiConnectivityException({
    required this.message,
    this.code,
    this.statusCode,
  });

  @override
  final String message;
  final String? code;
  final int? statusCode;

  @override
  String toString() => message;
}

class CustomAiConnectivityTester {
  CustomAiConnectivityTester._();

  static const String endpointPath = '/api/v1/stream/connectivity-test';

  /// 真实请求一次补全。调用方需提供完整的 Base URL 与模型名（API Key 可为空）。
  static Future<CustomAiConnectivityResult> test({
    required String baseUrl,
    required String apiKey,
    required String model,
    Dio? dio,
    Duration connectTimeout = const Duration(seconds: 20),
    Duration receiveTimeout = const Duration(seconds: 30),
  }) async {
    final normalizedBase = normalizeCustomAiBaseUrl(baseUrl);
    final normalizedModel = model.trim();
    final normalizedKey = apiKey.trim();
    if (normalizedBase.isEmpty) {
      throw const CustomAiConnectivityException(
        message: '请先填写 Base URL',
        code: 'custom_ai_invalid_config',
      );
    }
    if (normalizedModel.isEmpty) {
      throw const CustomAiConnectivityException(
        message: '请先填写模型名称',
        code: 'custom_ai_invalid_config',
      );
    }
    final client =
        dio ??
        createBackendDio(
          baseUrl: runtimeEndpointRouter.apiBaseUrl,
          endpointRouter: runtimeEndpointRouter,
          apiLogTag: 'CUSTOM-AI',
          connectTimeout: connectTimeout,
          receiveTimeout: receiveTimeout,
        );
    try {
      final response = await client.post<Object?>(
        endpointPath,
        data: const <String, Object?>{},
        options: Options(
          validateStatus: (_) => true,
          responseType: ResponseType.json,
          headers: <String, Object?>{
            kCustomAiBaseUrlHeader: normalizedBase,
            kCustomAiApiKeyHeader: normalizedKey,
            kCustomAiModelHeader: normalizedModel,
            'Accept': 'application/json',
          },
        ),
      );
      final status = response.statusCode ?? 0;
      final data = response.data;
      if (status >= 200 && status < 300) {
        if (data is! Map) {
          throw const CustomAiConnectivityException(
            message: '连通测试失败：服务返回格式不正确',
            code: 'custom_ai_invalid_response',
          );
        }
        final ok = data['ok'] == true;
        if (!ok) {
          final parsed = parseCustomAiError(data, statusCode: status);
          throw CustomAiConnectivityException(
            message: parsed?.message ?? '连通测试失败：端点未确认可用',
            code: parsed?.code ?? 'custom_ai_invalid_response',
            statusCode: status,
          );
        }
        final configured =
            (data['configuredModel'] as String?)?.trim().isNotEmpty == true
            ? (data['configuredModel'] as String).trim()
            : normalizedModel;
        final rawActual = data['actualModel'];
        final actual = rawActual is String && rawActual.trim().isNotEmpty
            ? rawActual.trim()
            : null;
        final rawLatency = data['latencyMs'];
        final latency = rawLatency is num
            ? rawLatency.round()
            : (rawLatency is String ? int.tryParse(rawLatency) ?? 0 : 0);
        final result = CustomAiConnectivityResult(
          configuredModel: configured,
          actualModel: actual,
          latencyMs: latency,
          provider: (data['provider'] as String?)?.trim().isNotEmpty == true
              ? (data['provider'] as String).trim()
              : 'custom',
        );
        CustomAiRuntimeStore.record(
          configuredModel: result.configuredModel,
          actualModel: result.actualModel,
          provider: result.provider,
          baseUrl: normalizedBase,
        );
        return result;
      }
      final parsed = parseCustomAiError(data, statusCode: status);
      if (parsed != null) {
        throw CustomAiConnectivityException(
          message: parsed.message,
          code: parsed.code,
          statusCode: status,
        );
      }
      throw CustomAiConnectivityException(
        message: '连通测试失败：HTTP $status',
        code: 'custom_ai_http_error',
        statusCode: status,
      );
    } on CustomAiConnectivityException {
      rethrow;
    } on DioException catch (error) {
      final parsed = parseCustomAiErrorFromDio(error);
      if (parsed != null) {
        throw CustomAiConnectivityException(
          message: parsed.message,
          code: parsed.code,
          statusCode: parsed.statusCode,
        );
      }
      throw CustomAiConnectivityException(
        message: _describeDioError(error),
        code: 'custom_ai_network_error',
      );
    } finally {
      if (dio == null) client.close();
    }
  }

  static String _describeDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return '连通测试失败：连接超时';
      case DioExceptionType.badCertificate:
        return '连通测试失败：证书校验不通过';
      case DioExceptionType.cancel:
        return '连通测试已取消';
      case DioExceptionType.connectionError:
        return '连通测试失败：无法连接自建网关（检查网络）';
      case DioExceptionType.badResponse:
        return '连通测试失败：HTTP ${error.response?.statusCode ?? 0}';
      case DioExceptionType.unknown:
        return '连通测试失败：${error.message ?? '网络错误'}';
    }
  }
}
