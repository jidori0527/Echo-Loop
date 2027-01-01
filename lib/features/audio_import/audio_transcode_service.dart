import 'package:ffmpeg_kit_flutter_new_min/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/return_code.dart';
import 'package:path/path.dart' as p;
import 'package:universal_io/io.dart';

import '../../services/app_logger.dart';
import '../../services/embedded_subtitle_extractor.dart'
    show isGermanLanguageCode;

/// 容器内的一条音轨（多音轨视频按语言选轨时用）。
class AudioTrackInfo {
  const AudioTrackInfo({
    required this.streamIndex,
    required this.ordinal,
    this.language,
    this.title,
  });

  /// ffprobe 全局 stream index（`-map 0:<index>` 用它）。
  final int streamIndex;

  /// 在音频流中的序号（第几条音轨，仅日志用）。
  final int ordinal;

  /// 流标签语言代码（`ger`/`deu`/`de`/`eng` 等），原样保留。
  final String? language;

  final String? title;

  bool get isGerman => isGermanLanguageCode(language);
}

/// 选择优先抽取的音轨：德语音轨 > 第一条音轨 > null（没有音轨）。
AudioTrackInfo? selectPreferredAudioTrack(List<AudioTrackInfo> tracks) {
  AudioTrackInfo? first;
  for (final track in tracks) {
    first ??= track;
    if (track.isGerman) return track;
  }
  return first;
}

String? _normalizeAudioTagValue(dynamic value) {
  final text = value?.toString();
  if (text == null) return null;
  final trimmed = text.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// 列出容器内的所有音轨；探测失败返回空列表（调用方回退 `0:a:0`）。
Future<List<AudioTrackInfo>> probeAudioTracks(String mediaPath) async {
  try {
    final session = await FFprobeKit.getMediaInformation(mediaPath);
    final information = session.getMediaInformation();
    if (information == null) return const [];
    final tracks = <AudioTrackInfo>[];
    var ordinal = 0;
    for (final stream in information.getStreams()) {
      if (stream.getType() != 'audio') continue;
      final index = stream.getIndex();
      if (index == null || index < 0) continue;
      final tags = stream.getTags();
      tracks.add(
        AudioTrackInfo(
          streamIndex: index,
          ordinal: ordinal,
          language: _normalizeAudioTagValue(tags?['language']),
          title: _normalizeAudioTagValue(tags?['title']),
        ),
      );
      ordinal += 1;
    }
    return tracks;
  } catch (_) {
    return const [];
  }
}

/// 用户音频统一转码服务。
///
/// 使用与 `~/bin/convert-to-m4a` 默认分支一致的参数：AAC 64k、单声道、
/// 44.1kHz，去掉 metadata 和 chapters。仅做「源 → 指定输出」的纯转码，不负责
/// 删除源文件或落盘命名（由上层 [AudioFinalizationService] 编排），转码失败时
/// 删除半成品输出、保持源文件不动。
class AudioTranscodeService {
  static const _logTag = 'AudioTranscode';

  /// 把 [source] 转码为 m4a 写入 [output]。
  ///
  /// 成功返回 `true`；失败（ffmpeg 非零返回、抛异常或输出缺失）删除半成品
  /// [output]、返回 `false`，**不删除/不改动 [source]**。
  Future<bool> transcodeToFile({
    required File source,
    required File output,
  }) async {
    if (!await source.exists()) {
      AppLogger.log(_logTag, 'skip: source missing path=${source.path}');
      return false;
    }
    await output.parent.create(recursive: true);

    try {
      final audioMap = await preferredAudioMapForPath(source.path);
      // 全局选项（-nostdin/-y/-loglevel）必须在 -i 之前；放到 output 之后部分
      // ffmpeg 版本会解析不到或当成下一个 output 的选项，行为不可靠。
      final session = await FFmpegKit.executeWithArguments([
        '-nostdin',
        '-y',
        '-loglevel',
        'error',
        '-i',
        source.path,
        '-map',
        audioMap,
        '-map_metadata',
        '-1',
        '-map_chapters',
        '-1',
        '-c:a',
        'aac',
        '-b:a',
        '64k',
        '-ac',
        '1',
        '-ar',
        '44100',
        output.path,
      ]);
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode) || !await output.exists()) {
        final logs = await session.getOutput();
        AppLogger.log(
          _logTag,
          'failed: returnCode=$returnCode source=${p.basename(source.path)} output=${p.basename(output.path)} logs=${logs ?? ''}',
        );
        await _deleteIfExists(output);
        return false;
      }
      return true;
    } catch (error, stackTrace) {
      AppLogger.log(
        _logTag,
        'exception: source=${p.basename(source.path)} error=$error stack=$stackTrace',
      );
      await _deleteIfExists(output);
      return false;
    }
  }

  /// 把 [source] 压缩为云端转录上传用的低码率 m4a。
  ///
  /// 该临时产物只用于降低上传带宽和服务端存储，不替换用户的原始音频，也不复用
  /// 转录成功后的 44.1kHz 本地转码参数。输出为 16kHz、48kbps、单声道 AAC。
  Future<bool> transcodeForTranscriptionUpload({
    required File source,
    required File output,
  }) async {
    if (!await source.exists()) {
      AppLogger.log(_logTag, 'skip transcription upload: source missing');
      return false;
    }
    await output.parent.create(recursive: true);

    try {
      final audioMap = await preferredAudioMapForPath(source.path);
      final session = await FFmpegKit.executeWithArguments([
        '-nostdin',
        '-y',
        '-loglevel',
        'error',
        '-i',
        source.path,
        '-map',
        audioMap,
        '-map_metadata',
        '-1',
        '-map_chapters',
        '-1',
        '-c:a',
        'aac',
        '-b:a',
        '48k',
        '-ac',
        '1',
        '-ar',
        '16000',
        output.path,
      ]);
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode) || !await output.exists()) {
        final logs = await session.getOutput();
        AppLogger.log(
          _logTag,
          'transcription upload compression failed: returnCode=$returnCode '
          'source=${p.basename(source.path)} logs=${logs ?? ''}',
        );
        await _deleteIfExists(output);
        return false;
      }
      return true;
    } catch (error, stackTrace) {
      AppLogger.log(
        _logTag,
        'transcription upload compression exception: '
        'source=${p.basename(source.path)} error=$error stack=$stackTrace',
      );
      await _deleteIfExists(output);
      return false;
    }
  }

  /// 把 [source] 的指定时间范围压缩为云端转录上传用的低码率 m4a 分片。
  ///
  /// 用于长音频/长视频自动分段：每片独立编码为 16kHz、48kbps、单声道 AAC，
  /// 避免单个上传文件超过服务端时长/字节限制。[startMs] 是相对源音频的
  /// 起点（毫秒），[durationMs] 是分片时长。与整段压缩共用同一套音轨选择
  /// 规则（多音轨优先德语）和编码参数。失败时删除半成品输出、不改动源文件。
  Future<bool> transcodeRangeForTranscriptionUpload({
    required File source,
    required File output,
    required int startMs,
    required int durationMs,
  }) async {
    if (!await source.exists()) {
      AppLogger.log(_logTag, 'skip transcription segment: source missing');
      return false;
    }
    if (startMs < 0 || durationMs <= 0) {
      AppLogger.log(
        _logTag,
        'skip transcription segment: invalid range startMs=$startMs '
        'durationMs=$durationMs',
      );
      return false;
    }
    await output.parent.create(recursive: true);

    final startSeconds = (startMs / 1000).toStringAsFixed(3);
    final durationSeconds = (durationMs / 1000).toStringAsFixed(3);
    try {
      final audioMap = await preferredAudioMapForPath(source.path);
      final session = await FFmpegKit.executeWithArguments([
        '-nostdin',
        '-y',
        '-loglevel',
        'error',
        '-ss',
        startSeconds,
        '-i',
        source.path,
        '-t',
        durationSeconds,
        '-map',
        audioMap,
        '-map_metadata',
        '-1',
        '-map_chapters',
        '-1',
        '-c:a',
        'aac',
        '-b:a',
        '48k',
        '-ac',
        '1',
        '-ar',
        '16000',
        output.path,
      ]);
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode) || !await output.exists()) {
        final logs = await session.getOutput();
        AppLogger.log(
          _logTag,
          'transcription segment compression failed: returnCode=$returnCode '
          'source=${p.basename(source.path)} range=$startSeconds+$durationSeconds '
          'logs=${logs ?? ''}',
        );
        await _deleteIfExists(output);
        return false;
      }
      return true;
    } catch (error, stackTrace) {
      AppLogger.log(
        _logTag,
        'transcription segment compression exception: '
        'source=${p.basename(source.path)} error=$error stack=$stackTrace',
      );
      await _deleteIfExists(output);
      return false;
    }
  }

  /// 把短时语音压缩为复述 AI 评估的临时上传文件。
  ///
  /// 评估端硬限制为 2 MiB。手动复述最长可达 5 分钟，故使用 16kHz、单声道、
  /// 24kbps AAC；该文件只供一次性云端转录，调用方负责在请求结束后删除。
  Future<bool> transcodeForReviewEvaluation({
    required File source,
    required File output,
  }) async {
    if (!await source.exists()) {
      AppLogger.log(_logTag, 'skip retell review: source missing');
      return false;
    }
    await output.parent.create(recursive: true);

    try {
      final audioMap = await preferredAudioMapForPath(source.path);
      final session = await FFmpegKit.executeWithArguments([
        '-nostdin',
        '-y',
        '-loglevel',
        'error',
        '-i',
        source.path,
        '-map',
        audioMap,
        '-map_metadata',
        '-1',
        '-map_chapters',
        '-1',
        '-c:a',
        'aac',
        '-b:a',
        '24k',
        '-ac',
        '1',
        '-ar',
        '16000',
        output.path,
      ]);
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode) || !await output.exists()) {
        final logs = await session.getOutput();
        AppLogger.log(
          _logTag,
          'retell review compression failed: returnCode=$returnCode '
          'source=${p.basename(source.path)} logs=${logs ?? ''}',
        );
        await _deleteIfExists(output);
        return false;
      }
      return true;
    } catch (error, stackTrace) {
      AppLogger.log(
        _logTag,
        'retell review compression exception: '
        'source=${p.basename(source.path)} error=$error stack=$stackTrace',
      );
      await _deleteIfExists(output);
      return false;
    }
  }

  Future<void> _deleteIfExists(File file) async {
    if (!await file.exists()) return;
    try {
      await file.delete();
    } catch (_) {}
  }
}

/// 多音轨视频优先德语：返回 `-map` 用的 `0:<streamIndex>`；探测不到回退 `0:a:0`。
///
/// 供转录、剪辑、波形、Anki 原声裁剪等所有 FFmpeg 音频读取入口共用，保证
/// 多语言视频（如 eng + deu 双音轨）各功能都取同一条德语轨。
Future<String> preferredAudioMapForPath(String path) async {
  final tracks = await probeAudioTracks(path);
  final preferred = selectPreferredAudioTrack(tracks);
  if (preferred == null) return '0:a:0';
  if (tracks.length > 1) {
    AppLogger.log(
      'AudioTranscode',
      'multi audio tracks=${tracks.length} pick=0:${preferred.streamIndex} '
          'lang=${preferred.language ?? '-'}',
    );
  }
  return '0:${preferred.streamIndex}';
}
