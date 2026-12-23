/// gaud：字幕编辑器区间播放测试的真实位置观测与核对工具。
///
/// 只服务于 `integration_test/subtitle_editor_media_kit_audio_test.dart`。
/// 区间播放的 `区间播放 started` 日志在 `playing` 事件到达瞬间读取
/// `_backend.position`，而 media_kit 的 `state.position` 由异步 `time-pos`
/// 属性事件更新，可能仍停留在上一段播放的位置；因此测试不把那条瞬时日志
/// 快照当作起播位置证据，而是订阅真实位置流并按就绪条件轮询。
library;

/// 带时间戳的真实播放位置采样。时间戳来自单调时钟，避免墙钟跳变影响时长。
class RangePositionSample {
  const RangePositionSample({required this.at, required this.position});

  final Duration at;
  final Duration position;
}

/// 带时间戳的真实播放态变化。
class RangePlayingSample {
  const RangePlayingSample({required this.at, required this.isPlaying});

  final Duration at;
  final bool isPlaying;
}

/// 区间播放的真实就绪结果：起播位置与就绪时刻。
class RangeReadyState {
  const RangeReadyState({required this.observedStart, required this.readyAt});

  /// 就绪时观测到的真实播放位置（应落在区间起点容差内）。
  final Duration observedStart;

  /// 就绪时刻：位置已落在起点容差内且播放器进入播放态。
  final Duration readyAt;
}

/// 一次区间播放从真实就绪到自然停止的观测结果。
class RangePlaybackObservation {
  const RangePlaybackObservation({
    required this.targetStart,
    required this.targetEnd,
    required this.observedStart,
    required this.readyAt,
    required this.endPosition,
    required this.endedAt,
  });

  final Duration targetStart;
  final Duration targetEnd;

  /// 就绪时观测到的真实播放位置。
  final Duration observedStart;

  /// 真实就绪时刻。
  final Duration readyAt;

  /// 自然停止后读到的真实播放位置。
  final Duration endPosition;

  /// 自然停止时刻（播放态变为 false 的采样时间）。
  final Duration endedAt;

  /// 从真实就绪到自然停止的耗时。
  Duration get elapsed => endedAt - readyAt;
}

/// 位置是否落在区间起点的容差窗口内。
bool isRangeStartPosition(
  Duration position,
  Duration targetStart,
  int toleranceMs,
) {
  return (position - targetStart).inMilliseconds.abs() <= toleranceMs;
}

/// 位置是否落在区间终点的容差窗口内。
bool isRangeEndPosition(
  Duration position,
  Duration targetEnd,
  int toleranceMs,
) {
  return (position - targetEnd).inMilliseconds.abs() <= toleranceMs;
}

/// 实际播放耗时是否接近理论耗时（允许 [toleranceMs] 的偏差）。
bool isRangeDurationReasonable(
  Duration elapsed,
  int expectedElapsedMs,
  int toleranceMs,
) {
  return (elapsed.inMilliseconds - expectedElapsedMs).abs() <= toleranceMs;
}

/// 在 [since] 之后的位置采样里找出第一条落在起点容差窗口内的记录。
///
/// [since] 之前的采样属于上一段播放或定位前残留，不能作为本次起播证据。
RangePositionSample? findRangeReadySample({
  required List<RangePositionSample> samples,
  required Duration since,
  required Duration targetStart,
  required int toleranceMs,
}) {
  for (final sample in samples) {
    if (sample.at < since) continue;
    if (isRangeStartPosition(sample.position, targetStart, toleranceMs)) {
      return sample;
    }
  }
  return null;
}

/// 在 [since] 之后的播放态变化里找出第一条目标状态的时间。
Duration? findPlayingChange({
  required List<RangePlayingSample> samples,
  required Duration since,
  required bool isPlaying,
}) {
  for (final sample in samples) {
    if (sample.at < since) continue;
    if (sample.isPlaying == isPlaying) return sample.at;
  }
  return null;
}

/// 在 [after] 之后找出播放在自然停止时刻（播放态变为 false 的第一条事件）。
Duration? findPlaybackStop({
  required List<RangePlayingSample> samples,
  required Duration after,
}) {
  return findPlayingChange(samples: samples, since: after, isPlaying: false);
}
