/// 轻量能量 VAD（替代 Silero + onnxruntime）。
///
/// 为什么不沿用上游的 SileroVadModel：它把 `flutter_onnxruntime` 静态链进
/// Runner，iOS 包体 +35 MB（实测 Runner 31.8→66.6 MB），把删掉 sherpa 的收益
/// 完全抵消。德语版只需要「有没有人说话 + 句尾静音」这两件事，用逐帧 RMS 配合
/// 自适应噪声地板足够，且零原生依赖。
///
/// 接口与 [VadModel] 完全一致：`init/dispose` 都是空操作，`reset` 清空滑窗并
/// 恢复初始地板，`predict` 返回 0..1 的语音概率，供 `SpeechVadPipeline` 用同一套
/// 阈值（0.5/0.35）判定。
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'vad_model.dart';

class EnergyVadModel implements VadModel {
  EnergyVadModel({double noiseFloor = 0.004, this.sensitivity = 3.0})
    : _initialNoiseFloor = noiseFloor,
      noiseFloor = noiseFloor;

  /// 当前噪声地板（RMS）；初始值由构造参数给出，也是 [reset] 的恢复值。
  double noiseFloor;

  /// 门限倍数：RMS 达到噪声地板该倍数时概率为 0.5（语音起点）。
  double sensitivity;

  /// 约 2 秒滑窗的最小帧 RMS 作为底噪：安静背景能快速跟随，
  /// 稳定噪声不会因持续高于旧固定门限就被当成语音。
  ///
  /// 只有「安静状态」下的帧会写入滑窗：说话期间（含同步长时间连续说）
  /// 地板被冻结，否则自己的语音会把 64 帧最小值抬到人声电平，
  /// 2 秒后门限反超说话声，产生假静音 → 提前截断。
  static const int _floorWindowFrames = 64;

  /// 纯数字静音（滑窗最小值为 0）时的绝对门限，避免除零并把门槛压到无意义低值。
  static const double _minThreshold = 0.0004;

  /// 预热帧数（4 × 32ms = 128ms）：前几帧先分辨「稳态底噪」还是「已经开口」。
  ///
  /// - 稳态（4 帧 RMS 最大/最小 ≤ [_steadyFrameRatio]）→ 当作底噪，地板抬到该值；
  /// - 有包络波动（说话的人声）→ 保留初始地板，从第 5 帧开始正常出概率。
  ///   否则「按下录音立刻开口」时，第 1 帧人声就会被误当成底噪，整段漏检。
  static const int _warmupFrames = 4;
  static const double _steadyFrameRatio = 1.25;

  final double _initialNoiseFloor;
  final Float64List _floorWindow = Float64List(_floorWindowFrames);
  int _floorWindowWriteIndex = 0;
  int _floorWindowCount = 0;
  final Float64List _warmupWindow = Float64List(_warmupFrames);
  int _warmupCount = 0;
  bool _warmupDone = false;

  /// 语音状态滞回：概率 ≥0.5 进入说话态，<0.35 退出。
  bool _speaking = false;

  double _lastRms = 0;

  @override
  Future<void> init() async {}

  @override
  Future<double> predict(Float32List frame) async {
    if (frame.isEmpty) return 0;
    var sum = 0.0;
    for (final sample in frame) {
      sum += sample * sample;
    }
    final rms = math.sqrt(sum / frame.length);
    _lastRms = rms;

    if (!_warmupDone) {
      _warmupWindow[_warmupCount++] = rms;
      if (_warmupCount < _warmupFrames) return 0;
      _warmupDone = true;
      var minRms = _warmupWindow[0];
      var maxRms = _warmupWindow[0];
      for (var i = 1; i < _warmupFrames; i++) {
        final value = _warmupWindow[i];
        if (value < minRms) minRms = value;
        if (value > maxRms) maxRms = value;
      }
      final modulation = minRms > 0 ? maxRms / minRms : 0.0;
      if (modulation <= _steadyFrameRatio) {
        // 稳态噪声：直接用预热期最小值作为地板，并写入滑窗。
        noiseFloor = minRms;
        for (var i = 0; i < _warmupFrames; i++) {
          _pushFloorSample(_warmupWindow[i]);
        }
      }
      // 波动明显 → 认为已经开口说话：保留初始地板，不写滑窗。
    }

    final threshold = math.max(noiseFloor * sensitivity, _minThreshold);
    // 概率 0.5 对齐门限（语音起点）；高于门限 4 倍到 1，0.35 约对应 0.81 倍门限，
    // 保留与 SpeechVadPipeline 负阈值之间的滞回。
    final ratio = (rms / threshold).clamp(1e-6, 1000);
    final probability = (0.5 + math.log(ratio) / math.log(4)).clamp(0.0, 1.0);

    final wasSpeaking = _speaking;
    if (probability >= 0.5) {
      _speaking = true;
    } else if (probability < 0.35) {
      _speaking = false;
    }

    if (!wasSpeaking && !_speaking) {
      // 只在安静时更新地板：说话期间冻结，避免被自己的语音抬高。
      _pushFloorSample(rms);
      var floor = _floorWindow[0];
      for (var i = 1; i < _floorWindowCount; i++) {
        final value = _floorWindow[i];
        if (value < floor) floor = value;
      }
      noiseFloor = floor;
    }

    return probability;
  }

  void _pushFloorSample(double rms) {
    _floorWindow[_floorWindowWriteIndex] = rms;
    _floorWindowWriteIndex = (_floorWindowWriteIndex + 1) % _floorWindowFrames;
    if (_floorWindowCount < _floorWindowFrames) _floorWindowCount++;
  }

  @override
  void reset() {
    _lastRms = 0;
    _floorWindowWriteIndex = 0;
    _floorWindowCount = 0;
    _warmupCount = 0;
    _warmupDone = false;
    _speaking = false;
    noiseFloor = _initialNoiseFloor;
  }

  @override
  Future<void> dispose() async {}

  /// 最近一帧的 RMS，供日志/调试。
  double get lastRms => _lastRms;
}
