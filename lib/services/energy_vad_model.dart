/// 轻量能量 VAD（替代 Silero + onnxruntime）。
///
/// 为什么不沿用上游的 SileroVadModel：它把 `flutter_onnxruntime` 静态链进
/// Runner，iOS 包体 +35 MB（实测 Runner 31.8→66.6 MB），把删掉 sherpa 的收益
/// 完全抵消。德语版只需要「有没有人说话 + 句尾静音」这两件事，用逐帧 RMS 配合
/// 自适应噪声地板足够，且零原生依赖。
///
/// 接口与 [VadModel] 完全一致：`init/reset/dispose` 都是空操作，`predict` 返回
/// 0..1 的语音概率，供 `SpeechVadPipeline` 用同一套阈值（0.5/0.35）判定。
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'vad_model.dart';

class EnergyVadModel implements VadModel {
  EnergyVadModel({this.noiseFloor = 0.004, this.sensitivity = 6.0});

  /// 初始噪声地板（RMS）。安静房间的麦克风底噪通常在 0.001–0.005。
  double noiseFloor;

  /// 门限倍数：RMS 超过噪声地板多少倍视为语音起点。
  double sensitivity;

  /// 噪声地板的缓慢跟踪系数：只在「不是语音」时更新，避免被大声段拉高。
  static const double _floorAlpha = 0.002;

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
    final threshold = math.max(noiseFloor * sensitivity, 0.01);
    // 用对数刻度把「略高于地板」拉到 0..1 区间，避免线性映射在小音量下过硬。
    final ratio = (rms / threshold).clamp(1e-6, 1000);
    final prob = (math.log(ratio) / math.log(4)).clamp(0.0, 1.0);
    if (prob < 0.2 && frame.isNotEmpty) {
      noiseFloor = (noiseFloor * (1 - _floorAlpha)) + (rms * _floorAlpha);
    }
    return prob;
  }

  @override
  void reset() {
    _lastRms = 0;
  }

  @override
  Future<void> dispose() async {}

  /// 最近一帧的 RMS，供日志/调试。
  double get lastRms => _lastRms;
}
