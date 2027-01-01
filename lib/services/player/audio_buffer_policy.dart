/// 音频输出缓冲策略：按历史断音次数在 50→120ms 阶梯上自适应。
///
/// 为什么需要这层策略：学习页逐句播放靠 mpv 的原生终点裁切句尾，音频输出
/// 缓冲越小，句尾被丢掉的越少（德语词尾 [ə]/[ɐ] 等弱读音尤其明显），所以默认
/// 取 50ms。但 50ms 在蓝牙耳机、慢设备或系统调度抖动时会 underrun（断音、
/// 爆音）。mpv 的 `audio-buffer` 只在音频输出初始化时读取，open 之后再设置
/// 无效，因此只能在「下一次 open」时加宽：用持久化的断音历史决定下一次 open
/// 的缓冲，既保住历史为 0 时 50ms 的句尾精度，又让确有断音的设备逐级放宽到
/// 120ms。检测器只负责判定「位置停住」，不碰播放器，便于单测。
library;

/// 缓冲阶梯（毫秒）：0 次断音 50ms，1 次 80ms，2 次 100ms，3 次及以上 120ms。
const List<int> audioOutputBufferLadderMs = <int>[50, 80, 100, 120];

/// 断音历史计数的 SharedPreferences 键。
const String audioBufferUnderrunsStorageKey = 'media_audio_buffer_underruns';

/// 断音历史上限，与缓冲阶梯最后一档对齐；超过后不再增长。
const int maxAudioBufferUnderruns = 3;

/// 按历史断音次数选取本次 open 的音频输出缓冲。
///
/// 负数或未读到历史一律按 0 处理（50ms），保证默认行为不变；超过上限按
/// 最后一档处理，避免无意义地继续加宽。
Duration bufferForUnderruns(int underruns) {
  final int index;
  if (underruns <= 0) {
    index = 0;
  } else if (underruns >= audioOutputBufferLadderMs.length) {
    index = audioOutputBufferLadderMs.length - 1;
  } else {
    index = underruns;
  }
  return Duration(milliseconds: audioOutputBufferLadderMs[index]);
}

/// 播放卡顿（underrun）检测器。
///
/// 只在「正在播放」且位置连续冻结时判定：解码/音频输出断供时，播放位置会
/// 停在同一毫秒上等待输出恢复。判据取 600ms + 至少 3 次采样，是因为位置流
/// 的采样间隔并不固定（media_kit 在属性变化时才推）：单次采样间隔偏大只是
/// 调度抖动，连续多次采样都停住才说明音频输出真的断供；600ms 远大于蓝牙
/// 链路的正常输出延迟，又短到能在一次句子播放内被发现并计入历史。
///
/// 时钟由外部注入，测试可以用假时间推进而不真实等待；播放器状态由调用方
/// 在每次采样时传入，检测器本身不订阅任何流。
class AudioUnderrunDetector {
  AudioUnderrunDetector({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  /// 位置连续冻结多久记为一次断音。
  static const stallThreshold = Duration(milliseconds: 600);

  /// 判定冻结至少需要的采样次数，过滤单次间隔抖动。
  static const minStallSamples = 3;

  /// open 后的起播宽限期：此时位置流可能还没真正起步，不计断音。
  static const openGrace = Duration(milliseconds: 400);

  final DateTime Function() _clock;

  Duration? _anchorPosition;
  DateTime? _anchorAt;
  int _frozenSamples = 0;
  bool _reportedInStall = false;
  DateTime? _graceUntil;

  /// 打开新媒体后调用：重置锚点并开启起播宽限期。
  void onOpen() {
    final now = _clock();
    _reset(now);
    _graceUntil = now.add(openGrace);
  }

  /// 定位或换媒体后调用：seek 会让位置跳变，不能算作「未前进」。
  void onSeek() {
    _reset(_clock());
  }

  /// 暂停后调用：暂停期间位置本来就不动，恢复播放必须重新锚定。
  void onPause() {
    _reset(_clock());
  }

  /// 喂入一次位置采样；本次采样构成一次新的断音时返回 true。
  ///
  /// 同一个冻结区间只回报一次，位置重新推进后才可能再次计数，避免位置流
  /// 采样频率把一次断音放大成多次。
  bool onPositionSample(Duration position, {required bool isPlaying}) {
    final now = _clock();
    if (!isPlaying) {
      // 暂停/停止时位置冻结是预期行为，不是断音。
      _reset(now);
      return false;
    }
    final graceUntil = _graceUntil;
    if (graceUntil != null) {
      if (now.isBefore(graceUntil)) {
        // 宽限期内只跟随位置重锚，不累计冻结时长。
        _anchorTo(position, now);
        return false;
      }
      _graceUntil = null;
    }
    final anchor = _anchorPosition;
    if (anchor == null || position != anchor) {
      // 前进（或 seek/循环造成的跳变）都视为音频输出仍在供数。
      _anchorTo(position, now);
      return false;
    }
    _frozenSamples += 1;
    final anchorAt = _anchorAt;
    if (_reportedInStall || anchorAt == null) return false;
    if (_frozenSamples < minStallSamples) return false;
    if (now.difference(anchorAt) < stallThreshold) return false;
    _reportedInStall = true;
    return true;
  }

  void _anchorTo(Duration position, DateTime now) {
    _anchorPosition = position;
    _anchorAt = now;
    _frozenSamples = 0;
    _reportedInStall = false;
  }

  void _reset(DateTime now) {
    _anchorPosition = null;
    _anchorAt = now;
    _frozenSamples = 0;
    _reportedInStall = false;
  }
}
