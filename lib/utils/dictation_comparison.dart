/// 听写训练：把用户输入与原文做词级 LCS 对齐，定位漏词 / 错词并给出变音提示。
library;

import '../models/german_region.dart';
import 'german_region_variants.dart';

enum DictationWordStatus { correct, wrong, missing }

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
    required this.accuracyPercent,
    required this.umlautWords,
  });

  bool get allCorrect => correctCount == expectedCount && extraCount == 0;
}

final RegExp _dictationToken = RegExp(
  r"[A-Za-zÄÖÜäöüß0-9]+(?:[-’'][A-Za-zÄÖÜäöüß0-9]+)*",
);

List<String> tokenizeDictation(String text) => _dictationToken
    .allMatches(text)
    .map((m) => m.group(0)!)
    .toList(growable: false);

String _compareForm(String word, GermanRegion region) =>
    normalizeGermanRegionToken(word.toLowerCase(), region).replaceAll('ß', 'ss');

String _foldUmlauts(String word, GermanRegion region) =>
    _compareForm(word, region)
        .replaceAll('ä', 'ae')
        .replaceAll('ö', 'oe')
        .replaceAll('ü', 'ue');

/// 是否只是变音符号 / ß 的写法差异（如 ue ↔ ü、ss ↔ ß）。
bool _isUmlautDiff(String expected, String typed, GermanRegion region) {
  final a = _compareForm(expected, region);
  final b = _compareForm(typed, region);
  return a != b && _foldUmlauts(expected, region) == _foldUmlauts(typed, region);
}

DictationResult compareDictation(
  String expected,
  String input, {
  GermanRegion region = GermanRegion.germany,
}) {
  final e = tokenizeDictation(expected);
  final t = tokenizeDictation(input);
  final n = e.length;
  final m = t.length;

  // LCS 长度表（从尾往头）
  final dp = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      dp[i][j] = _compareForm(e[i], region) == _compareForm(t[j], region)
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
    if (_compareForm(e[i], region) == _compareForm(t[j], region)) {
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
      if (_isUmlautDiff(expectedWord, typedWord, region)) {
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

  return DictationResult(
    words: marks,
    wrongPairs: wrongPairs,
    expectedCount: total,
    correctCount: correct,
    extraCount: extra,
    accuracyPercent: accuracy,
    umlautWords: umlautWords.toList(growable: false),
  );
}
