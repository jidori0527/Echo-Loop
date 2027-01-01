import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/features/audio_import/audio_transcode_service.dart';
import 'package:echo_loop/features/audio_import/transcription_audio_segmenter.dart';

class _FakeRangeTranscoder extends Fake implements AudioTranscodeService {
  _FakeRangeTranscoder({
    this.sizeForDuration,
    this.failOnCall,
    this.onTranscoded,
  });

  final int Function(int startMs, int durationMs)? sizeForDuration;
  final bool Function(int call, int startMs, int durationMs)? failOnCall;
  final void Function(int call, int startMs, int durationMs)? onTranscoded;

  final calls = <({int startMs, int durationMs})>[];
  int _callCount = 0;

  @override
  Future<bool> transcodeRangeForTranscriptionUpload({
    required File source,
    required File output,
    required int startMs,
    required int durationMs,
  }) async {
    _callCount += 1;
    calls.add((startMs: startMs, durationMs: durationMs));
    final shouldFail =
        failOnCall?.call(_callCount, startMs, durationMs) ?? false;
    if (shouldFail) {
      return false;
    }
    final size = sizeForDuration?.call(startMs, durationMs) ?? 128;
    await output.writeAsBytes(List<int>.filled(size, 7), flush: true);
    onTranscoded?.call(_callCount, startMs, durationMs);
    return true;
  }
}

void main() {
  late Directory tempRoot;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp(
      'transcription_segmenter_test_',
    );
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  TranscriptionAudioSegmenter segmenterWith({
    required _FakeRangeTranscoder transcoder,
    Future<Duration?> Function(String mediaPath)? durationProbe,
  }) {
    return TranscriptionAudioSegmenter(
      transcodeService: transcoder,
      durationProbe: durationProbe ?? (_) async => null,
    );
  }

  List<String> filesIn(Directory dir) {
    if (!dir.existsSync()) return const [];
    return dir.listSync().whereType<File>().map((file) => file.path).toList()
      ..sort();
  }

  test('按实际探测时长规划并压缩分片，不使用外部传入的元数据', () async {
    final outputDir = Directory('${tempRoot.path}/out');
    var probeCalls = 0;
    final transcoder = _FakeRangeTranscoder();
    final segmenter = segmenterWith(
      transcoder: transcoder,
      durationProbe: (path) async {
        probeCalls += 1;
        expect(path, '/tmp/source.m4a');
        return const Duration(seconds: 3600);
      },
    );
    final progress = <(int, int)>[];

    final result = await segmenter.prepare(
      sourcePath: '/tmp/source.m4a',
      outputDir: outputDir,
      maxDurationSeconds: 1800,
      maxUploadBytes: 25 * 1024 * 1024,
      isCancelled: () => false,
      onProgress: (completed, total) => progress.add((completed, total)),
    );

    expect(probeCalls, 1);
    expect(result.actualDuration, const Duration(seconds: 3600));
    expect(result.segments, hasLength(2));
    expect(result.segments[0].range.startMs, 0);
    expect(result.segments[0].range.endMs, 1800000);
    expect(result.segments[1].range.index, 1);
    expect(result.segments[1].range.startMs, 1800000);
    expect(result.segments[1].range.endMs, 3600000);
    expect(transcoder.calls, [
      (startMs: 0, durationMs: 1800000),
      (startMs: 1800000, durationMs: 1800000),
    ]);
    for (final segment in result.segments) {
      expect(await File(segment.filePath).exists(), isTrue);
      expect(segment.fileSize, 128);
    }
    expect(filesIn(outputDir), hasLength(2));
    expect(progress.first, (0, 2));
    expect(progress.last, (2, 2));
  });

  test('传入 knownDuration 时不重复探测，短音频单片返回', () async {
    final outputDir = Directory('${tempRoot.path}/out_known');
    var probeCalls = 0;
    final transcoder = _FakeRangeTranscoder();
    final segmenter = segmenterWith(
      transcoder: transcoder,
      durationProbe: (_) async {
        probeCalls += 1;
        throw StateError('不应再次探测');
      },
    );

    final result = await segmenter.prepare(
      sourcePath: '/tmp/source.m4a',
      outputDir: outputDir,
      maxDurationSeconds: 1800,
      maxUploadBytes: 25 * 1024 * 1024,
      isCancelled: () => false,
      knownDuration: const Duration(seconds: 300),
    );

    expect(probeCalls, 0);
    expect(result.actualDuration, const Duration(seconds: 300));
    expect(result.segments, hasLength(1));
    expect(result.segments.single.range.durationSeconds, 300);
    expect(transcoder.calls, [(startMs: 0, durationMs: 300000)]);
  });

  test('压缩后字节超限时按中点细分，丢弃超限文件且最终每片不超限', () async {
    final outputDir = Directory('${tempRoot.path}/out_split');
    const maxBytes = 70000;
    final transcoder = _FakeRangeTranscoder(
      sizeForDuration: (startMs, durationMs) =>
          durationMs > 5000 ? maxBytes + 1 : maxBytes - 100,
    );
    final segmenter = segmenterWith(transcoder: transcoder);

    final result = await segmenter.prepare(
      sourcePath: '/tmp/source.m4a',
      outputDir: outputDir,
      maxDurationSeconds: 1800,
      maxUploadBytes: maxBytes,
      isCancelled: () => false,
      knownDuration: const Duration(seconds: 20),
    );

    // 规划先按估算切成 2×10s；每片实际编码超限后再各细分 2 个 5s 片。
    expect(transcoder.calls, [
      (startMs: 0, durationMs: 10000),
      (startMs: 0, durationMs: 5000),
      (startMs: 5000, durationMs: 5000),
      (startMs: 10000, durationMs: 10000),
      (startMs: 10000, durationMs: 5000),
      (startMs: 15000, durationMs: 5000),
    ]);
    expect(result.segments, hasLength(4));
    final ranges = result.segments.map((segment) => segment.range).toList();
    expect(ranges[0].startMs, 0);
    expect(ranges[0].endMs, 5000);
    expect(ranges[1].startMs, 5000);
    expect(ranges[1].endMs, 10000);
    expect(ranges[2].startMs, 10000);
    expect(ranges[2].endMs, 15000);
    expect(ranges[3].startMs, 15000);
    expect(ranges[3].endMs, 20000);
    for (var i = 0; i < ranges.length; i++) {
      expect(ranges[i].index, i);
      expect(result.segments[i].fileSize, lessThanOrEqualTo(maxBytes));
      expect(await File(result.segments[i].filePath).exists(), isTrue);
    }
    // 只有 4 个最终分片留在目录，2 个超限大文件已删除。
    expect(filesIn(outputDir), hasLength(4));
  });

  test('压缩失败抛 compression 并清理此前已生成的分片', () async {
    final outputDir = Directory('${tempRoot.path}/out_fail');
    final transcoder = _FakeRangeTranscoder(
      failOnCall: (call, _, _) => call == 2,
    );
    final segmenter = segmenterWith(transcoder: transcoder);

    await expectLater(
      segmenter.prepare(
        sourcePath: '/tmp/source.m4a',
        outputDir: outputDir,
        maxDurationSeconds: 30,
        maxUploadBytes: 25 * 1024 * 1024,
        isCancelled: () => false,
        knownDuration: const Duration(seconds: 60),
      ),
      throwsA(
        isA<TranscriptionSegmentException>().having(
          (error) => error.failure,
          'failure',
          TranscriptionSegmentFailure.compression,
        ),
      ),
    );

    expect(transcoder.calls, hasLength(2));
    expect(filesIn(outputDir), isEmpty);
  });

  test('分段完成后检测到取消抛 cancelled 并清理已生成分片', () async {
    final outputDir = Directory('${tempRoot.path}/out_cancel');
    var cancelled = false;
    final transcoder = _FakeRangeTranscoder(
      onTranscoded: (_, _, _) => cancelled = true,
    );
    final segmenter = segmenterWith(transcoder: transcoder);

    await expectLater(
      segmenter.prepare(
        sourcePath: '/tmp/source.m4a',
        outputDir: outputDir,
        maxDurationSeconds: 30,
        maxUploadBytes: 25 * 1024 * 1024,
        isCancelled: () => cancelled,
        knownDuration: const Duration(seconds: 60),
      ),
      throwsA(
        isA<TranscriptionSegmentException>().having(
          (error) => error.failure,
          'failure',
          TranscriptionSegmentFailure.cancelled,
        ),
      ),
    );

    expect(transcoder.calls, hasLength(1));
    expect(filesIn(outputDir), isEmpty);
  });

  test('开始前已取消时不探测、不建目录', () async {
    final outputDir = Directory('${tempRoot.path}/out_cancel_before');
    var probeCalls = 0;
    final transcoder = _FakeRangeTranscoder();
    final segmenter = segmenterWith(
      transcoder: transcoder,
      durationProbe: (_) async {
        probeCalls += 1;
        return const Duration(seconds: 60);
      },
    );

    await expectLater(
      segmenter.prepare(
        sourcePath: '/tmp/source.m4a',
        outputDir: outputDir,
        maxDurationSeconds: 1800,
        maxUploadBytes: 25 * 1024 * 1024,
        isCancelled: () => true,
      ),
      throwsA(
        isA<TranscriptionSegmentException>().having(
          (error) => error.failure,
          'failure',
          TranscriptionSegmentFailure.cancelled,
        ),
      ),
    );

    expect(probeCalls, 0);
    expect(transcoder.calls, isEmpty);
    expect(outputDir.existsSync(), isFalse);
  });

  test('探测失败或时长非法抛 probeFailed', () async {
    final transcoder = _FakeRangeTranscoder();
    final segmenter = segmenterWith(
      transcoder: transcoder,
      durationProbe: (path) async =>
          path == '/tmp/zero.m4a' ? Duration.zero : null,
    );

    for (final sourcePath in ['/tmp/null.m4a', '/tmp/zero.m4a']) {
      final outputDir = Directory('${tempRoot.path}/out_probe_fail');
      await expectLater(
        segmenter.prepare(
          sourcePath: sourcePath,
          outputDir: outputDir,
          maxDurationSeconds: 1800,
          maxUploadBytes: 25 * 1024 * 1024,
          isCancelled: () => false,
        ),
        throwsA(
          isA<TranscriptionSegmentException>().having(
            (error) => error.failure,
            'failure',
            TranscriptionSegmentFailure.probeFailed,
          ),
        ),
      );
      expect(outputDir.existsSync(), isFalse);
    }
    expect(transcoder.calls, isEmpty);
  });

  test('probeDuration 吞掉异常/非正时长并返回有效时长', () async {
    final segmenter = TranscriptionAudioSegmenter(
      transcodeService: _FakeRangeTranscoder(),
      durationProbe: (path) async {
        if (path == '/tmp/throw.m4a') throw StateError('ffprobe failed');
        if (path == '/tmp/zero.m4a') return Duration.zero;
        return const Duration(milliseconds: 12345);
      },
    );

    expect(await segmenter.probeDuration('/tmp/throw.m4a'), isNull);
    expect(await segmenter.probeDuration('/tmp/zero.m4a'), isNull);
    expect(
      await segmenter.probeDuration('/tmp/ok.m4a'),
      const Duration(milliseconds: 12345),
    );
  });

  test('细分到 1 秒仍超过字节上限抛 compressedFileTooLarge 并删除文件', () async {
    final outputDir = Directory('${tempRoot.path}/out_too_large');
    final transcoder = _FakeRangeTranscoder(sizeForDuration: (_, _) => 2);
    final segmenter = segmenterWith(transcoder: transcoder);

    await expectLater(
      segmenter.prepare(
        sourcePath: '/tmp/source.m4a',
        outputDir: outputDir,
        maxDurationSeconds: 1800,
        maxUploadBytes: 1,
        isCancelled: () => false,
        knownDuration: const Duration(seconds: 1),
      ),
      throwsA(
        isA<TranscriptionSegmentException>().having(
          (error) => error.failure,
          'failure',
          TranscriptionSegmentFailure.compressedFileTooLarge,
        ),
      ),
    );

    expect(transcoder.calls, [(startMs: 0, durationMs: 1000)]);
    expect(filesIn(outputDir), isEmpty);
  });
}
