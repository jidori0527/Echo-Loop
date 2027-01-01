/// 自建网关 TTS 引擎（Fish Audio 德语神经语音）。
///
/// 上游只保留 Edge 在线 TTS；德语版改走自建网关 `POST /v1/audio/speech`
/// （body: `{"text": …, "voice": "de1"…}`，返回 `audio/mpeg`），原因：
/// - Edge 的「大声朗读」端点在德语区经常被限流/拦截，且音色不适合教材跟读；
/// - 自建网关可固定音色（de1–de6）、本地缓存命中即毫秒返回，额度免费。
///
/// 失败（网关 502 / 超时 / 无网络）时 [synthesize] 返回 null，由上层回退到
/// API 或平台语音，不抛异常打断播放。
library;

import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

import '../app_logger.dart';
import 'tts_engine.dart';

const String kGatewayTtsEndpoint = 'https://echoloop.1122275.xyz/v1/audio/speech';

class GatewayTtsEngine implements TtsEngine {
  GatewayTtsEngine({Dio? dio, this._endpoint = kGatewayTtsEndpoint})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 4),
              receiveTimeout: const Duration(seconds: 45),
            ),
          );

  final Dio _dio;
  final String _endpoint;
  TtsSpeechConfig? _config;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> applyConfig(TtsSpeechConfig config) async {
    _config = config;
  }

  @override
  Future<TtsSynthesisResult?> synthesize(
    String text, {
    required String outputDir,
    required String baseName,
    TtsSpeechConfig? config,
  }) async {
    final effective = config ?? _config;
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    final voice = effective?.voiceName ?? 'de1';
    try {
      final response = await _dio.post<List<int>>(
        _endpoint,
        data: {'text': trimmed, 'voice': voice},
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        AppLogger.log('GatewayTts', '网关返回空音频 text=${trimmed.length}字 voice=$voice');
        return null;
      }
      await Directory(outputDir).create(recursive: true);
      final file = File(p.join(outputDir, '$baseName.mp3'));
      await file.writeAsBytes(bytes, flush: true);
      if (await file.length() == 0) return null;
      return TtsSynthesisResult(filePath: file.path, format: 'mp3');
    } on DioException catch (error, stackTrace) {
      AppLogger.log(
        'GatewayTts',
        '网关合成失败 status=${error.response?.statusCode} '
            'voice=$voice error=${error.type}\n$stackTrace',
      );
      return null;
    } catch (error, stackTrace) {
      AppLogger.log('GatewayTts', '网关合成异常 error=$error\n$stackTrace');
      return null;
    }
  }

  /// 实时朗读：网关是「合成到文件再播」，没有流式朗读通道，直接返回 false
  /// 让上层用已缓存文件播放。
  @override
  Future<bool> speakLive(String text) async => false;

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {
    _dio.close(force: true);
  }
}
