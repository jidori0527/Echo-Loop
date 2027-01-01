/// 德语查词输入辅助：变音字母快捷输入与 ae/oe/ue/ss 转写候选。
///
/// 只提供可选建议，绝不自动改写用户输入；候选保持原始大小写风格。
library;

import 'package:flutter/material.dart';

/// 快捷输入的德语变音与 Eszett 字符。
const germanQuickChars = <String>['ä', 'ö', 'ü', 'ß', 'Ä', 'Ö', 'Ü'];

/// 把 [char] 插入当前光标位置；若有非折叠选区则替换选区。
/// 选区无效（例如尚未建立光标、offset 为 -1）时回退到末尾追加。
TextEditingValue insertGermanChar(TextEditingValue value, String char) {
  final text = value.text;
  var start = value.selection.baseOffset;
  var end = value.selection.extentOffset;
  if (start < 0 || end < 0 || start > text.length || end > text.length) {
    start = text.length;
    end = text.length;
  }
  if (start > end) {
    final tmp = start;
    start = end;
    end = tmp;
  }
  final next = text.replaceRange(start, end, char);
  final offset = start + char.length;
  return TextEditingValue(
    text: next,
    selection: TextSelection.collapsed(offset: offset),
  );
}

class _Token {
  final int start;
  final int end;
  final String replacement;
  final bool isEszett;
  const _Token(this.start, this.end, this.replacement, this.isEszett);
}

String _upperUmlaut(String ch) => switch (ch) {
  'ä' => 'Ä',
  'ö' => 'Ö',
  _ => 'Ü',
};

/// 输入中可作为转写候选的德语变音写法（如 schoen -> schön、Strasse -> Straße）。
///
/// 纯 umlaut 组合排在前面，含 ß 的组合排在后面，最多返回 4 个且不重复、不含原文。
List<String> germanTransliterationAlternatives(String raw) {
  final input = raw.trim();
  if (input.isEmpty || input.length > 40) return const [];
  // 含数字、标点或非常规符号时不猜测，避免误伤网址、编号等输入。
  if (!RegExp(r'^[A-Za-zÄÖÜäöüß\- ]+$').hasMatch(input)) return const [];

  final tokens = <_Token>[];
  var i = 0;
  while (i < input.length) {
    if (i + 1 < input.length) {
      final two = input.substring(i, i + 2);
      final lower = two.toLowerCase();
      String? repl;
      if (lower == 'ae' || lower == 'oe' || lower == 'ue') {
        final umlaut = switch (lower) {
          'ae' => 'ä',
          'oe' => 'ö',
          _ => 'ü',
        };
        final upper = two[0] != two[0].toLowerCase();
        repl = upper ? _upperUmlaut(umlaut) : umlaut;
        tokens.add(_Token(i, i + 2, repl, false));
        i += 2;
        continue;
      } else if (two == 'ss') {
        tokens.add(_Token(i, i + 2, 'ß', true));
        i += 2;
        continue;
      }
    }
    i++;
  }
  if (tokens.isEmpty) return const [];

  String build(Set<int> replaced) {
    final buf = StringBuffer();
    var cursor = 0;
    for (var t = 0; t < tokens.length; t++) {
      final token = tokens[t];
      buf.write(input.substring(cursor, token.start));
      buf.write(
        replaced.contains(t)
            ? token.replacement
            : input.substring(token.start, token.end),
      );
      cursor = token.end;
    }
    buf.write(input.substring(cursor));
    return buf.toString();
  }

  List<Set<int>> combos(List<int> indices, {bool Function(Set<int>)? accept}) {
    final result = <Set<int>>[];
    void visit(int pos, Set<int> current) {
      if (result.length >= 64) return;
      if (pos == indices.length) {
        if (current.isNotEmpty && (accept == null || accept(current))) {
          result.add(Set<int>.from(current));
        }
        return;
      }
      visit(pos + 1, current);
      current.add(indices[pos]);
      visit(pos + 1, current);
      current.remove(indices[pos]);
    }

    visit(0, <int>{});
    return result;
  }

  final out = <String>[];
  void addAll(Iterable<Set<int>> sets) {
    for (final s in sets) {
      final candidate = build(s);
      if (candidate != input && !out.contains(candidate)) {
        out.add(candidate);
        if (out.length >= 4) return;
      }
    }
  }

  final umlautIndices = [
    for (var t = 0; t < tokens.length; t++)
      if (!tokens[t].isEszett) t,
  ];
  // 纯 umlaut 组合优先。
  addAll(combos(umlautIndices));
  if (out.length < 4) {
    final allIndices = List<int>.generate(tokens.length, (i) => i);
    final eszettSets = combos(
      allIndices,
      accept: (set) {
        return set.any((t) => tokens[t].isEszett);
      },
    );
    // 全部 umlaut 一起替换的 ß 组合排最前（如 strasse -> straße）。
    eszettSets.sort((a, b) {
      final ua = umlautIndices.every(a.contains) ? 0 : 1;
      final ub = umlautIndices.every(b.contains) ? 0 : 1;
      return ua.compareTo(ub);
    });
    addAll(eszettSets);
  }
  return out;
}
