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
    // 只接受单一冠词（der / die / das）；"der/die/das" 这类模型不确定时的
    // 占位写法直接忽略，避免在卡片上印出病句。
    final value = artikel.trim().toLowerCase();
    final headFirst = headword.split(' ').first.toLowerCase();
    if (_articles.contains(value) && !_articles.contains(headFirst)) {
      parts.add('$value $headword');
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

/// 德语词元启发式归一：把已学词形折叠到词元口径计数（child/children 此类
/// 英德通用的屈折对在德语里对应 Kind/Kinder、Haus/Häuser 等）。
///
/// 只做保守规则：小写 + ß→ss + 变音折叠（ä→a、ö→o、ü→u）+ 常见
/// 屈折/复数尾缀剥离；拿不准就保留原形（宁可多算一个词元，不误并两个
/// 真词）。这是统计口径，不是查词词干——不用于词典查询键。
String germanLemma(String surface) {
  var w = surface.trim().toLowerCase().replaceAll('ß', 'ss');
  if (w.isEmpty) return w;
  // 变音折叠为基字母（ä→a、ö→o、ü→u）：Häuser→hauser→(剥-er)haus 与 Haus 对齐；
  // 若展开为 ae/oe/ue，haeuser 剥-er 得 haeus 与 haus 永不相等。
  w = w
      .replaceAll('ä', 'a')
      .replaceAll('ö', 'o')
      .replaceAll('ü', 'u');

  // 复数/屈折尾缀（长者优先，只剥明确屈折形）：-ern/-en/-er/-es/-end/-et/-st/-e
  // 单字母 -s/-t/-n 裸剥会把 Haus→hau、Gas 类真词削错，故不剥。
  // -e 只在词形以双元音/辅音收尾且剩余 ≥4 时剥（如 Tasche→tasch 不剥、Kind e 类）。
  // 只在剩余长度 ≥3 时才剥，避免把短词削没（如 „die“→“di“）。
  const suffixes = ['ern', 'end', 'en', 'ete', 'et', 'er', 'es', 'st', 'te'];
  for (final sfx in suffixes) {
    if (w.length - sfx.length >= 3 && w.endsWith(sfx)) {
      // -en 误剥常见例外：Basis→Basi 类，靠“剩余≥3”与白名单兜底。
      final stem = w.substring(0, w.length - sfx.length);
      if (_lemmaExceptions.contains(w)) return w;
      return stem;
    }
  }
  return w;
}

/// 宁可不并也不猜的保留原形词（剥尾缀会误并真词）。
const Set<String> _lemmaExceptions = {
  'basis',   // Basis（基数）不是 Basi 的屈折
  'virus',   // Virus
  'status',  // Status
  'genius',  // Genie 的复数同形，易误判
  'chaos',   // Chaos 无复数
  'atlas',   // Atlas
  'gas',     // Gas
  'bus',     // Bus（长度已挡，仍列明）
};
