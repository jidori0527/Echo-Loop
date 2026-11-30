import 'dart:io';

import 'package:ffmpeg_kit_flutter_new_min/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/return_code.dart';
import 'package:path/path.dart' as p;

import '../utils/app_data_dir.dart';

/// 容器内嵌字幕轨（区别于外挂 srt/ass 文件）。
class EmbeddedSubtitleTrack {
  const EmbeddedSubtitleTrack({
    required this.streamIndex,
    required this.subtitleOrdinal,
    required this.codec,
  });

  /// ffprobe 的全局 stream index，`-map 0:<index>` 用它。
  final int streamIndex;

  /// 在字幕流中的序号（第几个字幕轨），仅用于日志。
  final int subtitleOrdinal;

  final String codec;

  bool get isText => isTextSubtitleCodec(codec);
}

/// 可直接转成文本 SRT 的字幕编码；图片字幕（PGS/DVD/DVB）不在其中。
const Set<String> _textSubtitleCodecs = {
  'subrip',
  'srt',
  'ass',
  'ssa',
  'webvtt',
  'mov_text',
  'text',
  'microdvd',
  'subviewer',
  'subviewer1',
  'sami',
  'realtext',
  'jacosub',
  'mpl2',
  'pjs',
  'vplayer',
  'stl',
};

/// 判断字幕编码是否属于文本字幕（可无损转 SRT）。
bool isTextSubtitleCodec(String codec) =>
    _textSubtitleCodecs.contains(codec.trim().toLowerCase());

/// 内嵌字幕提取失败。
class EmbeddedSubtitleException implements Exception {
  const EmbeddedSubtitleException(this.kind, {this.detail});

  /// no-track / no-text-track / probe-failed / extract-failed / empty-output
  final String kind;
  final String? detail;

  @override
  String toString() =>
      'EmbeddedSubtitleException($kind${detail == null ? '' : ': $detail'})';
}

/// 从视频容器里提取内嵌文本字幕并转成 SRT。
///
/// mkvs 常见内嵌 ass/subrip/stl 字幕；这些能直接转 SRT。PGS/DVD/DVB 是图片
/// 字幕，FFmpeg 无法转文本，会以 no-text-track 失败，UI 需给出明确提示。
class EmbeddedSubtitleExtractor {
  const EmbeddedSubtitleExtractor();

  /// 列出视频里的所有字幕轨。
  Future<List<EmbeddedSubtitleTrack>> probe(String mediaPath) async {
    final session = await FFprobeKit.getMediaInformation(mediaPath);
    final information = session.getMediaInformation();
    if (information == null) {
      throw EmbeddedSubtitleException(
        'probe-failed',
        detail: await session.getOutput(),
      );
    }
    final tracks = <EmbeddedSubtitleTrack>[];
    var subtitleOrdinal = 0;
    for (final stream in information.getStreams()) {
      if (stream.getType() != 'subtitle') continue;
      final index = stream.getIndex();
      if (index == null || index < 0) continue;
      tracks.add(
        EmbeddedSubtitleTrack(
          streamIndex: index,
          subtitleOrdinal: subtitleOrdinal,
          codec: (stream.getCodec() ?? '').toLowerCase(),
        ),
      );
      subtitleOrdinal += 1;
    }
    return tracks;
  }

  /// 提取第一条文本字幕轨并返回 SRT 文本。
  ///
  /// [cacheKey] 用于临时文件名（音频 id），提取完成后临时文件即删除。
  Future<String> extractTextTrack(String mediaPath, {String? cacheKey}) async {
    final tracks = await probe(mediaPath);
    if (tracks.isEmpty) {
      throw const EmbeddedSubtitleException('no-track');
    }
    EmbeddedSubtitleTrack? textTrack;
    for (final track in tracks) {
      if (track.isText) {
        textTrack = track;
        break;
      }
    }
    if (textTrack == null) {
      throw EmbeddedSubtitleException(
        'no-text-track',
        detail: tracks.map((t) => t.codec).join(','),
      );
    }

    final cacheRoot = await resolveAppCacheDirectory();
    final outputDir = Directory(p.join(cacheRoot.path, 'embedded_subtitles'));
    if (!await outputDir.exists()) {
      await outputDir.create(recursive: true);
    }
    final safeKey =
        (cacheKey ?? DateTime.now().microsecondsSinceEpoch.toString())
            .replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');
    final outputPath = p.join(outputDir.path, '$safeKey.srt');
    final output = File(outputPath);
    if (await output.exists()) await output.delete();

    final session = await FFmpegKit.executeWithArguments([
      '-nostdin',
      '-y',
      '-loglevel',
      'error',
      '-i',
      mediaPath,
      '-map',
      '0:${textTrack.streamIndex}',
      '-c:s',
      'srt',
      outputPath,
    ]);
    final returnCode = await session.getReturnCode();
    if (!ReturnCode.isSuccess(returnCode)) {
      await _deleteIfExists(output);
      throw EmbeddedSubtitleException(
        'extract-failed',
        detail: await session.getOutput(),
      );
    }
    if (!await output.exists()) {
      throw const EmbeddedSubtitleException('empty-output');
    }
    final srt = await output.readAsString();
    await _deleteIfExists(output);
    if (srt.trim().isEmpty) {
      throw const EmbeddedSubtitleException('empty-output');
    }
    return srt;
  }

  Future<void> _deleteIfExists(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}
