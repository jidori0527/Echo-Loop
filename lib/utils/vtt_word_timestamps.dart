/// 从带行内词级时间戳的 WebVTT 字幕中提取真实词级时间戳。
///
/// YouTube 自动字幕或部分播客 VTT 会在句中写 `<00:00:01.234>` 行内时间标记
/// （Karaoke 风格），本地导入转 SRT 时会丢掉它们，只剩按字符均分的近似值。
/// 这里在导入前解析：有行内标记就用真实时间；普通 VTT 返回 null，由调用方
/// 回退到 `generateSyntheticWordTimestampsFromSrt` 的近似时间戳。
library;

import '../models/word_timestamp.dart';

final RegExp _cueTimingPattern = RegExp(
  r'(?:(\d{1,2}):)?(\d{2}):(\d{2})[.,](\d{3})\s*-->\s*'
  r'(?:(\d{1,2}):)?(\d{2}):(\d{2})[.,](\d{3})',
);
final RegExp _inlineTimestampPattern = RegExp(
  r'<((?:\d{1,2}:)?\d{2}:\d{2}[.,]\d{3})>',
);
final RegExp _tagPattern = RegExp(r'<[^>]*>');
final RegExp _wordPattern = RegExp(
  r'''[“"„‘'(\[]*[\p{Script=Latin}0-9]+(?:['’][\p{Script=Latin}0-9]+)*[\p{Script=Latin}0-9]*[.,!?;:)\]}”"'’…-]*''',
  unicode: true,
);
final RegExp _nonAlnumPattern = RegExp(
  r'[^\p{Script=Latin}0-9]',
  unicode: true,
);

/// 解析 WebVTT，提取带行内时间标记的词级时间戳。
///
/// - 有行内 `<时:分:秒.毫秒>` 标记的句子：按标记给词分配真实起止时间；
/// - 没有标记的句子：在句内按词字符权重均分（与近似时间戳同口径）；
/// - 全文件没有任何行内标记：返回 null（调用方走近似时间戳）。
List<WordTimestamp>? parseVttWordTimestamps(String content) {
  final normalized = content
      .replaceFirst('\uFEFF', '')
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n');
  final lines = normalized.split('\n');

  final result = <WordTimestamp>[];
  var foundInline = false;
  var i = 0;
  while (i < lines.length) {
    final timing = _cueTimingPattern.firstMatch(lines[i]);
    if (timing == null) {
      i++;
      continue;
    }
    final cueStartMs = _timestampFromGroups(timing, 1);
    final cueEndMs = _timestampFromGroups(timing, 5);
    i++;
    final textLines = <String>[];
    while (i < lines.length && lines[i].trim().isNotEmpty) {
      textLines.add(lines[i]);
      i++;
    }
    final cueText = textLines.join('\n');
    final parsed = _wordsForCue(cueStartMs, cueEndMs, cueText);
    if (parsed.hasInline) foundInline = true;
    result.addAll(parsed.words);
  }
  return foundInline ? result : null;
}

({List<WordTimestamp> words, bool hasInline}) _wordsForCue(
  int cueStartMs,
  int cueEndMs,
  String rawText,
) {
  final inlineMatches = _inlineTimestampPattern.allMatches(rawText).toList();
  if (inlineMatches.isEmpty) {
    final plain = rawText.replaceAll(_tagPattern, ' ');
    return (
      words: _distribute(_extractTokens(plain), cueStartMs, cueEndMs),
      hasInline: false,
    );
  }

  // 把 cue 文本切成若干片段：每个行内时间标记开启一个新片段。
  final segments = <_VttSegment>[];
  if (inlineMatches.first.start > 0) {
    segments.add(
      _VttSegment(cueStartMs, rawText.substring(0, inlineMatches.first.start)),
    );
  }
  for (var k = 0; k < inlineMatches.length; k++) {
    final match = inlineMatches[k];
    var startMs = _parseTimestamp(match.group(1)!);
    if (startMs < cueStartMs) startMs = cueStartMs;
    if (startMs > cueEndMs) startMs = cueEndMs;
    final contentStart = match.end;
    final contentEnd = k + 1 < inlineMatches.length
        ? inlineMatches[k + 1].start
        : rawText.length;
    segments.add(
      _VttSegment(startMs, rawText.substring(contentStart, contentEnd)),
    );
  }

  final words = <WordTimestamp>[];
  for (var s = 0; s < segments.length; s++) {
    final segment = segments[s];
    final nextStartMs = s + 1 < segments.length
        ? segments[s + 1].startMs
        : cueEndMs;
    final endMs = nextStartMs < segment.startMs ? segment.startMs : nextStartMs;
    final plain = segment.text.replaceAll(_tagPattern, ' ');
    words.addAll(_distribute(_extractTokens(plain), segment.startMs, endMs));
  }
  return (words: words, hasInline: true);
}

int _timestampFromGroups(RegExpMatch match, int firstGroup) {
  final hours = int.parse(match.group(firstGroup) ?? '0');
  final minutes = int.parse(match.group(firstGroup + 1)!);
  final seconds = int.parse(match.group(firstGroup + 2)!);
  final millis = int.parse(match.group(firstGroup + 3)!);
  return ((hours * 60 + minutes) * 60 + seconds) * 1000 + millis;
}

int _parseTimestamp(String raw) {
  final normalized = raw.replaceAll(',', '.').trim();
  final dot = normalized.lastIndexOf('.');
  final fraction = dot < 0 ? '0' : normalized.substring(dot + 1);
  final millis = int.parse(fraction.padRight(3, '0').substring(0, 3));
  final clockParts = (dot < 0 ? normalized : normalized.substring(0, dot))
      .split(':')
      .map(int.parse)
      .toList();
  var totalSeconds = 0;
  for (final part in clockParts) {
    totalSeconds = totalSeconds * 60 + part;
  }
  return totalSeconds * 1000 + millis;
}

List<_VttToken> _extractTokens(String text) {
  return _wordPattern
      .allMatches(text)
      .map((match) {
        final token = match.group(0)!;
        final weight = token.replaceAll(_nonAlnumPattern, '').length;
        return _VttToken(token, weight);
      })
      .where((token) => token.weight > 0)
      .toList();
}

/// 在 [startMs, endMs] 内按字符权重均分时间给 tokens（末词贴紧 endMs）。
List<WordTimestamp> _distribute(
  List<_VttToken> tokens,
  int startMs,
  int endMs,
) {
  if (tokens.isEmpty) return const [];
  if (endMs <= startMs) {
    return tokens
        .map(
          (token) => WordTimestamp(
            word: token.text,
            startTime: Duration(milliseconds: startMs),
            endTime: Duration(milliseconds: startMs),
          ),
        )
        .toList();
  }
  final totalWeight = tokens.fold<int>(0, (sum, token) => sum + token.weight);
  if (totalWeight <= 0) return const [];
  final totalDuration = endMs - startMs;
  final words = <WordTimestamp>[];
  var currentMs = startMs;
  var consumed = 0;
  for (var i = 0; i < tokens.length; i++) {
    consumed += tokens[i].weight;
    final nextMs = i == tokens.length - 1
        ? endMs
        : startMs + (totalDuration * consumed / totalWeight).round();
    words.add(
      WordTimestamp(
        word: tokens[i].text,
        startTime: Duration(milliseconds: currentMs),
        endTime: Duration(milliseconds: nextMs),
      ),
    );
    currentMs = nextMs;
  }
  return words;
}

class _VttSegment {
  final int startMs;
  final String text;

  const _VttSegment(this.startMs, this.text);
}

class _VttToken {
  final String text;
  final int weight;

  const _VttToken(this.text, this.weight);
}
