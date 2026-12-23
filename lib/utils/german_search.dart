/// 德语容错检索工具。
///
/// 德语键盘不便输入变音字母时，用户常用 ae/oe/ue/ss 代替 ä/ö/ü/ß。
/// 这里把两类写法视为等价匹配，但不放宽单字母：
/// - `a` 仍只匹配 `a`，不会匹配 `ä`；
/// - `ae` 才同时匹配 `ae` 与 `ä`（其余 ö/oe、ü/ue、ß/ss 同理）。
///
/// 同时候选结果保持「精确优先」：原文直接出现关键词的条目排在仅靠转写等价命中的
/// 条目之前，避免转写把字面命中的内容挤到后面，也避免把精确写法误当作另一种写法。
library;

/// 匹配方式。
enum GermanSearchMatchKind {
  /// 原文直接包含关键词（不区分大小写）。
  exact,

  /// 仅通过德语变音转写等价命中（ae ↔ ä、oe ↔ ö、ue ↔ ü、ss ↔ ß）。
  transliterated,
}

/// 文本中的一段匹配区间；偏移与 `String.substring` 一致（UTF-16 code unit）。
class GermanSearchMatchRange {
  final int start;
  final int end;

  const GermanSearchMatchRange({required this.start, required this.end});
}

/// 解析后的德语检索关键词；空白输入返回 null。
class GermanSearchQuery {
  /// 去除首尾空白后的原始关键词。
  final String keyword;

  final RegExp _exactPattern;
  final RegExp _fuzzyPattern;

  GermanSearchQuery._(this.keyword)
    : _exactPattern = RegExp(
        RegExp.escape(keyword),
        caseSensitive: false,
        unicode: true,
      ),
      _fuzzyPattern = RegExp(
        _buildFuzzyPatternSource(keyword),
        caseSensitive: false,
        unicode: true,
      );

  /// 解析关键词；空字符串或纯空白返回 null，表示不做过滤。
  static GermanSearchQuery? tryParse(String rawKeyword) {
    final keyword = rawKeyword.trim();
    if (keyword.isEmpty) return null;
    return GermanSearchQuery._(keyword);
  }

  /// 包含全部转写等价写法的匹配模式（高亮与兼容旧调用使用）。
  RegExp get anyPattern => _fuzzyPattern;

  /// 原文精确写法是否命中。
  bool hasExactMatch(String text) => _exactPattern.hasMatch(text);

  /// 精确写法或变音转写等价任一命中。
  bool hasMatch(String text) => _fuzzyPattern.hasMatch(text);

  /// 单个文本的匹配类型；未命中返回 null。
  GermanSearchMatchKind? matchKind(String text) {
    if (_exactPattern.hasMatch(text)) return GermanSearchMatchKind.exact;
    if (_fuzzyPattern.hasMatch(text)) {
      return GermanSearchMatchKind.transliterated;
    }
    return null;
  }

  /// 多个候选字段的匹配类型：任一字段精确命中即算精确，其次才是转写等价命中。
  GermanSearchMatchKind? matchKindOfFields(Iterable<String?> fields) {
    var hasTransliteratedMatch = false;
    for (final field in fields) {
      if (field == null || field.isEmpty) continue;
      switch (matchKind(field)) {
        case GermanSearchMatchKind.exact:
          return GermanSearchMatchKind.exact;
        case GermanSearchMatchKind.transliterated:
          hasTransliteratedMatch = true;
        case null:
          break;
      }
    }
    return hasTransliteratedMatch ? GermanSearchMatchKind.transliterated : null;
  }

  /// 优先返回精确命中的首个区间；没有精确命中时退回转写等价命中。
  GermanSearchMatchRange? firstPreferredMatch(String text) {
    final exact = _exactPattern.firstMatch(text);
    if (exact != null) {
      return GermanSearchMatchRange(start: exact.start, end: exact.end);
    }
    final fuzzy = _fuzzyPattern.firstMatch(text);
    if (fuzzy == null) return null;
    return GermanSearchMatchRange(start: fuzzy.start, end: fuzzy.end);
  }

  /// 优先返回全部精确命中区间；没有精确命中时返回全部转写等价命中区间。
  List<GermanSearchMatchRange> preferredMatches(String text) {
    final exactMatches = _exactPattern.allMatches(text).toList(growable: false);
    final matches = exactMatches.isNotEmpty
        ? exactMatches
        : _fuzzyPattern.allMatches(text).toList(growable: false);
    return [
      for (final match in matches)
        GermanSearchMatchRange(start: match.start, end: match.end),
    ];
  }
}

/// 按德语容错查询过滤列表，并保持精确命中在前、转写等价命中在后；
/// 两组内部保持传入顺序。
List<T> filterByGermanSearch<T>(
  List<T> items,
  GermanSearchQuery query,
  Iterable<String?> Function(T item) searchableFields,
) {
  final exactMatches = <T>[];
  final transliteratedMatches = <T>[];
  for (final item in items) {
    final kind = query.matchKindOfFields(searchableFields(item));
    if (kind == GermanSearchMatchKind.exact) {
      exactMatches.add(item);
    } else if (kind == GermanSearchMatchKind.transliterated) {
      transliteratedMatches.add(item);
    }
  }
  return [...exactMatches, ...transliteratedMatches];
}

/// 把关键词转成德语容错正则源码。
///
/// 按码点扫描而不是按 UTF-16 code unit，避免拆开 emoji 等代理对；只对完整的
/// ae/oe/ue/ss 组合或单个 ä/ö/ü/ß 放开等价写法，单字母保持字面匹配。
String _buildFuzzyPatternSource(String keyword) {
  final runes = keyword.runes.toList(growable: false);
  final buffer = StringBuffer();
  var index = 0;
  while (index < runes.length) {
    final rune = runes[index];
    final current = String.fromCharCode(rune).toLowerCase();
    final next = index + 1 < runes.length
        ? String.fromCharCode(runes[index + 1]).toLowerCase()
        : null;

    switch (current) {
      case 'ä':
        buffer.write('(?:ä|ae)');
        index += 1;
        continue;
      case 'ö':
        buffer.write('(?:ö|oe)');
        index += 1;
        continue;
      case 'ü':
        buffer.write('(?:ü|ue)');
        index += 1;
        continue;
      case 'ß':
        buffer.write('(?:ß|ss)');
        index += 1;
        continue;
    }

    if (current == 'a' && next == 'e') {
      buffer.write('(?:ä|ae)');
      index += 2;
      continue;
    }
    if (current == 'o' && next == 'e') {
      buffer.write('(?:ö|oe)');
      index += 2;
      continue;
    }
    if (current == 'u' && next == 'e') {
      buffer.write('(?:ü|ue)');
      index += 2;
      continue;
    }
    if (current == 's' && next == 's') {
      buffer.write('(?:ß|ss)');
      index += 2;
      continue;
    }

    buffer.write(RegExp.escape(String.fromCharCode(rune)));
    index += 1;
  }
  return buffer.toString();
}
