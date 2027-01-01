import 'dart:io';

import 'package:ffmpeg_kit_flutter_new_min/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/return_code.dart';
import 'package:path/path.dart' as p;

import '../utils/app_data_dir.dart';
import '../utils/embedded_subtitle_tracks.dart';
import '../utils/subtitle_dialogue_dash.dart';

export '../utils/embedded_subtitle_tracks.dart'
    show isForcedSubtitleDisposition, isGermanLanguageCode, isTextSubtitleCodec;

/// 容器内嵌字幕轨（区别于外挂 srt/ass 文件）。
class EmbeddedSubtitleTrack {
  const EmbeddedSubtitleTrack({
    required this.streamIndex,
    required this.subtitleOrdinal,
    required this.codec,
    this.language,
    this.title,
    bool forced = false,
    bool? isForced,
  }) : forced = isForced ?? forced,
       isForced = isForced ?? forced;

  /// ffprobe 的全局 stream index，`-map 0:<index>` 用它。
  final int streamIndex;

  /// 在字幕流中的序号（第几个字幕轨），仅用于日志。
  final int subtitleOrdinal;

  final String codec;

  /// 流标签里的语言代码，原样保留（ISO 639-1/2，如 `ger`/`deu`/`de`/`eng`）。
  final String? language;

  /// 流标签里的标题（如 `German SDH`），可能为 null。
  final String? title;

  /// 是否为 only-forced 强制字幕轨（[forced] 是同一含义的简写）。
  final bool forced;

  /// 是否为 only-forced 强制字幕轨。
  final bool isForced;

  bool get isText => isTextSubtitleCodec(codec);
}

/// 列出手动提取可选的文本字幕轨：跳过图片字幕（PGS/DVD/DVB）与强制字幕，
/// 德语轨排在前面，其余保持原有顺序。
///
/// 手动提取允许用户在没有德语轨时选择其它语言的文本轨；自动导入不使用
/// 这个列表，仍只提取德语轨。
List<EmbeddedSubtitleTrack> selectManualTextTracks(
  List<EmbeddedSubtitleTrack> tracks,
) {
  final german = <EmbeddedSubtitleTrack>[];
  final others = <EmbeddedSubtitleTrack>[];
  for (final track in tracks) {
    if (!track.isText || track.isForced) continue;
    if (isGermanLanguageCode(track.language)) {
      german.add(track);
    } else {
      others.add(track);
    }
  }
  return [...german, ...others];
}

/// 选择优先提取的文本字幕轨（手动提取仍需保留非德语文本轨兜底，
/// 由用户主动触发时降级顺序：德语文本轨 > 第一条非强制文本轨 > null）。
///
/// 图片字幕（PGS/DVD/DVB）与强制字幕始终跳过。
EmbeddedSubtitleTrack? selectPreferredTextTrack(
  List<EmbeddedSubtitleTrack> tracks,
) {
  final candidates = selectManualTextTracks(tracks);
  return candidates.isEmpty ? null : candidates.first;
}

/// 读取流标签字段，trim 后为空视为未标注。
String? _normalizeTagValue(dynamic value) {
  final text = value?.toString();
  if (text == null) return null;
  final trimmed = text.trim();
  return trimmed.isEmpty ? null : trimmed;
}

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
      final tags = stream.getTags();
      tracks.add(
        EmbeddedSubtitleTrack(
          streamIndex: index,
          subtitleOrdinal: subtitleOrdinal,
          codec: (stream.getCodec() ?? '').toLowerCase(),
          language: _normalizeTagValue(tags?['language']),
          title: _normalizeTagValue(tags?['title']),
          isForced: isForcedSubtitleDisposition(
            stream.getProperty('disposition'),
          ),
        ),
      );
      subtitleOrdinal += 1;
    }
    return tracks;
  }

  /// 提取优先文本字幕轨（德语优先）并返回 SRT 文本。
  ///
  /// [cacheKey] 用于临时文件名（音频 id），提取完成后临时文件即删除。
  Future<String> extractTextTrack(String mediaPath, {String? cacheKey}) async {
    final tracks = await probe(mediaPath);
    if (tracks.isEmpty) {
      throw const EmbeddedSubtitleException('no-track');
    }
    final textTrack = selectPreferredTextTrack(tracks);
    if (textTrack == null) {
      throw EmbeddedSubtitleException(
        'no-text-track',
        detail: tracks.map((t) => t.codec).join(','),
      );
    }
    return extractTrackSrt(mediaPath, textTrack, cacheKey: cacheKey);
  }

  /// 提取指定字幕轨为 SRT 文本。
  ///
  /// 调用方已通过 [probe] 拿到轨道时使用，避免再次执行 ffprobe；手动选择
  /// 字幕轨的流程复用同一次探测结果。
  Future<String> extractTrackSrt(
    String mediaPath,
    EmbeddedSubtitleTrack track, {
    String? cacheKey,
  }) async {
    if (!track.isText) {
      throw EmbeddedSubtitleException('no-text-track', detail: track.codec);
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
      '0:${track.streamIndex}',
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
    // 影视字幕的行首 "- " 是对白标记，不是正文；入库前去掉。
    final srt = stripDialogueDashPrefix(await output.readAsString());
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
