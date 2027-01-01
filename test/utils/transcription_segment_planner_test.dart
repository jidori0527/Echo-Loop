import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/utils/transcription_segment_planner.dart';

void main() {
  const maxDurationSeconds = 30 * 60;
  const maxUploadBytes = 25 * 1024 * 1024;

  List<TranscriptionSegmentRange> planSeconds(
    int seconds, {
    int maxDuration = maxDurationSeconds,
    int maxBytes = maxUploadBytes,
  }) {
    return TranscriptionSegmentPlanner.plan(
      duration: Duration(seconds: seconds),
      maxDurationSeconds: maxDuration,
      maxUploadBytes: maxBytes,
    );
  }

  void expectContiguousCoverage(
    List<TranscriptionSegmentRange> ranges,
    Duration total,
  ) {
    expect(ranges, isNotEmpty);
    expect(ranges.first.startMs, 0);
    expect(ranges.last.endMs, total.inMilliseconds);
    for (var i = 0; i < ranges.length; i++) {
      expect(ranges[i].index, i);
      expect(ranges[i].endMs, greaterThan(ranges[i].startMs));
      if (i > 0) {
        expect(ranges[i].startMs, ranges[i - 1].endMs);
      }
    }
  }

  group('TranscriptionSegmentPlanner.plan', () {
    test('30 分钟整不拆分，单片时长 1800 秒', () {
      final ranges = planSeconds(maxDurationSeconds);

      expect(ranges, hasLength(1));
      expect(ranges.single.startMs, 0);
      expect(ranges.single.endMs, 1800000);
      expect(ranges.single.durationSeconds, 1800);
    });

    test('超过 1 毫秒即均分成 2 片，避免末尾碎片且不超时长上限', () {
      final total = Duration(milliseconds: 1800001);
      final ranges = TranscriptionSegmentPlanner.plan(
        duration: total,
        maxDurationSeconds: maxDurationSeconds,
        maxUploadBytes: maxUploadBytes,
      );

      expect(ranges, hasLength(2));
      expectContiguousCoverage(ranges, total);
      expect(ranges[0].endMs, 900001);
      expect(ranges[1].startMs, 900001);
      expect(ranges[1].endMs, 1800001);
      for (final range in ranges) {
        expect(range.endMs - range.startMs, lessThanOrEqualTo(1800000));
        expect(range.durationSeconds, lessThanOrEqualTo(1800));
      }
    });

    test('60 分钟均分 2 片，61 分钟均分 3 片', () {
      final sixty = planSeconds(3600);
      expect(sixty, hasLength(2));
      expect(sixty[0].startMs, 0);
      expect(sixty[0].endMs, 1800000);
      expect(sixty[1].endMs, 3600000);

      final sixtyOne = planSeconds(61 * 60);
      expect(sixtyOne, hasLength(3));
      expectContiguousCoverage(sixtyOne, const Duration(minutes: 61));
      for (final range in sixtyOne) {
        expect(range.durationSeconds, lessThanOrEqualTo(1800));
      }
    });

    test('字节上限主导时按保守字节速率估算片数，每片估算字节不超限', () {
      const maxBytes = 6 * 1024 * 1024;
      final total = const Duration(seconds: 3600);
      final ranges = TranscriptionSegmentPlanner.plan(
        duration: total,
        maxDurationSeconds: maxDurationSeconds,
        maxUploadBytes: maxBytes,
      );
      // 6 MiB / 7000 B/s ≈ 897 秒/片，3600 秒需 5 片。
      const maxSecondsByBytes =
          maxBytes ~/
          TranscriptionSegmentPlanner.defaultEstimatedBytesPerSecond;
      final expectedCount = (3600 / maxSecondsByBytes).ceil();

      expect(ranges, hasLength(expectedCount));
      expectContiguousCoverage(ranges, total);
      for (final range in ranges) {
        final estimatedBytes =
            (range.duration.inMilliseconds / 1000).ceil() *
            TranscriptionSegmentPlanner.defaultEstimatedBytesPerSecond;
        expect(estimatedBytes, lessThanOrEqualTo(maxBytes));
        expect(
          range.duration.inMilliseconds,
          lessThanOrEqualTo(maxSecondsByBytes * 1000),
        );
      }
    });

    test('字节上限小于 1 秒估算时仍按至少 1 秒限制切分', () {
      final ranges = TranscriptionSegmentPlanner.plan(
        duration: const Duration(milliseconds: 2500),
        maxDurationSeconds: 1800,
        maxUploadBytes: 1000,
      );

      expect(ranges, hasLength(3));
      expectContiguousCoverage(ranges, const Duration(milliseconds: 2500));
      for (final range in ranges) {
        expect(range.duration.inMilliseconds, lessThanOrEqualTo(1000));
        expect(range.durationSeconds, 1);
      }
    });

    test('毫秒级总时长按向上取整提交秒数', () {
      final ranges = TranscriptionSegmentPlanner.plan(
        duration: const Duration(milliseconds: 1201),
        maxDurationSeconds: 1800,
        maxUploadBytes: maxUploadBytes,
      );

      expect(ranges, hasLength(1));
      expect(ranges.single.durationSeconds, 2);
    });

    test('零或负时长返回空分片', () {
      expect(planSeconds(0), isEmpty);
      expect(
        TranscriptionSegmentPlanner.plan(
          duration: const Duration(milliseconds: -1),
          maxDurationSeconds: 1800,
          maxUploadBytes: maxUploadBytes,
        ),
        isEmpty,
      );
    });

    test('非法限制参数抛出 ArgumentError', () {
      expect(
        () => TranscriptionSegmentPlanner.plan(
          duration: const Duration(seconds: 1),
          maxDurationSeconds: 0,
          maxUploadBytes: maxUploadBytes,
        ),
        throwsArgumentError,
      );
      expect(
        () => TranscriptionSegmentPlanner.plan(
          duration: const Duration(seconds: 1),
          maxDurationSeconds: 1800,
          maxUploadBytes: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => TranscriptionSegmentPlanner.plan(
          duration: const Duration(seconds: 1),
          maxDurationSeconds: 1800,
          maxUploadBytes: maxUploadBytes,
          estimatedBytesPerSecond: 0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('TranscriptionSegmentPlanner.cacheSha256', () {
    test('同素材同范围稳定、不同范围/素材不冲突且为 64 位 hex', () {
      const range = TranscriptionSegmentRange(
        index: 0,
        startMs: 0,
        endMs: 1800000,
      );
      const sameRangeOtherIndex = TranscriptionSegmentRange(
        index: 9,
        startMs: 0,
        endMs: 1800000,
      );
      const nextRange = TranscriptionSegmentRange(
        index: 1,
        startMs: 1800000,
        endMs: 3600000,
      );
      final first = TranscriptionSegmentPlanner.cacheSha256(
        parentSha256: 'abc',
        range: range,
      );
      final repeat = TranscriptionSegmentPlanner.cacheSha256(
        parentSha256: 'abc',
        range: sameRangeOtherIndex,
      );
      final otherParent = TranscriptionSegmentPlanner.cacheSha256(
        parentSha256: 'def',
        range: range,
      );
      final otherRange = TranscriptionSegmentPlanner.cacheSha256(
        parentSha256: 'abc',
        range: nextRange,
      );

      expect(first, repeat);
      expect(first, hasLength(64));
      expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(first), isTrue);
      expect(first, isNot('abc'));
      expect(first, isNot(otherParent));
      expect(first, isNot(otherRange));
    });
  });
}
