/// 听写用的分词与单词归一化：与 `compareDictation` 共用同一套词法。
library;

import '../../../models/german_region.dart';
import '../../../utils/dictation_comparison.dart';

/// 句子中的一个可听写单词。
class DictationWord {
  const DictationWord({
    required this.text,
    required this.normalized,
    required this.start,
    required this.end,
  });

  /// 原文中的写法，不含两侧标点。
  final String text;

  /// 用于比较的写法（默认宽松模式，供原有的归一化测试与挖空判重使用）。
  final String normalized;

  /// 在原文中的起止位置，左闭右开。
  final int start;
  final int end;
}

/// 提取 [text] 中的单词，忽略标点与空白；词边界与 `compareDictation` 完全一致。
List<DictationWord> tokenizeDictationWords(
  String text, {
  GermanRegion region = GermanRegion.germany,
  DictationCheckMode mode = DictationCheckMode.lenient,
}) => [
  for (final token in tokenizeDictationTokens(text))
    DictationWord(
      text: token.text,
      normalized: dictationCompareForm(token.text, region: region, mode: mode),
      start: token.start,
      end: token.end,
    ),
];

/// 把用户在一个空里填写的内容归一化，供与答案比较。
String normalizeBlankInput(
  String input, {
  GermanRegion region = GermanRegion.germany,
  DictationCheckMode mode = DictationCheckMode.standard,
}) => tokenizeDictationWords(
  input,
  region: region,
  mode: mode,
).map((word) => word.normalized).join(' ');
