import 'dart:collection';

import 'package:ffmpeg_kit_flutter_new_min/ffprobe_kit.dart';
import 'package:path/path.dart' as p;
import 'package:universal_io/io.dart';

import '../../services/app_logger.dart';
import '../../utils/transcription_segment_planner.dart';
import 'audio_transcode_service.dart';

/// 分段准备的失败类型。
enum TranscriptionSegmentFailure {
  /// 调用方取消（任务状态已由取消入口重置，不应再标记失败）。
  cancelled,

  /// 无法读取实际音频时长。
  probeFailed,

  /// ffmpeg 分段压缩失败。
  compression,

  /// 即使继续细分仍无法满足单片字节上限。
  compressedFileTooLarge,
}

/// 分段准备失败。
class TranscriptionSegmentException implements Exception {
  final TranscriptionSegmentFailure failure;

  const TranscriptionSegmentException(this.failure);

  @override
  String toString() => 'TranscriptionSegmentException(${failure.name})';
}

/// 已压缩、可直接上传的分片。
class PreparedTranscriptionSegment {
  final TranscriptionSegmentRange range;

  /// 压缩后的临时 m4a 绝对路径。
  final String filePath;

  /// 压缩后字节数（已校验不超过单片上限）。
  final int fileSize;

  const PreparedTranscriptionSegment({
    required this.range,
    required this.filePath,
    required this.fileSize,
  });
}

/// 一次分段准备的结果。
class PreparedTranscriptionAudio {
  /// 实际音频时长（来自 ffprobe，而非素材库里的元数据）。
  final Duration actualDuration;

  /// 按时间顺序排列、已压缩并校验字节上限的分片。
  final List<PreparedTranscriptionSegment> segments;

  const PreparedTranscriptionAudio({
    required this.actualDuration,
    required this.segments,
  });
}

/// 通过 ffprobe 读取实际音频时长。
///
/// 多音轨容器优先取德语轨（与抽音轨/压缩共用选轨规则）；读不到所选音轨
/// 时长时回退容器时长。任何失败返回 null，由调用方决定回退逻辑。
Future<Duration?> probeAudioDurationForTranscription(String mediaPath) async {
  try {
    final session = await FFprobeKit.getMediaInformation(mediaPath);
    final information = session.getMediaInformation();
    if (information == null) return null;

    final streams = information.getStreams();
    final tracks = <AudioTrackInfo>[];
    var ordinal = 0;
    for (final stream in streams) {
      if (stream.getType() != 'audio') continue;
      final index = stream.getIndex();
      if (index == null || index < 0) continue;
      final tags = stream.getTags();
      tracks.add(
        AudioTrackInfo(
          streamIndex: index,
          ordinal: ordinal,
          language: tags?['language']?.toString().trim(),
          title: tags?['title']?.toString().trim(),
        ),
      );
      ordinal += 1;
    }
    final preferred = selectPreferredAudioTrack(tracks);

    double? preferredSeconds;
    if (preferred != null) {
      for (final stream in streams) {
        if (stream.getType() != 'audio') continue;
        if (stream.getIndex() != preferred.streamIndex) continue;
        preferredSeconds = double.tryParse(
          stream.getStringProperty('duration') ?? '',
        );
        break;
      }
    }
    final containerSeconds = double.tryParse(information.getDuration() ?? '');
    final seconds = preferredSeconds ?? containerSeconds;
    if (seconds == null || !seconds.isFinite || seconds <= 0) return null;
    return Duration(milliseconds: (seconds * 1000).round());
  } catch (_) {
    return null;
  }
}

/// 长音频/视频转录的自动分段器。
///
/// 用 ffprobe 读取实际音频时间，按远程单片时长/字节限制规划分片，再逐片
/// 调用 [AudioTranscodeService] 压缩为 16kHz/48kbps m4a。每片压缩完成后
/// 复核实际字节数，仍超限时按时间中点继续细分，直到每片满足字节上限。
class TranscriptionAudioSegmenter {
  TranscriptionAudioSegmenter({
    AudioTranscodeService? transcodeService,
    Future<Duration?> Function(String mediaPath)? durationProbe,
  }) : _transcodeService = transcodeService ?? AudioTranscodeService(),
       _durationProbe = durationProbe ?? probeAudioDurationForTranscription;

  final AudioTranscodeService _transcodeService;
  final Future<Duration?> Function(String mediaPath) _durationProbe;

  static const _logTag = 'TranscriptionSegment';

  /// 探测实际音频时长；失败返回 null。
  Future<Duration?> probeDuration(String mediaPath) async {
    try {
      final duration = await _durationProbe(mediaPath);
      if (duration == null || duration <= Duration.zero) return null;
      return duration;
    } catch (_) {
      return null;
    }
  }

  /// 把 [sourcePath] 按实际时长与限制切成已压缩分片，写入 [outputDir]。
  ///
  /// [knownDuration] 已有 ffprobe 结果时可传入，避免重复探测；为空时现场探测。
  /// [isCancelled] 在每个分段边界与压缩完成后检查；取消会抛出
  /// [TranscriptionSegmentFailure.cancelled] 并删除本次已生成的分片。
  /// [onProgress] 汇报已准备分片数与当前总片数（细分时总数会增加）。
  Future<PreparedTranscriptionAudio> prepare({
    required String sourcePath,
    required Directory outputDir,
    required int maxDurationSeconds,
    required int maxUploadBytes,
    required bool Function() isCancelled,
    Duration? knownDuration,
    void Function(int completed, int total)? onProgress,
  }) async {
    void checkCancelled() {
      if (isCancelled()) {
        throw const TranscriptionSegmentException(
          TranscriptionSegmentFailure.cancelled,
        );
      }
    }

    checkCancelled();
    var actualDuration = knownDuration;
    if (actualDuration == null || actualDuration <= Duration.zero) {
      actualDuration = await probeDuration(sourcePath);
    }
    checkCancelled();
    if (actualDuration == null || actualDuration <= Duration.zero) {
      throw const TranscriptionSegmentException(
        TranscriptionSegmentFailure.probeFailed,
      );
    }

    final planned = TranscriptionSegmentPlanner.plan(
      duration: actualDuration,
      maxDurationSeconds: maxDurationSeconds,
      maxUploadBytes: maxUploadBytes,
    );
    if (planned.isEmpty) {
      throw const TranscriptionSegmentException(
        TranscriptionSegmentFailure.probeFailed,
      );
    }

    await outputDir.create(recursive: true);
    final queue = Queue<({int startMs, int endMs})>.of(
      planned.map((range) => (startMs: range.startMs, endMs: range.endMs)),
    );
    final createdFiles = <File>[];
    final prepared = <PreparedTranscriptionSegment>[];
    onProgress?.call(0, queue.length);

    try {
      while (queue.isNotEmpty) {
        checkCancelled();
        final work = queue.removeFirst();
        final rangeMs = work.endMs - work.startMs;
        final output = File(
          p.join(
            outputDir.path,
            'segment_${prepared.length}_${work.startMs}_${work.endMs}.m4a',
          ),
        );
        createdFiles.add(output);
        final ok = await _transcodeService.transcodeRangeForTranscriptionUpload(
          source: File(sourcePath),
          output: output,
          startMs: work.startMs,
          durationMs: rangeMs,
        );
        checkCancelled();
        if (!ok) {
          throw const TranscriptionSegmentException(
            TranscriptionSegmentFailure.compression,
          );
        }
        final fileSize = await output.length();
        if (fileSize > maxUploadBytes) {
          await _deleteQuietly(output);
          createdFiles.remove(output);
          if (rangeMs <= 1000) {
            throw const TranscriptionSegmentException(
              TranscriptionSegmentFailure.compressedFileTooLarge,
            );
          }
          final midMs = work.startMs + rangeMs ~/ 2;
          // 保持时间顺序：先处理前半段，再处理后半段。
          queue.addFirst((startMs: midMs, endMs: work.endMs));
          queue.addFirst((startMs: work.startMs, endMs: midMs));
          onProgress?.call(prepared.length, prepared.length + queue.length);
          AppLogger.log(
            _logTag,
            '分片超出字节上限，继续细分 range='
            '${work.startMs}-${work.endMs} size=$fileSize '
            'max=$maxUploadBytes',
          );
          continue;
        }
        final range = TranscriptionSegmentRange(
          index: prepared.length,
          startMs: work.startMs,
          endMs: work.endMs,
        );
        prepared.add(
          PreparedTranscriptionSegment(
            range: range,
            filePath: output.path,
            fileSize: fileSize,
          ),
        );
        onProgress?.call(prepared.length, prepared.length + queue.length);
      }
    } catch (_) {
      for (final file in createdFiles) {
        await _deleteQuietly(file);
      }
      rethrow;
    }

    AppLogger.log(
      _logTag,
      '分段准备完成 durationMs=${actualDuration.inMilliseconds} '
      'segments=${prepared.length} maxDurationSeconds=$maxDurationSeconds '
      'maxUploadBytes=$maxUploadBytes',
    );
    return PreparedTranscriptionAudio(
      actualDuration: actualDuration,
      segments: prepared,
    );
  }

  Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}
