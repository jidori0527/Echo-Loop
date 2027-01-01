/// 德语素材难度启发式分析：基于句长、语速、词长、从句/虚拟式标记估算 CEFR 等级。
///
/// 不依赖外部模型，离线在字幕落库时计算；规则面向「德语听力素材」口播场景。
library;

enum GermanCefrLevel {
  a1('A1'),
  a2('A2'),
  b1('B1'),
  b2('B2'),
  c1('C1'),
  c2('C2');

  final String code;
  const GermanCefrLevel(this.code);

  /// 从已持久化的 CEFR 标签读取枚举；未知值返回 null。
  static GermanCefrLevel? fromCode(String? value) {
    for (final level in values) {
      if (level.code == value) return level;
    }
    return null;
  }
}

class GermanDifficultyResult {
  final GermanCefrLevel level;
  final int score;
  final int wordCount;
  final double avgSentenceLength;
  final double speechRate;

  const GermanDifficultyResult({
    required this.level,
    required this.score,
    required this.wordCount,
    required this.avgSentenceLength,
    required this.speechRate,
  });
}

final RegExp _wordPattern = RegExp(
  r"[A-Za-zÄÖÜäöüß]+(?:[-’'][A-Za-zÄÖÜäöüß]+)*",
);

/// 从句 / 虚拟式 / 被动等复杂结构标记（按词边界统计）。
final RegExp _complexPattern = RegExp(
  r'\b(weil|dass|obwohl|während|sobald|nachdem|bevor|falls|sodass|damit|'
  r'deren|dessen|welcher|welche|welchen|welches|worden|würde|würden|'
  r'hätte|hätten|wäre|wären|müsste|könnten|könnte)\b',
  caseSensitive: false,
);

/// 从 SRT 文本剥离序号/时间码/标签，拼成纯文本。
String plainTextFromSrt(String srt) {
  final lines = <String>[];
  for (final raw in srt.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    if (RegExp(r'^\d+$').hasMatch(line)) continue;
    if (line.contains('-->')) continue;
    if (line == 'WEBVTT' || line.startsWith('WEBVTT')) continue;
    final stripped = line.replaceAll(RegExp(r'<[^>]*>'), '').trim();
    if (stripped.isNotEmpty) lines.add(stripped);
  }
  return lines.join(' ');
}

GermanDifficultyResult analyzeGermanDifficulty(
  String text, {
  int durationSeconds = 0,
  int cueCount = 0,
}) {
  final words = _wordPattern.allMatches(text).map((m) => m.group(0)!).toList();
  final wordCount = words.length;
  if (wordCount == 0) {
    return const GermanDifficultyResult(
      level: GermanCefrLevel.a1,
      score: 0,
      wordCount: 0,
      avgSentenceLength: 0,
      speechRate: 0,
    );
  }

  final punchCount = RegExp(r'[.?!]').allMatches(text).length;
  // 完全没有句末标点的字幕（自动转写/摘录常见）按字幕条数估句界，
  // 否则整篇会被当成一句，语速和句长同时失真。
  final sentenceCount = (punchCount == 0 && cueCount > 0 ? cueCount : punchCount)
      .clamp(1, wordCount);
  final avgSentenceLength = wordCount / sentenceCount;
  final speechRate = durationSeconds > 0
      ? wordCount * 60 / durationSeconds
      : 0.0;
  final longWords = words.where((w) => w.length >= 10).length;
  final longWordRatio = longWords / wordCount;
  final avgWordLength =
      words.fold<int>(0, (sum, w) => sum + w.length) / wordCount;
  final complexMarkers = _complexPattern.allMatches(text).length;
  final complexPer100 = wordCount > 0 ? complexMarkers * 100 / wordCount : 0.0;

  var score = 0;
  // 句长：平均每句词数
  if (avgSentenceLength > 20) {
    score += 34;
  } else if (avgSentenceLength > 15) {
    score += 26;
  } else if (avgSentenceLength > 11) {
    score += 16;
  } else if (avgSentenceLength > 7) {
    score += 8;
  }
  // 语速：词/分钟（没有时长数据时不评分）
  if (speechRate > 0) {
    if (speechRate > 160) {
      score += 20;
    } else if (speechRate > 130) {
      score += 12;
    } else if (speechRate > 105) {
      score += 5;
    }
  }
  // 长词比例（复合词/派生词密集度，≥10 字母）
  if (longWordRatio > 0.30) {
    score += 18;
  } else if (longWordRatio > 0.20) {
    score += 12;
  } else if (longWordRatio > 0.12) {
    score += 6;
  }
  // 平均词长
  if (avgWordLength >= 7) {
    score += 12;
  } else if (avgWordLength >= 6) {
    score += 8;
  } else if (avgWordLength >= 5) {
    score += 4;
  }
  // 复杂句法标记密度
  if (complexPer100 > 4) {
    score += 18;
  } else if (complexPer100 > 2.5) {
    score += 12;
  } else if (complexPer100 > 1) {
    score += 6;
  }

  final level = switch (score) {
    < 10 => GermanCefrLevel.a1,
    < 28 => GermanCefrLevel.a2,
    < 48 => GermanCefrLevel.b1,
    < 68 => GermanCefrLevel.b2,
    < 86 => GermanCefrLevel.c1,
    _ => GermanCefrLevel.c2,
  };

  return GermanDifficultyResult(
    level: level,
    score: score,
    wordCount: wordCount,
    avgSentenceLength: avgSentenceLength,
    speechRate: speechRate,
  );
}

/// 从 SRT 估算等级；词数太少（<8）返回 null，避免把短句误标成 A1。
///
/// 语速用首条字幕开始到最后一条结束的「实际发声跨度」而不是整段音频时长
/// （长片头片尾不会把语速拉低）；无标点时用字幕条数辅助估句界。
GermanCefrLevel? estimateGermanDifficultyFromSrt(
  String srt, {
  int durationSeconds = 0,
}) {
  final text = plainTextFromSrt(srt);
  var cueCount = 0;
  Duration? firstStart;
  Duration? lastEnd;
  final timeLine = RegExp(
    r'(\d+):(\d+):(\d+)[,.](\d+)\s*-->\s*(\d+):(\d+):(\d+)[,.](\d+)',
  );
  for (final match in timeLine.allMatches(srt)) {
    cueCount++;
    int ms(int h, int m, int s, String frac) =>
        ((h * 60 + m) * 60 + s) * 1000 + int.parse(frac.padRight(3, '0').substring(0, 3));
    final start = Duration(
      milliseconds: ms(
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
        match.group(4)!,
      ),
    );
    final end = Duration(
      milliseconds: ms(
        int.parse(match.group(5)!),
        int.parse(match.group(6)!),
        int.parse(match.group(7)!),
        match.group(8)!,
      ),
    );
    if (firstStart == null || start < firstStart) firstStart = start;
    if (lastEnd == null || end > lastEnd) lastEnd = end;
  }
  var effectiveSeconds = durationSeconds;
  if (firstStart != null && lastEnd != null) {
    final span = (lastEnd - firstStart).inSeconds;
    if (span > 0) effectiveSeconds = span;
  }
  final result = analyzeGermanDifficulty(
    text,
    durationSeconds: effectiveSeconds,
    cueCount: cueCount,
  );
  if (result.wordCount < 8) return null;
  return result.level;
}
