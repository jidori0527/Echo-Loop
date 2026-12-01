/// 德语词卡提示：从 AI 词典条目里提取冠词与复数，供闪卡正面显示。
///
/// 只读本地缓存，不触发网络请求；缓存里没有 forms 时返回 null，界面保持原样。
library;

import '../models/dictionary/dictionary_entry.dart';

/// 德语冠词集合（der/die/das 及其变体）
const Set<String> _articles = {'der', 'die', 'das'};

/// 从词典条目提取「冠词 + 复数」提示。
///
/// 输出示例：`die Tasche · Plural: die Taschen`；只有一项时只输出一项。
/// 词头本身已带冠词时不重复加冠词。
String? germanFormsHint(AiDictionaryEntry? entry) {
  if (entry is! DictionaryEntry) return null;
  String? artikel;
  String? plural;
  for (final form in entry.forms) {
    final label = form.label.trim().toLowerCase();
    final value = form.form.trim();
    if (value.isEmpty) continue;
    if (label == 'artikel' || label == 'article') {
      artikel ??= value;
    } else if (label == 'plural') {
      plural ??= value;
    }
  }
  final headword = entry.headword.trim();
  final parts = <String>[];
  if (artikel != null) {
    final first = artikel.split(RegExp(r'[\s/]')).first.toLowerCase();
    final headFirst = headword.split(' ').first.toLowerCase();
    if (_articles.contains(first) && !_articles.contains(headFirst)) {
      final normalized = artikel.toLowerCase().startsWith('der/')
          ? artikel.toLowerCase()
          : first;
      parts.add('$normalized $headword');
    }
  }
  if (parts.isEmpty) {
    parts.add(headword);
  }
  if (plural != null) {
    parts.add('Plural: $plural');
  }
  if (parts.length == 1 && parts.first == headword) {
    return null; // 没有冠词也没有复数，等于没提示
  }
  return parts.join(' · ');
}
