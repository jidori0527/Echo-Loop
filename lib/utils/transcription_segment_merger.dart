// 分段转录结果合并。
//
// 将各分片返回的相对时间轴平移回原音频时间轴，并重排词级时间戳与
// 句子中的词索引，供 SRT 保存与后续词高亮/句界恢复使用。
import '../models/word_timestamp.dart';
import '../services/transcription_api_client.dart';
import 'srt_generator.dart';
import 'transcription_segment_planner.dart';

/// 合并多个分片的转录结果。
///
/// [segments] 与 [transcripts] 必须按相同顺序一一对应且长度一致。
/// 句子和词的起止时间都加上分片在原音频中的起始时间；句子的
/// startWordIndex / endWordIndex 加上前面分片累计的词数。
/// 若分片缺少词级时间戳，其句子的词索引置空，其余分片仍按已合并的
/// 词数组偏移，保证索引指向正确且不会越界。
TranscriptResult mergeSegmentTranscripts({
  required List<TranscriptionSegmentRange> segments,
  required List<TranscriptResult> transcripts,
}) {
  if (segments.length != transcripts.length) {
    throw ArgumentError(
      'segments/transcripts length mismatch: '
      '${segments.length} != ${transcripts.length}',
    );
  }

  final mergedSentences = <TranscriptSentence>[];
  final mergedWords = <WordTimestamp>[];
  var hasAnyWords = false;

  for (var i = 0; i < segments.length; i++) {
    final segment = segments[i];
    final transcript = transcripts[i];
    final offset = segment.start;
    final words = transcript.words;
    final wordOffset = mergedWords.length;
    final segmentHasWords = words != null;
    if (words != null) {
      hasAnyWords = true;
      for (final word in words) {
        mergedWords.add(
          WordTimestamp(
            word: word.word,
            startTime: word.startTime + offset,
            endTime: word.endTime + offset,
          ),
        );
      }
    }
    for (final sentence in transcript.sentences) {
      mergedSentences.add(
        TranscriptSentence(
          text: sentence.text,
          startTime: sentence.startTime + offset,
          endTime: sentence.endTime + offset,
          startWordIndex: segmentHasWords && sentence.startWordIndex != null
              ? sentence.startWordIndex! + wordOffset
              : null,
          endWordIndex: segmentHasWords && sentence.endWordIndex != null
              ? sentence.endWordIndex! + wordOffset
              : null,
        ),
      );
    }
  }

  final fullText = transcripts
      .map((transcript) => transcript.fullText.trim())
      .where((text) => text.isNotEmpty)
      .join(' ');

  return TranscriptResult(
    sentences: mergedSentences,
    words: hasAnyWords ? mergedWords : null,
    fullText: fullText,
  );
}
