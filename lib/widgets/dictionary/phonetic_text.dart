/// 词典音标文本展示
///
/// 在线词典与 AI 词典共用：统一处理外层斜杠与方括号包裹，只保留一层展示。
library;

import 'package:flutter/material.dart';

/// 将词典音标格式化为界面展示文本。
///
/// - 剥离外层成对斜杠（含多层），再只补一层 `/.../`；
/// - `[...]` 表示语音标音时保留方括号，不再套额外斜杠；
/// - 只处理包裹符号，不改动内部音标字符。
String formatPhonetic(String phonetic) {
  var core = phonetic.trim();
  if (core.isEmpty) return '';
  core = core.replaceAll(RegExp(r'^/+\s*|\s*/+$'), '').trim();
  if (core.isEmpty) return '';
  if (core.length >= 2 && core.startsWith('[') && core.endsWith(']')) {
    return core;
  }
  return '/$core/';
}

/// 词典音标文本
class PhoneticText extends StatelessWidget {
  /// 原始音标文本（后端可能自带斜杠或方括号）
  final String phonetic;

  /// 与所在行其他文本一致的样式
  final TextStyle? style;

  const PhoneticText({super.key, required this.phonetic, this.style});

  @override
  Widget build(BuildContext context) {
    final display = formatPhonetic(phonetic);
    if (display.isEmpty) return const SizedBox.shrink();
    return Text(display, style: style);
  }
}
