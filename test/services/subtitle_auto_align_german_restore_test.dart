// 德语句界恢复纯函数与服务测试（全部使用合成 PCM 与合成词时间戳）。
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:echo_loop/models/word_timestamp.dart';
import 'package:echo_loop/services/native_audio_decoder.dart';
import 'package:echo_loop/services/subtitle_auto_align_service.dart';
import 'package:echo_loop/utils/srt_generator.dart';

class _CountingDecoder implements NativeAudioDecoder {
  _CountingDecoder(this.data);

  final DecodedAudioData data;
  int calls = 0;

  @override
  bool get isSupported => true;

  @override
  Future<DecodedAudioData?> decode(String audioPath) async {
    calls++;
    return data;
  }
}

class _FixedSilenceStrategy implements SilenceDetectionStrategy {
  _FixedSilenceStrategy(this.intervals);

  final List<SilenceInterval> intervals;

  @override
  List<SilenceInterval> detectSilenceIntervals(
    DecodedAudioData audioData,
    double candidateStart,
    double candidateEnd,
    SilenceDetectionConfig config,
  ) {
    return intervals;
  }

  @override
  SilenceInterval? detectLongestSilence(
    DecodedAudioData audioData,
    double candidateStart,
    double candidateEnd,
    SilenceDetectionConfig config,
  ) {
    if (intervals.isEmpty) return null;
    return intervals.first;
  }
}

class _Fixture {
  final DecodedAudioData audio;
  final List<WordTimestamp> words;
  final TranscriptSentence sentence;

  const _Fixture({
    required this.audio,
    required this.words,
    required this.sentence,
  });
}

_Fixture _buildFixture({
  List<int> phraseWordCounts = const [4, 4, 4, 4, 4],
  int gapMs = 600,
  int wordStepMs = 300,
  int wordDurMs = 350,
  int trailingSilenceMs = 0,
  bool includeWordIndices = false,
  String? textOverride,
  int? wordStartIndexOverride,
  int? wordEndIndexOverride,
}) {
  final tokens = <String>[];
  final words = <WordTimestamp>[];
  final speechRanges = <(int, int)>[];
  var cursorMs = 0;

  for (final count in phraseWordCounts) {
    final phraseStart = cursorMs;
    for (var j = 0; j < count; j++) {
      final token = 'wort${tokens.length + 1}';
      tokens.add(token);
      final startMs = phraseStart + j * wordStepMs;
      words.add(
        WordTimestamp(
          word: token,
          startTime: Duration(milliseconds: startMs),
          endTime: Duration(milliseconds: startMs + wordDurMs),
        ),
      );
    }
    final phraseEndMs = phraseStart + (count - 1) * wordStepMs + wordDurMs;
    speechRanges.add((phraseStart, phraseEndMs));
    cursorMs = phraseEndMs + gapMs;
  }
  final speechEndMs = speechRanges.last.$2;
  final totalMs = speechEndMs + trailingSilenceMs;

  final samples = Float32List(totalMs);
  for (final (start, end) in speechRanges) {
    for (var i = start; i < end; i++) {
      samples[i] = 0.4;
    }
  }

  final text = textOverride ?? tokens.join(' ');
  final sentence = TranscriptSentence(
    text: text,
    startTime: Duration.zero,
    endTime: Duration(milliseconds: speechEndMs),
    startWordIndex: includeWordIndices
        ? (wordStartIndexOverride ?? 0)
        : wordStartIndexOverride,
    endWordIndex: includeWordIndices
        ? (wordEndIndexOverride ?? words.length - 1)
        : wordEndIndexOverride,
  );

  return _Fixture(
    audio: DecodedAudioData(samples: samples, sampleRate: 1000),
    words: words,
    sentence: sentence,
  );
}

List<TranscriptSentence>? _restore(
  _Fixture fixture, {
  String? language = 'de',
  bool autoMerge = false,
  SilenceDetectionStrategy? strategy,
}) {
  return restoreGermanSentenceBoundariesIfPossible(
    sentences: [fixture.sentence],
    words: fixture.words,
    audioData: fixture.audio,
    language: language,
    autoMergeShortSentences: autoMerge,
    strategy: strategy ?? const FixedThresholdSilenceStrategy(),
  );
}

void main() {
  group('restoreGermanSentenceBoundariesIfPossible', () {
    test('德语未合并：按明显静音恢复句界并保持原文、词序与首尾时间', () {
      final fixture = _buildFixture();
      final wordsBefore = [
        for (final w in fixture.words)
          (w.word, w.startTime.inMilliseconds, w.endTime.inMilliseconds),
      ];
      final result = _restore(fixture);

      expect(result, isNotNull);
      expect(result!, hasLength(5));
      expect(result.first.startTime, fixture.sentence.startTime);
      expect(result.last.endTime, fixture.sentence.endTime);
      expect(result.map((s) => s.text).join(' '), fixture.sentence.text);

      var expectedWord = 0;
      for (var i = 0; i < result.length; i++) {
        final sentence = result[i];
        expect(sentence.startWordIndex, expectedWord);
        expect(sentence.endWordIndex, isNotNull);
        final endWord = sentence.endWordIndex!;
        expect(
          sentence.text,
          fixture.words
              .sublist(expectedWord, endWord + 1)
              .map((w) => w.word)
              .join(' '),
        );
        expect(sentence.startTime <= sentence.endTime, isTrue);
        // 不截掉词音：片段完整覆盖首词起点与末词终点。
        expect(
          sentence.startTime <= fixture.words[expectedWord].startTime,
          isTrue,
        );
        expect(sentence.endTime >= fixture.words[endWord].endTime, isTrue);
        if (i > 0) {
          expect(
            result[i - 1].endTime <= sentence.startTime,
            isTrue,
            reason: '句子须有序且不重叠',
          );
        }
        expectedWord = endWord + 1;
      }
      expect(expectedWord, fixture.words.length);

      final wordsAfter = [
        for (final w in fixture.words)
          (w.word, w.startTime.inMilliseconds, w.endTime.inMilliseconds),
      ];
      expect(wordsAfter, wordsBefore);
    });

    test('显式词索引完整覆盖时同样可恢复，输出索引连续', () {
      final fixture = _buildFixture(includeWordIndices: true);
      final result = _restore(fixture);
      expect(result, isNotNull);
      expect(result!, hasLength(5));
      expect(result.first.startWordIndex, 0);
      expect(result.last.endWordIndex, fixture.words.length - 1);
    });

    test('带标点的单条长句不处理', () {
      final base = _buildFixture();
      final fixture = _buildFixture(textOverride: '${base.sentence.text}.');
      expect(_restore(fixture), isNull);
    });

    test('正常短句不处理', () {
      final fixture = _buildFixture(phraseWordCounts: const [4]);
      expect(_restore(fixture), isNull);
    });

    test('多句字幕中的长句单独拆分，其他句子与索引保持原样', () {
      final long = _buildFixture(includeWordIndices: true);
      final words = <WordTimestamp>[
        ...long.words,
        WordTimestamp(
          word: 'kurz1',
          startTime: const Duration(milliseconds: 11000),
          endTime: const Duration(milliseconds: 11300),
        ),
        WordTimestamp(
          word: 'kurz2',
          startTime: const Duration(milliseconds: 11300),
          endTime: const Duration(milliseconds: 11600),
        ),
      ];
      final shortSentence = TranscriptSentence(
        text: 'kurz1 kurz2',
        startTime: const Duration(milliseconds: 11000),
        endTime: const Duration(milliseconds: 11600),
        startWordIndex: 20,
        endWordIndex: 21,
      );
      final result = restoreGermanSentenceBoundariesIfPossible(
        sentences: [long.sentence, shortSentence],
        words: words,
        audioData: long.audio,
        language: 'de',
      );
      expect(result, isNotNull);
      expect(result!, hasLength(6));
      expect(result.last.text, 'kurz1 kurz2');
      expect(result.last.startWordIndex, 20);
      expect(result.last.endWordIndex, 21);
      expect(result[4].endWordIndex, 19);
      // 切出来的句子保持全局词索引连续
      for (var i = 1; i < 5; i++) {
        expect(result[i].startWordIndex, result[i - 1].endWordIndex! + 1);
      }
    });

    test('多句但都短时不处理', () {
      final first = _buildFixture(
        phraseWordCounts: const [3],
        includeWordIndices: true,
      );
      final words = <WordTimestamp>[...first.words, ...first.words];
      final sentences = <TranscriptSentence>[
        first.sentence,
        TranscriptSentence(
          text: first.sentence.text,
          startTime: first.sentence.endTime,
          endTime: first.sentence.endTime + first.sentence.endTime,
          startWordIndex: 3,
          endWordIndex: 5,
        ),
      ];
      final result = restoreGermanSentenceBoundariesIfPossible(
        sentences: sentences,
        words: words,
        audioData: first.audio,
        language: 'de',
      );
      expect(result, isNull);
    });

    test('其他语种或开启合并时不处理', () {
      final fixture = _buildFixture();
      expect(_restore(fixture, language: 'en'), isNull);
      expect(_restore(fixture, language: null), isNull);
      expect(_restore(fixture, autoMerge: true), isNull);
    });

    test('文本与词时间映射不可靠时不处理', () {
      final mismatch = _buildFixture(
        textOverride:
            'falscher text ${List.generate(19, (i) => 'wort${i + 2}').join(' ')}',
      );
      expect(_restore(mismatch), isNull);

      final badIndices = _buildFixture(
        includeWordIndices: true,
        wordStartIndexOverride: 1,
      );
      expect(_restore(badIndices), isNull);

      final badTime = _buildFixture();
      badTime.words[3] = badTime.words[3].copyWith(
        startTime: badTime.words[0].startTime,
      );
      expect(_restore(badTime), isNull);
    });

    test('词时间戳重叠过大时不处理', () {
      final fixture = _buildFixture();
      final previous = fixture.words[1];
      fixture.words[2] = fixture.words[2].copyWith(
        startTime: previous.endTime - const Duration(milliseconds: 250),
      );
      expect(_restore(fixture), isNull);
    });

    test('短停顿（低于明显静音阈值）低置信度不切', () {
      final fixture = _buildFixture(
        phraseWordCounts: const [4, 4, 4, 4, 4, 4],
        gapMs: 200,
      );
      expect(_restore(fixture), isNull);

      final fakeShort = _buildFixture();
      final result = _restore(
        fakeShort,
        strategy: _FixedSilenceStrategy(const [
          SilenceInterval(startTime: 1.25, endTime: 1.5),
        ]),
      );
      expect(result, isNull);
    });

    test('静音与词边界距离或区分度不足时不切', () {
      final fixture = _buildFixture();
      // 两个候选词尾 .35/.65 的中点 .50，两侧距离相等，置信度不足。
      final ambiguous = _restore(
        fixture,
        strategy: _FixedSilenceStrategy(const [
          SilenceInterval(startTime: 0.5, endTime: 0.9),
        ]),
      );
      expect(ambiguous, isNull);

      final farFromBoundary = _buildFixture();

      final noSilence = _restore(
        farFromBoundary,
        strategy: _FixedSilenceStrategy(const []),
      );
      expect(noSilence, isNull);
    });

    test('过短片段不切：首段过短时跳过该切点，其余句界仍恢复', () {
      final fixture = _buildFixture(phraseWordCounts: const [1, 5, 5, 5, 4]);
      final result = _restore(fixture);
      expect(result, isNotNull);
      expect(result!, hasLength(4));
      expect(result.first.endWordIndex, 5);
      expect(result.map((s) => s.text).join(' '), fixture.sentence.text);
    });

    test('连续的过短片段不产生过短字幕', () {
      final fixture = _buildFixture(
        phraseWordCounts: const [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
      );
      final result = _restore(fixture);
      expect(result, isNotNull);
      expect(result!.length, lessThan(12));
      for (final sentence in result) {
        final wordCount = sentence.endWordIndex! - sentence.startWordIndex! + 1;
        expect(wordCount, greaterThanOrEqualTo(2));
        expect(
          sentence.endTime - sentence.startTime,
          greaterThanOrEqualTo(const Duration(milliseconds: 700)),
        );
      }
      expect(result.map((s) => s.text).join(' '), fixture.sentence.text);
    });
  });

  group('SubtitleAutoAlignService 德语集成', () {
    test('德语未合并单条长串只解码一次并返回恢复后的句界', () async {
      final fixture = _buildFixture();
      final decoder = _CountingDecoder(fixture.audio);
      final service = SubtitleAutoAlignService(decoder: decoder);

      final result = await service.alignIfPossible(
        audioPath: '/tmp/synthetic_de.m4a',
        sentences: [fixture.sentence],
        words: fixture.words,
        language: 'de',
        autoMergeShortSentences: false,
      );

      expect(decoder.calls, 1);
      expect(result, hasLength(5));
      expect(result.map((s) => s.text).join(' '), fixture.sentence.text);
    });

    test('缺少可用词边界时其他语种仍按原逻辑跳过', () async {
      final fixture = _buildFixture();
      final decoder = _CountingDecoder(fixture.audio);
      final service = SubtitleAutoAlignService(decoder: decoder);
      final original = [fixture.sentence];

      final result = await service.alignIfPossible(
        audioPath: '/tmp/synthetic_de.m4a',
        sentences: original,
        words: fixture.words,
      );

      expect(result, same(original));
      expect(decoder.calls, 0);
    });
  });
}
