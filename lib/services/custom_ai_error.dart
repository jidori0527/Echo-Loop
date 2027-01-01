/// 自定义 AI 失败的结构化错误：网关返回 `code`（custom_ai_*）与 `error`，
/// 客户端统一解析成 [CustomAiRequestException]，供各 UI 明确展示失败原因。
library;

import 'dart:convert';

import 'package:dio/dio.dart';

import '../models/ai_error_message.dart';

export '../models/ai_error_message.dart';

/// 网关明确返回的自定义 AI 配置/上游错误。
class CustomAiRequestException implements Exception, AiErrorMessage {
  const CustomAiRequestException({
    required this.code,
    required this.message,
    this.statusCode,
  });

  final String code;
  @override
  final String message;
  final int? statusCode;

  bool get isConfigurationError =>
      code == 'custom_ai_invalid_config' ||
      code == 'custom_ai_invalid_url' ||
      code == 'custom_ai_host_not_allowed';

  bool get isAuthError => code == 'custom_ai_upstream_auth';

  @override
  String toString() => message;
}

/// 从响应 JSON（Map）解析自定义 AI 错误；不是自定义错误则返回 null。
CustomAiRequestException? parseCustomAiError(Object? data, {int? statusCode}) {
  if (data is! Map) return null;
  final rawCode = data['code'];
  if (rawCode is! String || !rawCode.startsWith('custom_ai_')) return null;
  final rawMessage = data['error'] ?? data['message'] ?? data['detail'];
  final message = rawMessage is String && rawMessage.trim().isNotEmpty
      ? rawMessage.trim()
      : rawCode;
  return CustomAiRequestException(
    code: rawCode,
    message: message,
    statusCode: statusCode,
  );
}

/// 从 Dio 错误响应（响应体可能是 String / Map / List）解析自定义 AI 错误。
CustomAiRequestException? parseCustomAiErrorFromDio(DioException error) {
  final response = error.response;
  if (response == null) return null;
  final data = response.data;
  if (data is Map) {
    return parseCustomAiError(data, statusCode: response.statusCode);
  }
  if (data is String) {
    return parseCustomAiErrorText(data, statusCode: response.statusCode);
  }
  if (data is List<int>) {
    try {
      final decoded = jsonDecode(utf8.decode(data));
      return parseCustomAiError(decoded, statusCode: response.statusCode);
    } catch (_) {
      return null;
    }
  }
  return null;
}

/// 从错误响应文本（JSON 字符串）解析自定义 AI 错误。
CustomAiRequestException? parseCustomAiErrorText(
  String? raw, {
  int? statusCode,
}) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    return parseCustomAiError(decoded, statusCode: statusCode);
  } catch (_) {
    return null;
  }
}

/// 提取任意异常里的明确错误说明（优先结构化异常，其次 Dio 响应体）。
String? aiErrorMessage(Object? error) {
  if (error is AiErrorMessage) {
    final message = error.message;
    if (message != null && message.trim().isNotEmpty) return message.trim();
  }
  if (error is DioException) {
    final parsed = parseCustomAiErrorFromDio(error);
    if (parsed != null) return parsed.message;
  }
  return null;
}
