import 'package:echo_loop/utils/audio_bytes_probe.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('looksLikeAudioBytes', () {
    test('拒绝 JSON（网关兜底响应曾污染缓存）', () {
      expect(
        looksLikeAudioBytes('{"ok": true, "path": "/words/x.m4a"}'.codeUnits),
        isFalse,
      );
    });

    test('拒绝过短内容', () {
      expect(looksLikeAudioBytes([0xFF, 0xFB]), isFalse);
    });

    test('识别 ID3 开头的 MP3', () {
      expect(
        looksLikeAudioBytes([0x49, 0x44, 0x33, 0x04, 0, 0, 0, 0, 0, 0, 0, 0]),
        isTrue,
      );
    });

    test('识别无 ID3 的 MPEG 帧', () {
      expect(
        looksLikeAudioBytes([0xFF, 0xFB, 0x90, 0x64, 0, 0, 0, 0, 0, 0, 0, 0]),
        isTrue,
      );
    });

    test('识别 MP4/M4A 的 ftyp 头', () {
      expect(
        looksLikeAudioBytes([0, 0, 0, 0x20, 0x66, 0x74, 0x79, 0x70, 0x4D, 0x34, 0x41, 0x20]),
        isTrue,
      );
    });

    test('识别 Ogg', () {
      expect(
        looksLikeAudioBytes([0x4F, 0x67, 0x67, 0x53, 0, 0, 0, 0, 0, 0, 0, 0]),
        isTrue,
      );
    });
  });
}
