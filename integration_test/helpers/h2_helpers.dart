/// h2 集成测试公共辅助。
///
/// 设备端测试无法读取宿主机上的素材文件，这里在应用临时目录内生成合成音频，
/// 不依赖真实素材或仓库内二进制文件。
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// 生成一段合法的单声道 16bit PCM 合成音频（WAV，默认 440Hz 正弦波）。
///
/// 带非零振幅，能通过媒体文件存在性检查与 FFmpeg 解码、静音检测。
Uint8List h2SyntheticToneWav({
  int sampleRate = 16000,
  double seconds = 1.0,
  double frequency = 440,
  double amplitude = 0.25,
}) {
  final sampleCount = (sampleRate * seconds).round();
  final dataSize = sampleCount * 2;
  final bytes = ByteData(44 + dataSize);

  void writeAscii(int offset, String value) {
    for (var i = 0; i < value.length; i++) {
      bytes.setUint8(offset + i, value.codeUnitAt(i));
    }
  }

  writeAscii(0, 'RIFF');
  bytes.setUint32(4, 36 + dataSize, Endian.little);
  writeAscii(8, 'WAVE');
  writeAscii(12, 'fmt ');
  bytes.setUint32(16, 16, Endian.little);
  bytes.setUint16(20, 1, Endian.little);
  bytes.setUint16(22, 1, Endian.little);
  bytes.setUint32(24, sampleRate, Endian.little);
  bytes.setUint32(28, sampleRate * 2, Endian.little);
  bytes.setUint16(32, 2, Endian.little);
  bytes.setUint16(34, 16, Endian.little);
  writeAscii(36, 'data');
  bytes.setUint32(40, dataSize, Endian.little);

  final peak = (32767 * amplitude).round();
  for (var i = 0; i < sampleCount; i++) {
    final value = (peak * math.sin(2 * math.pi * frequency * i / sampleRate))
        .round();
    bytes.setInt16(44 + i * 2, value, Endian.little);
  }

  return bytes.buffer.asUint8List();
}

/// 把合成音频写入 [file]（父目录不存在时自动创建）。
Future<File> h2WriteSyntheticToneWav(
  File file, {
  int sampleRate = 16000,
  double seconds = 1.0,
}) async {
  await file.parent.create(recursive: true);
  await file.writeAsBytes(
    h2SyntheticToneWav(sampleRate: sampleRate, seconds: seconds),
    flush: true,
  );
  return file;
}
