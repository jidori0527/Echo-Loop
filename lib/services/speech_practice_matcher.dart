/// 跟读录音识别文本比对器。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/german_region.dart';
import '../models/speech_practice_models.dart';
import '../providers/german_region_provider.dart';
import '../utils/german_region_variants.dart';

/// 文本匹配器 provider。
final speechTranscriptMatcherProvider = Provider<SpeechTranscriptMatcher>((
  ref,
) {
  // 本 fork 即德语版：恒用德语比对（跳过英文词形还原）。
  final region = ref.watch(germanRegionProvider);
  return SpeechTranscriptMatcher(german: true, region: region);
});

class _IndexedToken {
  final String rawText;
  final String normalizedText;
  final int start;
  final int end;

  const _IndexedToken({
    required this.rawText,
    required this.normalizedText,
    required this.start,
    required this.end,
  });
}

/// 将识别文本与目标句子做宽松词级比对。
class SpeechTranscriptMatcher {
  /// 德语版：不再引入英文词形还原（lemmatizerx 对德语变位词不可靠，也会把
  /// 德语词误映射成英文 lemma）。`german`/`lemmatizer` 形参保留只为兼容旧调用点。
  SpeechTranscriptMatcher({
    bool german = true,
    Object? lemmatizer,
    this.region = GermanRegion.germany,
  });

  final GermanRegion region;

  static final RegExp _wordPattern = RegExp(
    r"[\p{Script=Latin}]+(?:['’][\p{Script=Latin}]+)?"
    r"|\d{1,2}\.\d{1,2}\.(?:\d{4}|\d{2})"
    r"|\d{1,3}(?:\.\d{3})+(?:,\d+)?"
    r"|\d{1,2}:\d{2}"
    r"|\d+(?:[.,]\d+)?",
    unicode: true,
  );

  static final RegExp _digitStart = RegExp(r'^\d');
  static final RegExp _hasLetter = RegExp(r'[\p{Script=Latin}]', unicode: true);

  /// 德语数词（含 0–100 的合成数词）：跟读时数字必须逐一命中，
  /// 否则 neun/zehn、vierzig/dreißig 这类只差一两个音的词会被宽松 LCS 放过。
  static final Set<String> _numberWordTokens = {
    for (var value = 0; value <= 100; value++) _germanNumber(value),
    _germanNumber(1000),
  };

  /// 否定词（德语 + 英语）。复述时原文与复述只在一边出现，语义可能相反，
  /// 与网关 `_basic_coverage` 同口径：折减一半，不给高评级。
  static const Set<String> _negationTokens = {
    'nicht',
    'kein',
    'keine',
    'keinen',
    'keinem',
    'keiner',
    'keines',
    'nein',
    'nie',
    'niemals',
    'nichts',
    'niemand',
    'weder',
    'ohne',
    'not',
    'no',
    'never',
    'nothing',
    'nobody',
    'none',
    'neither',
    'nor',
    'without',
  };

  static const Set<String> _criticalTokens = {
    // 冠词/限定词
    'der', 'die', 'das', 'den', 'dem', 'des',
    'ein', 'eine', 'einen', 'einem', 'einer', 'eines',
    // 常见介词
    'in', 'im', 'am', 'an', 'auf', 'aus', 'bei', 'mit', 'nach', 'seit',
    'von', 'vom', 'vor', 'zu', 'zum', 'zur', 'über', 'unter', 'zwischen',
    'durch', 'für', 'gegen', 'ohne', 'um',
    // 助动词/情态动词
    'bin', 'bist', 'ist', 'sind', 'war', 'waren', 'hat', 'haben', 'hatte',
    'hatten', 'wird', 'werden', 'wurde', 'wurden', 'kann', 'können',
    'muss', 'müssen', 'will', 'wollen', 'soll', 'sollen', 'darf', 'dürfen',
    // 否定词：漏读后句意可能完全相反（nicht/kein 等），跟读必须逐一说出。
    'nicht', 'kein', 'keine', 'keinen', 'keinem', 'keiner', 'keines',
    'nein', 'nie', 'niemals', 'nichts', 'niemand', 'weder',
  };

  /// 计算识别文本与目标文本的覆盖率，并输出 transcript 高亮片段。
  ///
  /// 规则：
  /// - 只保留字母词（德语版含 äöüß）
  /// - 全部小写
  /// - 英文模式做词形还原；德语模式（german=true）跳过英文还原
  /// - 使用 token 级 LCS，保留基本词序
  /// - [retellMode]：复述口径，与网关 `_basic_coverage` 一致 —— 覆盖率按
  ///   `2*匹配词数 / (原文字数 + 识别字数)`（多说/漏说都扣），且原文/复述的
  ///   否定词只在一边出现时折减 0.5；跟读（false）保持「原文召回率」口径。
  SpeechMatchResult evaluate({
    required String referenceText,
    required String transcript,
    bool retellMode = false,
  }) {
    final trimmedTranscript = transcript.trim();
    final targetTokens = _tokenize(referenceText);
    final recognizedTokens = _tokenize(trimmedTranscript);

    if (recognizedTokens.isEmpty) {
      return const SpeechMatchResult(
        status: SpeechPracticeAttemptStatus.noEnglishDetected,
        finalTranscript: '',
        score: 0,
        matchedTokenCount: 0,
        totalTargetTokenCount: 0,
        recognizedEnglishTokenCount: 0,
        transcriptSegments: [],
        referenceSegments: [],
      );
    }

    final targetExpansion = _expandWords(targetTokens);
    final recognizedExpansion = _expandWords(recognizedTokens);
    final alignment = _findMatchedIndexes(
      targetExpansion.words,
      recognizedExpansion.words,
    );
    final matchedReferenceTokenIndexes = <int>{
      for (final index in alignment.referenceIndexes)
        targetExpansion.tokenIndexes[index],
    };
    final matchedTranscriptTokenIndexes = <int>{
      for (final index in alignment.transcriptIndexes)
        recognizedExpansion.tokenIndexes[index],
    };

    final totalTargetTokenCount = targetTokens.length;
    final matchedTokenCount = matchedReferenceTokenIndexes.length;
    final totalTargetWordCount = targetExpansion.words.length;
    final matchedWordCount = alignment.referenceIndexes.length;
    var score = totalTargetWordCount == 0
        ? 0.0
        : matchedWordCount / totalTargetWordCount;

    // 数字词/时间/日期必须完整命中：原文里的「14:30」「neun」不能被
    // 「vierzehn Uhr vierzig」「zehn」这种近似说法混过去。
    final targetWordIndexesByToken = <int, Set<int>>{};
    for (var wordIndex = 0;
        wordIndex < targetExpansion.words.length;
        wordIndex++) {
      targetWordIndexesByToken
          .putIfAbsent(targetExpansion.tokenIndexes[wordIndex], () => <int>{})
          .add(wordIndex);
    }
    final hasNumberMismatch = !retellMode &&
        targetExpansion.tokenIndexes.any((tokenIndex) {
          final token = targetTokens[tokenIndex];
          final isNumber = _digitStart.hasMatch(token.rawText) ||
              _numberWordTokens.contains(token.normalizedText);
          if (!isNumber) return false;
          final wordIndexes = targetWordIndexesByToken[tokenIndex]!;
          return wordIndexes.any(
            (wordIndex) => !alignment.referenceIndexes.contains(wordIndex),
          );
        });

    // 跟读时多说否定词同样改变句意（「Ich komme heute.」→「… nicht.」），
    // 与漏读否定词同等处理：未对齐到原文的否定词出现在识别文本里即判失败。
    final hasAddedNegation = !retellMode &&
        recognizedExpansion.words.asMap().entries.any(
          (entry) =>
              _negationTokens.contains(entry.value) &&
              !alignment.transcriptIndexes.contains(entry.key),
        );
    if (retellMode && totalTargetWordCount > 0) {
      final denominator =
          totalTargetWordCount + recognizedExpansion.words.length;
      score = (2.0 * matchedWordCount) / denominator;
      final targetHasNegation = targetExpansion.words.any(
        _negationTokens.contains,
      );
      final transcriptHasNegation = recognizedExpansion.words.any(
        _negationTokens.contains,
      );
      if (targetHasNegation != transcriptHasNegation) score *= 0.5;
    }

    // 跟读要求更严：覆盖率 >= 0.85，且目标句里的冠词/介词/助词等虚词一个都不能漏；
    // 复述口径保持 F1 覆盖率 >= 0.5（复述本来允许换词）。
    final hasMissingCritical =
        !retellMode &&
        targetTokens.asMap().entries.any(
          (e) =>
              _criticalTokens.contains(e.value.normalizedText) &&
              !matchedReferenceTokenIndexes.contains(e.key),
        );

    // 语义已被判为不一致时，把分数压到通过线以下（仍保留原召回率用于展示
    // 红字高亮），避免用户看到「100% 但未通过」以为评分坏了。
    if (!retellMode && (hasAddedNegation || hasNumberMismatch) && score > 0.84) {
      score = 0.84;
    }

    return SpeechMatchResult(
      status: !hasMissingCritical &&
              !hasAddedNegation &&
              !hasNumberMismatch &&
              score >= (retellMode ? 0.5 : 0.85)
          ? SpeechPracticeAttemptStatus.passed
          : SpeechPracticeAttemptStatus.belowThreshold,
      finalTranscript: trimmedTranscript,
      score: score,
      matchedTokenCount: matchedTokenCount,
      totalTargetTokenCount: totalTargetTokenCount,
      recognizedEnglishTokenCount: recognizedTokens.length,
      transcriptSegments: _buildTranscriptSegments(
        originalTranscript: trimmedTranscript,
        recognizedTokens: recognizedTokens,
        matchedTokenIndexes: matchedTranscriptTokenIndexes,
      ),
      referenceSegments: _buildTranscriptSegments(
        originalTranscript: referenceText,
        recognizedTokens: targetTokens,
        matchedTokenIndexes: matchedReferenceTokenIndexes,
      ),
    );
  }

  /// 把 token 的归一文本按空格拆成词（数字展开会得到多个词，如
  /// 「9,30」→「neun Komma drei null」），同时记录每个词属于哪个 token。
  ({List<String> words, List<int> tokenIndexes}) _expandWords(
    List<_IndexedToken> tokens,
  ) {
    final words = <String>[];
    final tokenIndexes = <int>[];
    final timePattern = RegExp(r'^\d{1,2}:\d{2}$');
    for (var index = 0; index < tokens.length; index++) {
      // 时间后的独立「Uhr」（14:30 Uhr）已由时间展开带了 uhr，不再重复；
      // 直接跟在时间后的 uhr 与分钟数不相邻，不能只靠上面的相邻去重。
      if (tokens[index].rawText.toLowerCase() == 'uhr' &&
          index > 0 &&
          timePattern.hasMatch(tokens[index - 1].rawText)) {
        continue;
      }
      for (final word in tokens[index].normalizedText.split(' ')) {
        if (word.isEmpty) continue;
        if (word == 'uhr' && words.isNotEmpty && words.last == 'uhr') {
          continue;
        }
        words.add(word);
        tokenIndexes.add(index);
      }
    }
    return (words: words, tokenIndexes: tokenIndexes);
  }

  List<_IndexedToken> _tokenize(String text) {
    // 没有任何字母（纯数字/纯中文）视为「没识别出德语」，交给上层报未检测到。
    if (!_hasLetter.hasMatch(text)) return const [];
    return _wordPattern
        .allMatches(text)
        .map((match) {
          final raw = match.group(0) ?? '';
          // 数字就地转成德语数词（21 → einundzwanzig），索引仍与原文对齐，
          // 高亮片段不会因为替换而错位。
          final normalized = _digitStart.hasMatch(raw)
              ? _lemmatize(_numberToWords(raw))
              : _lemmatize(raw);
          return _IndexedToken(
            rawText: raw,
            normalizedText: normalized,
            start: match.start,
            end: match.end,
          );
        })
        .where((token) => token.normalizedText.isNotEmpty)
        .toList();
  }

  /// 「21」→ einundzwanzig，「199」→ einhundertneunundneunzig，
  /// 「9,30」→ neun Komma drei null，「1.234,56」→ eintausendzweihundertvierundvierzig Komma ...
  /// 「28.12.2026」→ achtundzwanzigsten zwölften zweitausendsechsundzwanzig，
  /// 「14:30」→ vierzehn uhr dreißig。
  String _numberToWords(String raw) {
    final dateMatch = RegExp(r'^(\d{1,2})\.(\d{1,2})\.(\d{4}|\d{2})$')
        .firstMatch(raw);
    if (dateMatch != null) {
      final day = int.tryParse(dateMatch.group(1)!);
      final month = int.tryParse(dateMatch.group(2)!);
      final year = int.tryParse(dateMatch.group(3)!);
      if (day != null &&
          month != null &&
          year != null &&
          day >= 1 &&
          day <= 31 &&
          month >= 1 &&
          month <= 12) {
        // 日期读作 dative 序数词：am achtundzwanzigsten zwölften …
        return '${_ordinal(day)}n ${_ordinal(month)}n ${_germanNumber(year)}';
      }
    }
    final timeMatch = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(raw);
    if (timeMatch != null) {
      final hour = int.tryParse(timeMatch.group(1)!);
      final minute = int.tryParse(timeMatch.group(2)!);
      if (hour != null && minute != null && hour < 24 && minute < 60) {
        // 整点读作「acht Uhr」，不额外说 null；「14:30」仍是「vierzehn Uhr dreißig」。
        return minute == 0
            ? '${_germanNumber(hour)} uhr'
            : '${_germanNumber(hour)} uhr ${_germanNumber(minute)}';
      }
    }
    final thousands = RegExp(r'^(\d{1,3}(?:\.\d{3})+)(?:,(\d+))?$')
        .firstMatch(raw);
    if (thousands != null) {
      final integerPart = int.tryParse(thousands.group(1)!.replaceAll('.', ''));
      if (integerPart != null) {
        final head = _germanNumber(integerPart);
        final decimalsRaw = thousands.group(2);
        if (decimalsRaw == null) return head;
        return '$head Komma ${_digitsToWords(decimalsRaw)}';
      }
    }
    if (raw.contains(',') || raw.contains('.')) {
      final parts = raw.split(RegExp(r'[,.]'));
      final head = int.tryParse(parts.first);
      if (head == null) return raw;
      return '${_germanNumber(head)} Komma ${_digitsToWords(parts.last)}';
    }
    final value = int.tryParse(raw);
    if (value == null || value > 999999) return raw;
    return _germanNumber(value);
  }

  String _digitsToWords(String digits) =>
      digits.split('').map((d) => _belowTwenty[int.tryParse(d) ?? 0]).join(' ');

  /// 德语序数词（基础形，1. → erste，3. → dritte，28. → achtundzwanzigste）。
  String _ordinal(int value) {
    if (value == 1) return 'erste';
    if (value == 3) return 'dritte';
    if (value == 7) return 'siebte';
    if (value == 8) return 'achte';
    final base = _germanNumber(value);
    return value < 20 ? '${base}te' : '${base}ste';
  }

  /// 德语归一：小写 + 地区词汇归一 + `ß`→`ss`（ASR 对 Straße/Strasse 两种写法都会输出）+ 弯撇号归一。
  String _lemmatize(String token) => normalizeGermanRegionToken(
    token.toLowerCase().replaceAll('’', "'"),
    region,
  ).replaceAll('ß', 'ss');

  static const List<String> _belowTwenty = [
    'null',
    'eins',
    'zwei',
    'drei',
    'vier',
    'fünf',
    'sechs',
    'sieben',
    'acht',
    'neun',
    'zehn',
    'elf',
    'zwölf',
    'dreizehn',
    'vierzehn',
    'fünfzehn',
    'sechzehn',
    'siebzehn',
    'achtzehn',
    'neunzehn',
  ];

  static const List<String> _tens = [
    '',
    '',
    'zwanzig',
    'dreißig',
    'vierzig',
    'fünfzig',
    'sechzig',
    'siebzig',
    'achtzig',
    'neunzig',
  ];

  static String _germanNumber(int value) {
    if (value < 20) return _belowTwenty[value];
    if (value < 100) {
      final tens = value ~/ 10;
      final ones = value % 10;
      if (ones == 0) return _tens[tens];
      final one = ones == 1 ? 'ein' : _belowTwenty[ones];
      return '${one}und${_tens[tens]}';
    }
    if (value < 1000) {
      final hundreds = value ~/ 100;
      final rest = value % 100;
      final head = '${hundreds == 1 ? 'ein' : _belowTwenty[hundreds]}hundert';
      return rest == 0 ? head : '$head${_germanNumber(rest)}';
    }
    final thousands = value ~/ 1000;
    final rest = value % 1000;
    final head = '${thousands == 1 ? 'ein' : _germanNumber(thousands)}tausend';
    return rest == 0 ? head : '$head${_germanNumber(rest)}';
  }

  ({Set<int> referenceIndexes, Set<int> transcriptIndexes}) _findMatchedIndexes(
    List<String> referenceTokens,
    List<String> transcriptTokens,
  ) {
    if (referenceTokens.isEmpty || transcriptTokens.isEmpty) {
      return (
        referenceIndexes: const <int>{},
        transcriptIndexes: const <int>{},
      );
    }

    final rows = referenceTokens.length + 1;
    final cols = transcriptTokens.length + 1;
    final dp = List.generate(rows, (_) => List.filled(cols, 0));

    for (var i = 1; i < rows; i++) {
      for (var j = 1; j < cols; j++) {
        if (referenceTokens[i - 1] == transcriptTokens[j - 1]) {
          dp[i][j] = dp[i - 1][j - 1] + 1;
        } else {
          dp[i][j] = dp[i - 1][j] > dp[i][j - 1] ? dp[i - 1][j] : dp[i][j - 1];
        }
      }
    }

    final matchedReferenceIndexes = <int>{};
    final matchedTranscriptIndexes = <int>{};
    var i = referenceTokens.length;
    var j = transcriptTokens.length;
    while (i > 0 && j > 0) {
      if (referenceTokens[i - 1] == transcriptTokens[j - 1]) {
        matchedReferenceIndexes.add(i - 1);
        matchedTranscriptIndexes.add(j - 1);
        i -= 1;
        j -= 1;
      } else if (dp[i - 1][j] >= dp[i][j - 1]) {
        i -= 1;
      } else {
        j -= 1;
      }
    }
    return (
      referenceIndexes: matchedReferenceIndexes,
      transcriptIndexes: matchedTranscriptIndexes,
    );
  }

  List<SpeechTranscriptSegment> _buildTranscriptSegments({
    required String originalTranscript,
    required List<_IndexedToken> recognizedTokens,
    required Set<int> matchedTokenIndexes,
  }) {
    if (originalTranscript.isEmpty) {
      return const [];
    }

    final segments = <SpeechTranscriptSegment>[];
    var cursor = 0;
    for (var index = 0; index < recognizedTokens.length; index++) {
      final token = recognizedTokens[index];
      if (cursor < token.start) {
        segments.add(
          SpeechTranscriptSegment(
            text: originalTranscript.substring(cursor, token.start),
            isMatched: false,
          ),
        );
      }
      segments.add(
        SpeechTranscriptSegment(
          text: originalTranscript.substring(token.start, token.end),
          isMatched: matchedTokenIndexes.contains(index),
        ),
      );
      cursor = token.end;
    }

    if (cursor < originalTranscript.length) {
      segments.add(
        SpeechTranscriptSegment(
          text: originalTranscript.substring(cursor),
          isMatched: false,
        ),
      );
    }
    return segments;
  }
}
