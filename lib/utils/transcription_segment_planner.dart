// 长音频自动分段转录的时间轴规划。
//
// 纯计算逻辑：按实际音频时长与远程单片限制（时长 + 字节）计算分片范围，
// 不依赖 ffmpeg/IO，便于单元测试与边界回归。
import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';

/// 单个转录分片在原始音频时间轴上的范围（毫秒精度）。
class TranscriptionSegmentRange {
  /// 分片序号（从 0 开始，按时间顺序递增）。
  final int index;

  /// 分片开始时间（毫秒，含）。
  final int startMs;

  /// 分片结束时间（毫秒，不含）。
  final int endMs;

  const TranscriptionSegmentRange({
    required this.index,
    required this.startMs,
    required this.endMs,
  });

  Duration get start => Duration(milliseconds: startMs);

  Duration get end => Duration(milliseconds: endMs);

  Duration get duration => Duration(milliseconds: endMs - startMs);

  /// 提交给后端的整秒时长：向上取整，避免服务端按整数秒校验时误判超限。
  int get durationSeconds => (duration.inMilliseconds / 1000).ceil();

  @override
  String toString() =>
      'TranscriptionSegmentRange(index: $index, startMs: $startMs, endMs: $endMs)';
}

/// 分片规划器。
class TranscriptionSegmentPlanner {
  /// 上传用 16kHz/48kbps 单声道 AAC 的保守字节速率估算（字节/秒）。
  ///
  /// 48kbps 理论值 6000 B/s，额外预留 m4a 容器与首尾开销，确保按字节上限
  /// 估算出的分片时长不会在正常编码下超限；编码后的实际文件字节数仍会
  /// 逐片复核，超出时继续细分。
  static const int defaultEstimatedBytesPerSecond = 7000;

  /// 按实际总时长与单片限制规划分片。
  ///
  /// 每片同时满足：
  /// - 时长不超过 [maxDurationSeconds]；
  /// - 按 [estimatedBytesPerSecond] 估算的压缩后字节数不超过 [maxUploadBytes]。
  ///
  /// 采用均分而不是「前 N-1 片满长 + 末尾残余」：当实际时长刚好略超限制时，
  /// 避免产生不足一秒的碎片；所有分片首尾相接且完整覆盖 [duration]。
  static List<TranscriptionSegmentRange> plan({
    required Duration duration,
    required int maxDurationSeconds,
    required int maxUploadBytes,
    int estimatedBytesPerSecond = defaultEstimatedBytesPerSecond,
  }) {
    if (maxDurationSeconds <= 0) {
      throw ArgumentError.value(
        maxDurationSeconds,
        'maxDurationSeconds',
        'must be positive',
      );
    }
    if (maxUploadBytes <= 0) {
      throw ArgumentError.value(
        maxUploadBytes,
        'maxUploadBytes',
        'must be positive',
      );
    }
    if (estimatedBytesPerSecond <= 0) {
      throw ArgumentError.value(
        estimatedBytesPerSecond,
        'estimatedBytesPerSecond',
        'must be positive',
      );
    }

    final totalMs = duration.inMilliseconds;
    if (totalMs <= 0) return const [];

    final durationLimitMs = maxDurationSeconds * 1000;
    final bytesLimitedSeconds = math.max(
      1,
      maxUploadBytes ~/ estimatedBytesPerSecond,
    );
    final bytesLimitMs = bytesLimitedSeconds * 1000;
    final limitMs = math.min(durationLimitMs, bytesLimitMs);

    final segmentCount = (totalMs / limitMs).ceil();
    final balancedMs = (totalMs / segmentCount).ceil();

    final ranges = <TranscriptionSegmentRange>[];
    var startMs = 0;
    for (var i = 0; i < segmentCount; i++) {
      final endMs = i == segmentCount - 1
          ? totalMs
          : math.min(totalMs, startMs + balancedMs);
      if (endMs > startMs) {
        ranges.add(
          TranscriptionSegmentRange(
            index: ranges.length,
            startMs: startMs,
            endMs: endMs,
          ),
        );
      }
      startMs = endMs;
    }
    return ranges;
  }

  /// 为分片生成稳定的上传/字幕缓存标识。
  ///
  /// 服务端以 sha256 + 语言 + 合并开关缓存字幕与去重上传对象。长音频按
  /// 分片范围派生 64 位十六进制 key，同素材同范围可跨设备命中缓存，
  /// 不会与整段音频的原始 sha 冲突。
  static String cacheSha256({
    required String parentSha256,
    required TranscriptionSegmentRange range,
  }) {
    final digest = sha256.convert(
      utf8.encode(
        'transcription-segment-v1|$parentSha256|'
        '${range.startMs}|${range.endMs}',
      ),
    );
    return digest.toString();
  }
}
