/// 听写训练：把用户输入与原文做词级 LCS 对齐，定位漏词 / 错词并给出变音提示。
library;

import 'package:unorm_dart/unorm_dart.dart' as unorm;

import '../models/german_region.dart';
import 'german_region_variants.dart';

enum DictationWordStatus { correct, wrong, missing, extra }

/// 听写判定严格程度：
/// - [lenient] 只听懂即可：忽略大小写与 ß/ss 差异（旧行为）；
/// - [standard] 德语正字法：区分名词大小写、变音字母、组合字符与 ß/ss
///   （瑞士允许 ss）；数字中的小数逗号 / 千分位不会被吞掉；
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
      correctCount == expectedCount && extraCount == 0 && punctuationMatches;
}

/// 听写切词结果，保留原始文本中的偏移，供逐词高亮使用。
class DictationToken {
  final String text;
  final int start;
  final int end;

  const DictationToken({
    required this.text,
    required this.start,
    required this.end,
  });
}

/// 统一词法：
/// 1. 英文缩写（U.S. / a.m.）作为一个词；
/// 2. 带分隔符的数字（1,5 / 3,50 / 1,000 / 10:30）整体成词，分隔符不会被当成
///    可随意丢弃的标点；
/// 3. 其余字母 / 组合符号 / 数字串（允许内部撇号），连字符和标点是词边界；
/// 4. 组合符号（如 u + U+0308）跟随所属词，随后用 NFC 归一。
final RegExp _dictationToken = RegExp(
  r"(?:\p{L}\.)+\p{L}(?![\p{L}\p{M}\p{N}])\.?"
  r"|\p{N}+(?:[.,:]\p{N}+)+"
  r"|[\p{L}\p{M}\p{N}]+(?:['’‘ʼ＇`´][\p{L}\p{M}\p{N}]+)*",
  unicode: true,
);

final RegExp _apostrophe = RegExp('[’‘ʼ＇`´]');
final RegExp _abbreviation = RegExp(r'^(?:\p{L}\.)+\p{L}?$', unicode: true);
final RegExp _thousandsComma = RegExp(r'^\d{1,3}(?:,\d{3})+$');
final RegExp _thousandsDot = RegExp(r'^\d{1,3}(?:\.\d{3})+$');
const Set<String> _umlautChars = {'ä', 'ö', 'ü', 'Ä', 'Ö', 'Ü', 'ß', 'ẞ'};

List<DictationToken> tokenizeDictationTokens(String text) {
  return _dictationToken
      .allMatches(text)
      .map((match) {
        return DictationToken(
          text: match.group(0)!,
          start: match.start,
          end: match.end,
        );
      })
      .toList(growable: false);
}

List<String> tokenizeDictation(String text) =>
    tokenizeDictationTokens(text)
        .map((token) => token.text)
        .toList(growable: false);

/// 把单个词转成用于比较的规范形式。
///
/// - 先做 NFC，避免分解字符（u + U+0308）与预组字符（ü）被当成不同的词；
/// - 统一撇号写法；
/// - 数字只在确实是千分位分组时去掉分隔符，1,5 / 3,50 保留逗号，
///   因此不会与 15 / 350 等价；
/// - [DictationCheckMode.lenient] 忽略大小写与 ß/ss；standard/exam 保留大小写，
///   地区变体命中时按原词大小写形态套用规范词；
/// - 瑞士地区把 ß 视为 ss。
String dictationCompareForm(
  String word, {
  GermanRegion region = GermanRegion.germany,
  DictationCheckMode mode = DictationCheckMode.lenient,
}) {
  var form = unorm.nfc(word).replaceAll(_apostrophe, "'");
  if (_abbreviation.hasMatch(form)) {
    form = form.replaceAll('.', '');
  }
  if (_thousandsComma.hasMatch(form)) {
    form = form.replaceAll(',', '');
  }
  if (_thousandsDot.hasMatch(form)) {
    form = form.replaceAll('.', '');
  }
  final lower = form.toLowerCase();
  final mapped = normalizeGermanRegionToken(lower, region);
  if (mode == DictationCheckMode.lenient) {
    return mapped.replaceAll('ß', 'ss');
  }
  var result = form;
  if (mapped != lower) {
    result = _applyCapitalization(form, mapped);
  }
  if (region == GermanRegion.switzerland) {
    result = result.replaceAll('ß', 'ss');
  }
  return result;
}

String _applyCapitalization(String original, String mappedLower) {
  if (mappedLower.isEmpty) return mappedLower;
  final hasCasedLetters = original != original.toLowerCase();
  final isAllUpper = hasCasedLetters && original == original.toUpperCase();
  if (isAllUpper) return mappedLower.toUpperCase();
  final first = original.isEmpty ? '' : original[0];
  final startsUpper =
      first.isNotEmpty &&
      first == first.toUpperCase() &&
      first != first.toLowerCase();
  if (startsUpper) {
    return mappedLower[0].toUpperCase() + mappedLower.substring(1);
  }
  return mappedLower;
}

String _foldUmlauts(
  String word,
  GermanRegion region,
  DictationCheckMode mode,
) => dictationCompareForm(word, region: region, mode: mode)
    .replaceAll('ẞ', 'SS')
    .replaceAll('ß', 'ss')
    .replaceAll('Ä', 'Ae')
    .replaceAll('Ö', 'Oe')
    .replaceAll('Ü', 'Ue')
    .replaceAll('ä', 'ae')
    .replaceAll('ö', 'oe')
    .replaceAll('ü', 'ue');

String _stripDiacritics(String word) {
  final decomposed = unorm.nfd(word);
  final buffer = StringBuffer();
  for (final rune in decomposed.runes) {
    if (rune >= 0x0300 && rune <= 0x036F) continue;
    buffer.writeCharCode(rune);
  }
  return buffer.toString();
}

bool _hasUmlaut(String word) =>
    word.runes.any((rune) => _umlautChars.contains(String.fromCharCode(rune)));

/// 是否只是变音符号 / ß 的写法差异（如 ue ↔ ü、ss ↔ ß、u ↔ ü）。
bool _isUmlautDiff(
  String expected,
  String typed,
  GermanRegion region,
  DictationCheckMode mode,
) {
  final a = dictationCompareForm(expected, region: region, mode: mode);
  final b = dictationCompareForm(typed, region: region, mode: mode);
  if (a == b) return false;
  if (_foldUmlauts(expected, region, mode) ==
      _foldUmlauts(typed, region, mode)) {
    return true;
  }
  // 漏写变音符号（München → Munchen）也应给出变音提示；大小写差异不算，
  // 避免把「Essen → essen」误报成变音问题。
  return (a != b) &&
      (_hasUmlaut(a) || _hasUmlaut(b)) &&
      _stripDiacritics(a) == _stripDiacritics(b);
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
  for (final token in tokenizeDictationTokens(text)) {
    shape.add(_normalizePunctuation(text.substring(cursor, token.start)));
    cursor = token.end;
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
  final normalizedExpected = normalizeGermanRegionPhrases(
    unorm.nfc(expected),
    region,
  );
  final normalizedInput = normalizeGermanRegionPhrases(
    unorm.nfc(input),
    region,
  );
  final e = tokenizeDictation(normalizedExpected);
  final t = tokenizeDictation(normalizedInput);
  final n = e.length;
  final m = t.length;

  String form(String word) =>
      dictationCompareForm(word, region: region, mode: mode);
  final eForms = [for (final word in e) form(word)];
  final tForms = [for (final word in t) form(word)];

  // LCS 长度表（从尾往头）
  final dp = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      dp[i][j] = eForms[i] == tForms[j]
          ? dp[i + 1][j + 1] + 1
          : (dp[i + 1][j] >= dp[i][j + 1] ? dp[i + 1][j] : dp[i][j + 1]);
    }
  }

  // 先取出所有 LCS 匹配对，再按匹配对之间的空隙做错词/漏词对齐。
  final pairs = <(int, int)>[];
  var i = 0;
  var j = 0;
  while (i < n && j < m) {
    if (eForms[i] == tForms[j]) {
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
