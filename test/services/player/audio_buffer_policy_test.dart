import 'package:echo_loop/services/player/audio_buffer_policy.dart';
import 'package:flutter_test/flutter_test.dart';

/// 纯逻辑单测：缓冲阶梯与断音检测器，不依赖 Flutter/插件/时钟。
void main() {
  group('bufferForUnderruns', () {
    test('0/1/2/3/10 次历史依次落到 50/80/100/120/120ms', () {
      expect(bufferForUnderruns(0), const Duration(milliseconds: 50));
      expect(bufferForUnderruns(1), const Duration(milliseconds: 80));
      expect(bufferForUnderruns(2), const Duration(milliseconds: 100));
      expect(bufferForUnderruns(3), const Duration(milliseconds: 120));
      expect(bufferForUnderruns(10), const Duration(milliseconds: 120));
    });

    test('负数与越界历史不会越过阶梯两端', () {
      expect(bufferForUnderruns(-5), const Duration(milliseconds: 50));
      expect(bufferForUnderruns(1000), const Duration(milliseconds: 120));
    });
  });

  group('AudioUnderrunDetector', () {
    late DateTime now;
    late AudioUnderrunDetector detector;

    setUp(() {
      now = DateTime(2026, 1, 1);
      detector = AudioUnderrunDetector(clock: () => now);
    });

    bool sample(Duration position, {bool playing = true}) =>
        detector.onPositionSample(position, isPlaying: playing);

    void advance(int milliseconds) {
      now = now.add(Duration(milliseconds: milliseconds));
    }

    test('位置正常前进不计断音', () {
      for (var i = 0; i < 12; i += 1) {
        expect(sample(Duration(milliseconds: i * 100)), isFalse);
        advance(100);
      }
    });

    test('同一位置连续冻结 600ms 且至少 3 次采样时记一次', () {
      const position = Duration(milliseconds: 1000);
      expect(sample(position), isFalse);
      var reports = 0;
      for (var i = 0; i < 10; i += 1) {
        advance(100);
        if (sample(position)) reports += 1;
      }
      // 600ms 起命中一次；同一冻结区间不因采样频次重复计数。
      expect(reports, 1);
    });

    test('采样不足 3 次时，时间再长也不计', () {
      const position = Duration(milliseconds: 1000);
      expect(sample(position), isFalse);
      advance(700);
      expect(sample(position), isFalse);
      advance(100);
      expect(sample(position), isFalse);
      advance(100);
      expect(sample(position), isTrue);
    });

    test('位置恢复前进后，新的冻结区间可以再次计数', () {
      const position = Duration(milliseconds: 1000);
      expect(sample(position), isFalse);
      for (var i = 0; i < 6; i += 1) {
        advance(100);
        sample(position);
      }
      expect(sample(const Duration(milliseconds: 1100)), isFalse);
      var reports = 0;
      for (var i = 0; i < 6; i += 1) {
        advance(100);
        if (sample(const Duration(milliseconds: 1100))) reports += 1;
      }
      expect(reports, 1);
    });

    test('暂停期间的冻结不计数，恢复播放后重新计时', () {
      const position = Duration(milliseconds: 1000);
      expect(sample(position), isFalse);
      advance(500);
      expect(sample(position), isFalse);

      // 暂停：isPlaying=false 即视为重置，暂停时长不能算断音。
      expect(sample(position, playing: false), isFalse);
      advance(5000);
      expect(sample(position), isFalse);

      for (var i = 0; i < 5; i += 1) {
        advance(100);
        expect(sample(position), isFalse);
      }
      advance(100);
      expect(sample(position), isTrue);
    });

    test('显式 onPause 后重新计时', () {
      const position = Duration(milliseconds: 1000);
      expect(sample(position), isFalse);
      advance(500);
      expect(sample(position), isFalse);

      detector.onPause();
      advance(5000);
      expect(sample(position), isFalse);
      for (var i = 0; i < 5; i += 1) {
        advance(100);
        expect(sample(position), isFalse);
      }
      advance(100);
      expect(sample(position), isTrue);
    });

    test('seek 后重新计时，不延续 seek 前的冻结', () {
      const position = Duration(milliseconds: 1000);
      expect(sample(position), isFalse);
      advance(500);
      expect(sample(position), isFalse);

      detector.onSeek();
      expect(sample(position), isFalse);

      for (var i = 0; i < 5; i += 1) {
        advance(100);
        expect(sample(position), isFalse);
      }
      advance(100);
      expect(sample(position), isTrue);
    });

    test('open 后前 400ms 的冻结不计，宽限期满后重新计时', () {
      const position = Duration(milliseconds: 1000);
      detector.onOpen();

      // t=100/200/300 仍在宽限期内。
      for (var i = 0; i < 3; i += 1) {
        advance(100);
        expect(sample(position), isFalse);
      }
      advance(100);
      expect(sample(position), isFalse);

      // 锚点是宽限期内最后一次采样（t=300），到 t=900 才满 600ms。
      for (var i = 0; i < 4; i += 1) {
        advance(100);
        expect(sample(position), isFalse);
      }
      advance(100);
      expect(sample(position), isTrue);
    });

    test('open 会清掉此前累计的冻结时长', () {
      const position = Duration(milliseconds: 1000);
      expect(sample(position), isFalse);
      advance(500);
      expect(sample(position), isFalse);

      detector.onOpen();
      advance(100);
      expect(sample(position), isFalse);
      advance(100);
      expect(sample(position), isFalse);
      // 若旧冻结未清掉，这里早已超过 600ms；必须等新的 600ms。
      advance(100);
      expect(sample(position), isFalse);
      advance(300);
      expect(sample(position), isFalse);
      advance(300);
      expect(sample(position), isFalse);
      advance(100);
      expect(sample(position), isTrue);
    });
  });
}
