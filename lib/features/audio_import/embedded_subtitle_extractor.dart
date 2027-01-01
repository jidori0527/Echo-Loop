import 'package:ffmpeg_kit_flutter_new_min/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/return_code.dart';
import 'package:ffmpeg_kit_flutter_new_min/stream_information.dart';
import 'package:path/path.dart' as p;
import 'package:universal_io/io.dart';
import 'package:uuid/uuid.dart';

import '../../services/app_logger.dart';
import '../../utils/app_data_dir.dart';
import '../../utils/embedded_subtitle_tracks.dart';

/// 选出要自动提取的德语内嵌字幕轨，返回其在媒体文件中的流序号；没有德语轨时返回 null。
///
/// 只考虑可转 SRT 的文本字幕：跳过图片字幕与仅含少量外语对白的强制字幕。
/// 语言标记 `de`/`deu`/`ger`/`de-AT`/`de-CH` 均视为德语；没有德语轨时不
/// 自动套用英语或未标注字幕（手动提取与 AI 转录仍然保留）。
int? selectEmbeddedSubtitleStream(List<StreamInformation> streams) {
  for (final stream in streams) {
    if (stream.getType() != 'subtitle') continue;
    if (!isTextSubtitleCodec(stream.getCodec() ?? '')) continue;
    if (isForcedSubtitleDisposition(stream.getProperty('disposition'))) {
      continue;
    }
    final language = stream.getTags()?['language'];
    if (language is String && isGermanLanguageCode(language)) {
      return stream.getIndex();
    }
  }
  return null;
}

String _describeStream(StreamInformation stream) =>
    '${stream.getIndex()}:${stream.getCodec()}'
    '/${stream.getTags()?['language'] ?? 'und'}'
    '${isForcedSubtitleDisposition(stream.getProperty('disposition')) ? '/forced' : ''}';

/// 从音视频文件中提取内嵌的文本字幕轨。
class EmbeddedSubtitleExtractor {
  const EmbeddedSubtitleExtractor();

  static const _logTag = 'EmbeddedSubtitle';

  /// 返回 [mediaPath]（绝对路径）内嵌德语字幕的 SRT 文本；没有德语文本字幕轨时返回 null。
  ///
  /// 读取媒体信息或 FFmpeg 转换失败时抛 [StateError]。
  Future<String?> extractSrt(String mediaPath) async {
    final fileName = p.basename(mediaPath);
    final probe = await FFprobeKit.getMediaInformation(mediaPath);
    final information = probe.getMediaInformation();
    if (information == null) {
      throw StateError('读取媒体信息失败 logs=${await probe.getOutput() ?? ''}');
    }
    final streams = information.getStreams();
    final streamIndex = selectEmbeddedSubtitleStream(streams);
    final subtitleStreams = [
      for (final stream in streams)
        if (stream.getType() == 'subtitle') _describeStream(stream),
    ];
    AppLogger.log(
      _logTag,
      '探测完成 文件=$fileName 字幕轨=${subtitleStreams.length} '
      '选中=${streamIndex ?? '无'} 详情=$subtitleStreams',
    );
    if (streamIndex == null) return null;

    final dataDir = await getAppDataDirectory();
    final tmpDir = Directory(p.join(dataDir.path, 'tmp', 'embedded_subtitle'));
    await tmpDir.create(recursive: true);
    final output = File(p.join(tmpDir.path, '${const Uuid().v4()}.srt'));
    try {
      final session = await FFmpegKit.executeWithArguments([
        '-nostdin',
        '-y',
        '-loglevel',
        'error',
        '-i',
        mediaPath,
        '-map',
        '0:$streamIndex',
        // text 编码器只输出纯文本；srt 编码器会把字体、位置等样式写成标签。
        '-c:s',
        'text',
        '-f',
        'srt',
        output.path,
      ]);
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        throw StateError(
          '提取字幕轨失败 轨道=$streamIndex returnCode=$returnCode '
          'logs=${await session.getOutput() ?? ''}',
        );
      }
      final srt = await output.readAsString();
      AppLogger.log(
        _logTag,
        '提取完成 文件=$fileName 轨道=$streamIndex 字符数=${srt.length}',
      );
      return srt;
    } finally {
      if (await output.exists()) await output.delete();
    }
  }
}
