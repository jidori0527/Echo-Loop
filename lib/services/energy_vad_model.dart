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
  static const int _floorWindowFrames = 64;

  /// 纯数字静音（滑窗最小值为 0）时的绝对门限，避免除零并把门槛压到无意义低值。
  static const double _minThreshold = 0.0004;

  final double _initialNoiseFloor;
  final Float64List _floorWindow = Float64List(_floorWindowFrames);
  int _floorWindowWriteIndex = 0;
  int _floorWindowCount = 0;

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

    _floorWindow[_floorWindowWriteIndex] = rms;
    _floorWindowWriteIndex = (_floorWindowWriteIndex + 1) % _floorWindowFrames;
    if (_floorWindowCount < _floorWindowFrames) _floorWindowCount++;
    var floor = _floorWindow[0];
    for (var i = 1; i < _floorWindowCount; i++) {
      final value = _floorWindow[i];
      if (value < floor) floor = value;
    }
    noiseFloor = floor;

    final threshold = math.max(noiseFloor * sensitivity, _minThreshold);
    // 概率 0.5 对齐门限（语音起点）；高于门限 4 倍到 1，0.35 约对应 0.81 倍门限，
    // 保留与 SpeechVadPipeline 负阈值之间的滞回。
    final ratio = (rms / threshold).clamp(1e-6, 1000);
    return (0.5 + math.log(ratio) / math.log(4)).clamp(0.0, 1.0);
  }

  @override
  void reset() {
    _lastRms = 0;
    _floorWindowWriteIndex = 0;
    _floorWindowCount = 0;
    noiseFloor = _initialNoiseFloor;
  }

  @override
  Future<void> dispose() async {}

  /// 最近一帧的 RMS，供日志/调试。
  double get lastRms => _lastRms;
}
