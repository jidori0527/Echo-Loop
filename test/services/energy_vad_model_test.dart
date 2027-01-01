import 'dart:math' as math;
import 'dart:typed_data';

import 'package:echo_loop/models/speech_practice_models.dart';
import 'package:echo_loop/services/energy_vad_model.dart';
import 'package:echo_loop/services/speech_vad_pipeline.dart';
import 'package:flutter_test/flutter_test.dart';

const int _sampleRate = 16000;
const int _samplesPerMs = 16;
const int _bytesPerMs = 32;

class _RunResult {
  const _RunResult({required this.range, required this.events});

  final SpeechTrimRange? range;
  final List<SpeechPracticeEvent> events;
}

Future<_RunResult> _runPipeline(
  Uint8List pcm, {
  EnergyVadModel? model,
  String promptId = 'vad-test',
}) async {
  final pipeline = SpeechVadPipeline(promptId: promptId, model: model);
  final events = <SpeechPracticeEvent>[];
  final subscription = pipeline.events.listen(events.add);
  await pipeline.start();
  pipeline.addPcm(pcm);
  await pipeline.drain();
  await Future<void>.delayed(Duration.zero);
  final range = pipeline.trimRange;
  await subscription.cancel();
  await pipeline.dispose();
  return _RunResult(range: range, events: events);
}

int _eventCount(
  List<SpeechPracticeEvent> events,
  SpeechPracticeEventType type,
) => events.where((event) => event.type == type).length;

int _toInt16(double value) => (value.clamp(-1.0, 1.0) * 32767).round();

Uint8List _silenceMs(int ms) => Uint8List(ms * _bytesPerMs);

/// 生成确定性的均匀底噪，RMS 由 [rms] 指定。
Uint8List _background(int totalMs, {required double rms, int seed = 1}) {
  final sampleCount = totalMs * _samplesPerMs;
  final bytes = Uint8List(sampleCount * 2);
  if (rms <= 0) return bytes;
  final data = ByteData.sublistView(bytes);
  var state = seed & 0xffffffff;
  for (var i = 0; i < sampleCount; i++) {
    state = (state * 1664525 + 1013904223) & 0xffffffff;
    final unit = (state / 0xffffffff) * 2 - 1;
    final value = unit * rms * math.sqrt(3);
    data.setInt16(i * 2, _toInt16(value), Endian.little);
  }
  return bytes;
}

/// 叠加类人声：基频谐波 + 5Hz 包络，避免把稳定单音等同于持续人声。
void _overlaySpeech(
  Uint8List pcm, {
  required int startMs,
  required int durationMs,
  required double rms,
  int frequency = 180,
}) {
  final data = ByteData.sublistView(pcm);
  final startSample = startMs * _samplesPerMs;
  final sampleCount = durationMs * _samplesPerMs;
  for (var i = 0; i < sampleCount; i++) {
    final localSeconds = i / _sampleRate;
    final mod = math.sin(2 * math.pi * 5 * localSeconds);
    final envelope = 0.55 + 0.45 * mod * mod;
    final carrier =
        (math.sin(2 * math.pi * frequency * localSeconds) +
            0.5 * math.sin(2 * math.pi * frequency * 2 * localSeconds) +
            0.3 * math.sin(2 * math.pi * frequency * 3 * localSeconds)) /
        0.8185;
    final globalSample = startSample + i;
    final existing = data.getInt16(globalSample * 2, Endian.little) / 32767.0;
    final value = carrier * envelope * rms * 1.25;
    data.setInt16(globalSample * 2, _toInt16(existing + value), Endian.little);
  }
}

/// 叠加单个短促的高能量脉冲，不参与底噪建模。
void _overlayBurst(
  Uint8List pcm, {
  required int startMs,
  required int durationMs,
  required double rms,
  int frequency = 1000,
}) {
  final data = ByteData.sublistView(pcm);
  final startSample = startMs * _samplesPerMs;
  final sampleCount = durationMs * _samplesPerMs;
  for (var i = 0; i < sampleCount; i++) {
    final localSeconds = i / _sampleRate;
    final value =
        math.sin(2 * math.pi * frequency * localSeconds) * rms * math.sqrt(2);
    final globalSample = startSample + i;
    final existing = data.getInt16(globalSample * 2, Endian.little) / 32767.0;
    data.setInt16(globalSample * 2, _toInt16(existing + value), Endian.little);
  }
}

Uint8List _clip({
  required int leadMs,
  required int speechMs,
  required int tailMs,
  double backgroundRms = 0,
  double speechRms = 0,
  int seed = 1,
}) {
  final totalMs = leadMs + speechMs + tailMs;
  final pcm = _background(totalMs, rms: backgroundRms, seed: seed);
  if (speechMs > 0 && speechRms > 0) {
    _overlaySpeech(pcm, startMs: leadMs, durationMs: speechMs, rms: speechRms);
  }
  return pcm;
}

void _expectCoversSpeech(
  _RunResult run, {
  required Uint8List pcm,
  required int speechStartMs,
  required int speechEndMs,
}) {
  final range = run.range;
  expect(range, isNotNull, reason: '应确认人声并生成裁剪范围');
  final value = range!;
  expect(
    value.startMs,
    inInclusiveRange(speechStartMs - 300, speechStartMs + 64),
    reason: '起点应在语音前 300ms 缓冲附近',
  );
  expect(
    value.endMs,
    inInclusiveRange(speechEndMs - 64, speechEndMs + 300),
    reason: '终点应覆盖语音并保留最多 300ms 尾缓冲',
  );
  expect(value.inputMs, pcm.length ~/ _bytesPerMs);
  expect(
    _eventCount(run.events, SpeechPracticeEventType.speechStarted),
    greaterThanOrEqualTo(1),
  );
  expect(
    run.events.where((event) => event.type == SpeechPracticeEventType.error),
    isEmpty,
  );
}

void main() {
  test('小声人声在纯静音背景下保留，裁剪范围不越界', () async {
    final pcm = _clip(
      leadMs: 512,
      speechMs: 1536,
      tailMs: 512,
      speechRms: 0.0015,
    );
    final run = await _runPipeline(pcm, promptId: 'quiet-silence');
    _expectCoversSpeech(run, pcm: pcm, speechStartMs: 512, speechEndMs: 2048);
  });

  test('小声人声在安静底噪上按相对噪声地板保留，底噪段不误检', () async {
    final pcm = _clip(
      leadMs: 512,
      speechMs: 1536,
      tailMs: 512,
      backgroundRms: 0.0005,
      speechRms: 0.0035,
      seed: 3,
    );
    final run = await _runPipeline(pcm, promptId: 'quiet-background');
    _expectCoversSpeech(run, pcm: pcm, speechStartMs: 512, speechEndMs: 2048);
    expect(run.range!.startMs, greaterThanOrEqualTo(512 - 300));
    expect(run.range!.endMs, lessThanOrEqualTo(2048 + 300));
  });

  test('纯静音不产生语音事件与裁剪范围', () async {
    final pcm = _silenceMs(2048);
    final run = await _runPipeline(pcm, promptId: 'pure-silence');
    expect(run.range, isNull);
    expect(_eventCount(run.events, SpeechPracticeEventType.speechStarted), 0);
    expect(
      _eventCount(run.events, SpeechPracticeEventType.realtimeAudioChunk),
      0,
    );
  });

  test('稳定背景噪声不产生语音事件与裁剪范围', () async {
    final pcm = _background(2048, rms: 0.06, seed: 7);
    final run = await _runPipeline(pcm, promptId: 'steady-noise');
    expect(run.range, isNull);
    expect(_eventCount(run.events, SpeechPracticeEventType.speechStarted), 0);
    expect(
      _eventCount(run.events, SpeechPracticeEventType.realtimeAudioChunk),
      0,
    );
  });

  test('单个短促噪声不单独触发语音', () async {
    final pcm = _background(1536, rms: 0.0002, seed: 5);
    _overlayBurst(pcm, startMs: 512, durationMs: 64, rms: 0.2);
    final run = await _runPipeline(pcm, promptId: 'single-burst');
    expect(run.range, isNull);
    expect(_eventCount(run.events, SpeechPracticeEventType.speechStarted), 0);
    expect(
      _eventCount(run.events, SpeechPracticeEventType.realtimeAudioChunk),
      0,
    );
  });

  test('单个短促噪声不污染底噪估计，后续小声人声仍保留', () async {
    final pcm = _background(2560, rms: 0.0002, seed: 11);
    _overlayBurst(pcm, startMs: 512, durationMs: 64, rms: 0.2);
    _overlaySpeech(pcm, startMs: 1024, durationMs: 1024, rms: 0.0035);
    final run = await _runPipeline(pcm, promptId: 'burst-then-quiet');
    _expectCoversSpeech(run, pcm: pcm, speechStartMs: 1024, speechEndMs: 2048);
    expect(run.range!.startMs, greaterThan(512 + 64), reason: '裁剪范围不应从短促噪声开始');
  });

  test('reset 清空噪声地板滑窗并恢复初始地板', () async {
    final model = EnergyVadModel(noiseFloor: 0.004);
    final zeroFrame = Float32List(512);
    for (var i = 0; i < 32; i++) {
      expect(await model.predict(zeroFrame), 0);
    }
    expect(model.noiseFloor, lessThan(0.001));

    model.reset();
    expect(model.noiseFloor, 0.004);
    expect(model.lastRms, 0);

    // 若 reset 未清空滑窗，残留的零帧会把这一大声帧误判成语音。
    final loudFrame = Float32List.fromList(List<double>.filled(512, 0.06));
    expect(await model.predict(loudFrame), lessThan(0.35));
  });

  test('换录音时重置模型，第二段稳定噪声不被旧静音窗口误判', () async {
    final model = EnergyVadModel();
    final first = await _runPipeline(
      _silenceMs(1024),
      model: model,
      promptId: 'recording-one',
    );
    expect(first.range, isNull);
    expect(model.noiseFloor, lessThan(0.001));

    final second = await _runPipeline(
      _background(2048, rms: 0.06, seed: 13),
      model: model,
      promptId: 'recording-two',
    );
    expect(second.range, isNull);
    expect(
      _eventCount(second.events, SpeechPracticeEventType.speechStarted),
      0,
    );
  });

  test('正常强度人声完整保留且尾界不越界，安静段不附加语音', () async {
    final pcm = _clip(
      leadMs: 512,
      speechMs: 1536,
      tailMs: 512,
      backgroundRms: 0.0005,
      speechRms: 0.03,
      seed: 2,
    );
    final run = await _runPipeline(pcm, promptId: 'normal-strength');
    _expectCoversSpeech(run, pcm: pcm, speechStartMs: 512, speechEndMs: 2048);
    expect(run.range!.endMs, lessThanOrEqualTo(2048 + 300));
    expect(_eventCount(run.events, SpeechPracticeEventType.speechStarted), 1);
    expect(
      _eventCount(run.events, SpeechPracticeEventType.realtimeAudioChunk),
      greaterThan(0),
    );
  });

  test('按下录音就开口（第 1 帧即人声）也能检测，不被底噪预热吞掉', () async {
    final pcm = _clip(
      leadMs: 0,
      speechMs: 1216,
      tailMs: 640,
      speechRms: 0.02,
    );
    final run = await _runPipeline(pcm, promptId: 'immediate-speech');
    _expectCoversSpeech(run, pcm: pcm, speechStartMs: 0, speechEndMs: 1216);
    expect(_eventCount(run.events, SpeechPracticeEventType.speechStarted), 1);
  });

  test('连续讲话 3.5 秒不被底噪滑窗提前截断，只确认一次语音', () async {
    final pcm = _clip(
      leadMs: 256,
      speechMs: 3520,
      tailMs: 1024,
      backgroundRms: 0.0002,
      speechRms: 0.02,
      seed: 21,
    );
    final run = await _runPipeline(pcm, promptId: 'long-speech');
    _expectCoversSpeech(run, pcm: pcm, speechStartMs: 256, speechEndMs: 3776);
    expect(_eventCount(run.events, SpeechPracticeEventType.speechStarted), 1);
  });
}
