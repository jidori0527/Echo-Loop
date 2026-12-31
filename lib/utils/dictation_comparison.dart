/// 听写训练：把用户输入与原文做词级 LCS 对齐，定位漏词 / 错词并给出变音提示。
library;

import '../models/german_region.dart';
import 'german_region_variants.dart';

enum DictationWordStatus { correct, wrong, missing, extra }

/// 听写判定严格程度：
/// - [lenient] 只听懂即可：忽略大小写与 ß/ss 差异（旧行为）；
/// - [standard] 德语正字法：区分大小写、变音字母与 ß/ss（瑞士允许 ss）；
/// - [exam] 在 standard 基础上还检查标点。
enum DictationCheckMode { lenient, standard, exam }

class DictationWordMark {
  final String expected;
  final String? typed;
  final DictationWordStatus status;

  const DictationWordMark({
    required this.expected,
    this.typed,
    required this.status,
  });
}

class DictationWrongPair {
  final String expected;
  final String typed;

  const DictationWrongPair({required this.expected, required this.typed});
}

class DictationResult {
  final List<DictationWordMark> words;
  final List<DictationWrongPair> wrongPairs;

  /// 原文总词数（含漏词）
  final int expectedCount;

  /// 匹配正确的词数
  final int correctCount;

  /// 用户多写的词数
  final int extraCount;

  /// 用户多写的词（按出现顺序）
  final List<String> extraWords;

  /// 标点是否与原文一致（仅 exam 模式影响 allCorrect）
  final bool punctuationMatches;

  /// 0-100；分母取原文词数与输入词数的较大值，多写词也扣分。
  final int accuracyPercent;

  /// 含 ä/ö/ü/ß 但用户用 ae/oe/ue/ss 等写法，且只差变音符号的词
  final List<String> umlautWords;

  const DictationResult({
    required this.words,
    required this.wrongPairs,
    required this.expectedCount,
    required this.correctCount,
    required this.extraCount,
    required this.extraWords,
    required this.punctuationMatches,
    required this.accuracyPercent,
    required this.umlautWords,
  });

  bool get allCorrect =>
      correctCount == expectedCount &&
      extraCount == 0 &&
      punctuationMatches;
}

final RegExp _dictationToken = RegExp(
  r"[\p{L}\p{N}]+(?:[-’'][\p{L}\p{N}]+)*",
  unicode: true,
);

List<String> tokenizeDictation(String text) => _dictationToken
    .allMatches(text)
    .map((m) => m.group(0)!)
    .toList(growable: false);

/// 组合变音符 → 预组字符。iOS 某些键盘/输入源会产生分解形式
/// （u + U+0308），外观与 ü 完全相同，必须先归一，否则危害视觉一致的字符
/// 只得 20% 的分数。
const Map<int, Map<String, String>> _combiningMarks = {
  0x0308: {
    'a': 'ä', 'o': 'ö', 'u': 'ü', 'A': 'Ä', 'O': 'Ö', 'U': 'Ü', 'y': 'ÿ',
  },
  0x0301: {
    'a': 'á', 'e': 'é', 'i': 'í', 'o': 'ó', 'u': 'ú', 'y': 'ý',
    'c': 'ć', 'n': 'ń', 's': 'ś', 'z': 'ź',
    'A': 'Á', 'E': 'É', 'I': 'Í', 'O': 'Ó', 'U': 'Ú',
    'C': 'Ć', 'N': 'Ń', 'S': 'Ś', 'Z': 'Ź',
  },
  0x0300: {'a': 'à', 'e': 'è', 'i': 'ì', 'o': 'ò', 'u': 'ù'},
  0x0302: {'a': 'â', 'e': 'ê', 'i': 'î', 'o': 'ô', 'u': 'û'},
  0x0303: {'a': 'ã', 'n': 'ñ', 'o': 'õ', 'A': 'Ã', 'N': 'Ñ', 'O': 'Õ'},
  0x030A: {'a': 'å', 'A': 'Å'},
  0x0327: {'c': 'ç', 'C': 'Ç'},
};

String _composeGermanDiacritics(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final mark = _combiningMarks[rune];
    if (mark != null && buffer.isNotEmpty) {
      final current = buffer.toString();
      final last = current[current.length - 1];
      final composed = mark[last];
      if (composed != null) {
        buffer.clear();
        buffer.write(current.substring(0, current.length - 1));
        buffer.write(composed);
        continue;
      }
    }
    buffer.writeCharCode(rune);
  }
  return buffer.toString();
}

String _compareForm(
  String word,
  GermanRegion region,
  DictationCheckMode mode,
) {
  final lower = word.toLowerCase();
  final mapped = normalizeGermanRegionToken(lower, region);
  if (mode == DictationCheckMode.lenient) {
    return mapped.replaceAll('ß', 'ss');
  }
  // standard/exam 保留大小写；地区变体命中时把规范词首字母按原词大写。
  var form = word;
  if (mapped != lower) {
    final isCapitalized =
        word.isNotEmpty && word[0] != word[0].toLowerCase();
    form = isCapitalized && mapped.isNotEmpty
        ? mapped[0].toUpperCase() + mapped.substring(1)
        : mapped;
  }
  if (region == GermanRegion.switzerland) {
    return form.replaceAll('ß', 'ss');
  }
  return form;
}

String _foldUmlauts(
  String word,
  GermanRegion region,
  DictationCheckMode mode,
) => _compareForm(word, region, mode)
    .replaceAll('ß', 'ss')
    .replaceAll('ä', 'ae')
    .replaceAll('ö', 'oe')
    .replaceAll('ü', 'ue');

/// 是否只是变音符号 / ß 的写法差异（如 ue ↔ ü、ss ↔ ß）。
bool _isUmlautDiff(
  String expected,
  String typed,
  GermanRegion region,
  DictationCheckMode mode,
) {
  final a = _compareForm(expected, region, mode);
  final b = _compareForm(typed, region, mode);
  return a != b &&
      _foldUmlauts(expected, region, mode) ==
          _foldUmlauts(typed, region, mode);
}

String _normalizePunctuation(String text) => text
    .replaceAll(RegExp(r'\s+'), '')
    .replaceAll('’', "'")
    .replaceAll('‘', "'")
    .replaceAll('“', '"')
    .replaceAll('”', '"')
    .replaceAll('–', '-')
    .replaceAll('—', '-');

/// 标点形状：词前、词间、词后的标点逐段记录。只看字符集合会把
/// 「Wir essen, Oma!」与「Wir, essen Oma!」判成一致。
List<String> _punctuationShape(String text) {
  final shape = <String>[];
  var cursor = 0;
  for (final match in _dictationToken.allMatches(text)) {
    shape.add(_normalizePunctuation(text.substring(cursor, match.start)));
    cursor = match.end;
  }
  shape.add(_normalizePunctuation(text.substring(cursor)));
  return shape;
}

DictationResult compareDictation(
  String expected,
  String input, {
  GermanRegion region = GermanRegion.germany,
  DictationCheckMode mode = DictationCheckMode.lenient,
}) {
  final normalizedExpected =
      normalizeGermanRegionPhrases(_composeGermanDiacritics(expected), region);
  final normalizedInput =
      normalizeGermanRegionPhrases(_composeGermanDiacritics(input), region);
  final e = tokenizeDictation(normalizedExpected);
  final t = tokenizeDictation(normalizedInput);
  final n = e.length;
  final m = t.length;

  // LCS 长度表（从尾往头）
  final dp = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      dp[i][j] = _compareForm(e[i], region, mode) ==
              _compareForm(t[j], region, mode)
          ? dp[i + 1][j + 1] + 1
          : (dp[i + 1][j] >= dp[i][j + 1]
                ? dp[i + 1][j]
                : dp[i][j + 1]);
    }
  }

  // 先取出所有 LCS 匹配对，再按匹配对之间的空隙做错词/漏词对齐。
  final pairs = <(int, int)>[];
  var i = 0;
  var j = 0;
  while (i < n && j < m) {
    if (_compareForm(e[i], region, mode) ==
        _compareForm(t[j], region, mode)) {
      pairs.add((i, j));
      i++;
      j++;
    } else if (dp[i + 1][j] >= dp[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }

  final marks = <DictationWordMark>[];
  final wrongPairs = <DictationWrongPair>[];
  final extraWords = <String>[];
  final umlautWords = <String>{};
  var correct = 0;
  var extra = 0;

  void addBlock(int eStart, int eEnd, int tStart, int tEnd) {
    final eCount = eEnd - eStart;
    final tCount = tEnd - tStart;
    final paired = eCount < tCount ? eCount : tCount;
    for (var k = 0; k < paired; k++) {
      final expectedWord = e[eStart + k];
      final typedWord = t[tStart + k];
      marks.add(
        DictationWordMark(
          expected: expectedWord,
          typed: typedWord,
          status: DictationWordStatus.wrong,
        ),
      );
      if (wrongPairs.length < 12) {
        wrongPairs.add(
          DictationWrongPair(expected: expectedWord, typed: typedWord),
        );
      }
      if (_isUmlautDiff(expectedWord, typedWord, region, mode)) {
        umlautWords.add(expectedWord);
      }
    }
    for (var k = paired; k < eCount; k++) {
      marks.add(
        DictationWordMark(
          expected: e[eStart + k],
          status: DictationWordStatus.missing,
        ),
      );
    }
    for (var k = paired; k < tCount; k++) {
      extra++;
      final typedWord = t[tStart + k];
      extraWords.add(typedWord);
      marks.add(
        DictationWordMark(
          expected: typedWord,
          typed: typedWord,
          status: DictationWordStatus.extra,
        ),
      );
    }
  }

  var ePrev = 0;
  var tPrev = 0;
  for (final (ei, tj) in pairs) {
    addBlock(ePrev, ei, tPrev, tj);
    marks.add(
      DictationWordMark(
        expected: e[ei],
        typed: t[tj],
        status: DictationWordStatus.correct,
      ),
    );
    correct++;
    ePrev = ei + 1;
    tPrev = tj + 1;
  }
  addBlock(ePrev, n, tPrev, m);

  final total = n;
  final denominator = n > m ? n : m;
  final accuracy = denominator == 0
      ? (input.trim().isEmpty && expected.trim().isEmpty ? 100 : 0)
      : (correct * 100 / denominator).round();

  final expectedShape = _punctuationShape(normalizedExpected);
  final inputShape = _punctuationShape(normalizedInput);
  final punctuationMatches =
      mode != DictationCheckMode.exam ||
      (expectedShape.length == inputShape.length &&
          List.generate(
            expectedShape.length,
            (i) => expectedShape[i] == inputShape[i],
          ).every((same) => same));

  return DictationResult(
    words: marks,
    wrongPairs: wrongPairs,
    expectedCount: total,
    correctCount: correct,
    extraCount: extra,
    extraWords: extraWords,
    punctuationMatches: punctuationMatches,
    accuracyPercent: accuracy,
    umlautWords: umlautWords.toList(growable: false),
  );
}
