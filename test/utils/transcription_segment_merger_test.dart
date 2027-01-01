import 'package:flutter_test/flutter_test.dart';
import 'package:echo_loop/models/word_timestamp.dart';
import 'package:echo_loop/services/transcription_api_client.dart';
import 'package:echo_loop/utils/srt_generator.dart';
import 'package:echo_loop/utils/transcription_segment_merger.dart';
import 'package:echo_loop/utils/transcription_segment_planner.dart';

void main() {
  TranscriptSentence sentence(
    String text, {
    required int startSecond,
    required int endSecond,
    int? startWordIndex,
    int? endWordIndex,
  }) {
    return TranscriptSentence(
      text: text,
      startTime: Duration(seconds: startSecond),
      endTime: Duration(seconds: endSecond),
      startWordIndex: startWordIndex,
      endWordIndex: endWordIndex,
    );
  }

  WordTimestamp word(String text, int startSecond, int endSecond) {
    return WordTimestamp(
      word: text,
      startTime: Duration(seconds: startSecond),
      endTime: Duration(seconds: endSecond),
    );
  }

  group('mergeSegmentTranscripts', () {
    test('时间轴按分片起点平移，词级时间与句子词索引累计偏移', () {
      const firstRange = TranscriptionSegmentRange(
        index: 0,
        startMs: 0,
        endMs: 1800000,
      );
      const secondRange = TranscriptionSegmentRange(
        index: 1,
        startMs: 1800000,
        endMs: 3600000,
      );
      const thirdRange = TranscriptionSegmentRange(
        index: 2,
        startMs: 3600000,
        endMs: 5400000,
      );
      final merged = mergeSegmentTranscripts(
        segments: const [firstRange, secondRange, thirdRange],
        transcripts: [
          TranscriptResult(
            sentences: [
              sentence(
                'Erster Satz.',
                startSecond: 1,
                endSecond: 4,
                startWordIndex: 0,
                endWordIndex: 1,
              ),
            ],
            words: [word('Erster', 1, 2), word('Satz.', 2, 4)],
            fullText: ' Erster Satz. ',
          ),
          TranscriptResult(
            sentences: [
              sentence(
                'Zweiter Satz.',
                startSecond: 2,
                endSecond: 5,
                startWordIndex: 0,
                endWordIndex: 1,
              ),
              sentence(
                'Noch ein Satz.',
                startSecond: 6,
                endSecond: 8,
                startWordIndex: 2,
                endWordIndex: 4,
              ),
            ],
            words: [
              word('Zweiter', 2, 3),
              word('Satz.', 3, 5),
              word('Noch', 6, 6),
              word('ein', 6, 7),
              word('Satz.', 7, 8),
            ],
            fullText: 'Zweiter Satz. Noch ein Satz.',
          ),
          TranscriptResult(
            sentences: [
              sentence(
                'Dritter Satz.',
                startSecond: 1,
                endSecond: 2,
                startWordIndex: 0,
                endWordIndex: 1,
              ),
            ],
            words: [word('Dritter', 1, 1), word('Satz.', 1, 2)],
            fullText: 'Dritter Satz.',
          ),
        ],
      );

      expect(merged.sentences, hasLength(4));
      expect(merged.sentences[0].text, 'Erster Satz.');
      expect(merged.sentences[0].startTime, const Duration(seconds: 1));
      expect(merged.sentences[1].startTime, const Duration(seconds: 1802));
      expect(merged.sentences[1].endTime, const Duration(seconds: 1805));
      expect(merged.sentences[2].startTime, const Duration(seconds: 1806));
      expect(merged.sentences[3].startTime, const Duration(seconds: 3601));
      expect(merged.sentences[3].endTime, const Duration(seconds: 3602));

      expect(merged.sentences[0].startWordIndex, 0);
      expect(merged.sentences[0].endWordIndex, 1);
      expect(merged.sentences[1].startWordIndex, 2);
      expect(merged.sentences[1].endWordIndex, 3);
      expect(merged.sentences[2].startWordIndex, 4);
      expect(merged.sentences[2].endWordIndex, 6);
      expect(merged.sentences[3].startWordIndex, 7);
      expect(merged.sentences[3].endWordIndex, 8);

      final words = merged.words!;
      expect(words, hasLength(9));
      expect(words[0].word, 'Erster');
      expect(words[0].startTime, const Duration(seconds: 1));
      expect(words[1].endTime, const Duration(seconds: 4));
      expect(words[2].word, 'Zweiter');
      expect(words[2].startTime, const Duration(seconds: 1802));
      expect(words[3].endTime, const Duration(seconds: 1805));
      expect(words[4].startTime, const Duration(seconds: 1806));
      expect(words[6].endTime, const Duration(seconds: 1808));
      expect(words[7].word, 'Dritter');
      expect(words[7].startTime, const Duration(seconds: 3601));
      expect(words[8].endTime, const Duration(seconds: 3602));
      expect(
        merged.fullText,
        'Erster Satz. Zweiter Satz. Noch ein Satz. Dritter Satz.',
      );
    });

    test('缺词分片不把句词索引算错，后续有词分片仍按累计词数偏移', () {
      const range0 = TranscriptionSegmentRange(
        index: 0,
        startMs: 0,
        endMs: 1800000,
      );
      const range1 = TranscriptionSegmentRange(
        index: 1,
        startMs: 1800000,
        endMs: 3600000,
      );
      const range2 = TranscriptionSegmentRange(
        index: 2,
        startMs: 3600000,
        endMs: 5400000,
      );
      final merged = mergeSegmentTranscripts(
        segments: const [range0, range1, range2],
        transcripts: [
          TranscriptResult(
            sentences: [
              sentence(
                'A B',
                startSecond: 1,
                endSecond: 2,
                startWordIndex: 0,
                endWordIndex: 1,
              ),
            ],
            words: [word('A', 1, 1), word('B', 1, 2)],
            fullText: 'A B',
          ),
          TranscriptResult(
            sentences: [
              sentence(
                'C D',
                startSecond: 1,
                endSecond: 2,
                startWordIndex: 0,
                endWordIndex: 1,
              ),
            ],
            words: null,
            fullText: 'C D',
          ),
          TranscriptResult(
            sentences: [
              sentence(
                'E F',
                startSecond: 1,
                endSecond: 2,
                startWordIndex: 0,
                endWordIndex: 1,
              ),
            ],
            words: [word('E', 1, 1), word('F', 1, 2)],
            fullText: 'E F',
          ),
        ],
      );

      expect(merged.words, hasLength(4));
      expect(merged.sentences, hasLength(3));
      expect(merged.sentences[0].startWordIndex, 0);
      expect(merged.sentences[0].endWordIndex, 1);
      expect(merged.sentences[1].startWordIndex, isNull);
      expect(merged.sentences[1].endWordIndex, isNull);
      expect(merged.sentences[1].startTime, const Duration(seconds: 1801));
      expect(merged.sentences[2].startWordIndex, 2);
      expect(merged.sentences[2].endWordIndex, 3);
      expect(merged.words![2].word, 'E');
      expect(merged.words![2].startTime, const Duration(seconds: 3601));
      expect(merged.sentences[1].text, 'C D');
    });

    test('全部分片都无词级时间戳时 words 保持 null', () {
      final merged = mergeSegmentTranscripts(
        segments: const [
          TranscriptionSegmentRange(index: 0, startMs: 0, endMs: 60000),
          TranscriptionSegmentRange(index: 1, startMs: 60000, endMs: 120000),
        ],
        transcripts: [
          TranscriptResult(
            sentences: [sentence('Eins', startSecond: 0, endSecond: 1)],
            words: null,
            fullText: 'Eins',
          ),
          TranscriptResult(
            sentences: [sentence('Zwei', startSecond: 1, endSecond: 2)],
            words: null,
            fullText: 'Zwei',
          ),
        ],
      );

      expect(merged.words, isNull);
      expect(merged.sentences, hasLength(2));
      expect(merged.sentences[1].startTime, const Duration(seconds: 61));
      expect(merged.fullText, 'Eins Zwei');
    });

    test('空分片列表返回空结果', () {
      final merged = mergeSegmentTranscripts(
        segments: const [],
        transcripts: const [],
      );

      expect(merged.sentences, isEmpty);
      expect(merged.words, isNull);
      expect(merged.fullText, isEmpty);
    });

    test('分片与结果数量不一致抛 ArgumentError 且带数量信息', () {
      expect(
        () => mergeSegmentTranscripts(
          segments: const [
            TranscriptionSegmentRange(index: 0, startMs: 0, endMs: 1000),
            TranscriptionSegmentRange(index: 1, startMs: 1000, endMs: 2000),
          ],
          transcripts: [
            TranscriptResult(sentences: const [], words: null, fullText: ''),
          ],
        ),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.message,
            'message',
            contains('2 != 1'),
          ),
        ),
      );
    });
  });
}
