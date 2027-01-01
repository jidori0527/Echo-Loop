/// 字幕文本清理：去掉行首的对白破折号。
///
/// 影视/剧集字幕常用行首 `-`（或 `–`/`—`）区分说话人，例如 `- Wer ist Yara?`。
/// 在学习 App 里这个破折号会变成一个无意义的独立 token，干扰断句、跟读对齐与
/// 词级时间戳。这里只清理“行首 + 破折号 + 空白 + 有正文”的情形：
/// - 词中连字符（`E-Mail`）、数字区间（`1990–1995`）、负数（`-5 Grad`）不动；
/// - 整行只有破折号/空白时原样保留，避免把字幕行清成空句。
library;

final RegExp _dialogueDashAtLineStart = RegExp(
  '^([ \\t]*)[-\u2012\u2013\u2014\u2212][ \\t]+',
);

/// 去掉文本行首的对白破折号（支持多行文本，如整段 SRT）。
///
/// 连续多个破折号（`- - Text`）会一并去掉；返回清理后的文本。
String stripDialogueDashPrefix(String text) {
  if (!text.contains('\n')) return _stripLineDialogueDash(text);
  final lines = text.split('\n');
  for (var i = 0; i < lines.length; i++) {
    lines[i] = _stripLineDialogueDash(lines[i]);
  }
  return lines.join('\n');
}

String _stripLineDialogueDash(String line) {
  var result = line;
  while (true) {
    final next = result.replaceFirstMapped(
      _dialogueDashAtLineStart,
      (match) => match.group(1) ?? '',
    );
    if (next == result) break;
    result = next;
  }
  return result.trim().isEmpty ? line : result;
}
