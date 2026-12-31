/// 德语词卡提示：从 AI 词典条目里提取冠词与复数，供闪卡正面显示。
///
/// 只读本地缓存，不触发网络请求；缓存里没有 forms 时返回 null，界面保持原样。
library;

import '../models/dictionary/dictionary_entry.dart';

/// 德语冠词集合（der/die/das 及其变体）
const Set<String> _articles = {'der', 'die', 'das'};

/// 从词典条目提取德语名词原始冠词（单一 der/die/das；不确定则 null）。
String? germanBaseArticle(AiDictionaryEntry? entry) {
  if (entry is! DictionaryEntry) return null;
  final headword = entry.headword.trim();
  final headFirst = headword.split(' ').first.toLowerCase();
  for (final form in entry.forms) {
    final label = form.label.trim().toLowerCase();
    if (label != 'artikel' && label != 'article') continue;
    final value = form.form.trim().toLowerCase();
    // 只接受单一冠词（der / die / das）；"der/die/das" 这类模型不确定时的
    // 占位写法直接忽略，避免在卡片上印出病句。
    if (_articles.contains(value) && !_articles.contains(headFirst)) {
      return value;
    }
  }
  return null;
}

/// 定冠词四格变格表（原始冠词 → Nom./Akk./Dat./Gen. 形式）。
///
/// 原始冠词 die 按阴性处理；复数冠词另用 [germanPluralArticleDeclension]。
Map<String, String>? germanDefiniteArticleDeclension(String? artikel) {
  switch (artikel?.trim().toLowerCase()) {
    case 'der':
      return const {'nom': 'der', 'akk': 'den', 'dat': 'dem', 'gen': 'des'};
    case 'die':
      return const {'nom': 'die', 'akk': 'die', 'dat': 'der', 'gen': 'der'};
    case 'das':
      return const {'nom': 'das', 'akk': 'das', 'dat': 'dem', 'gen': 'des'};
    default:
      return null;
  }
}

/// 复数定冠词四格变格表（与名词性别无关）。
Map<String, String> germanPluralArticleDeclension() =>
    const {'nom': 'die', 'akk': 'die', 'dat': 'den', 'gen': 'der'};

/// 从词典条目提取「冠词 + 复数」提示。
///
/// 输出示例：`die Tasche · Plural: die Taschen`；只有一项时只输出一项。
/// 词头本身已带冠词时不重复加冠词。
String? germanFormsHint(AiDictionaryEntry? entry) {
  if (entry is! DictionaryEntry) return null;
  final artikel = germanBaseArticle(entry);
  String? plural;
  for (final form in entry.forms) {
    final label = form.label.trim().toLowerCase();
    final value = form.form.trim();
    if (value.isEmpty) continue;
    if (label == 'plural') {
      plural ??= value;
    }
  }
  final headword = entry.headword.trim();
  final parts = <String>[];
  if (artikel != null) {
    parts.add('$artikel $headword');
  }
  if (parts.isEmpty) {
    parts.add(headword);
  }
  if (plural != null) {
    parts.add('Plural: $plural');
  }
  for (final form in entry.forms) {
    final label = form.label.trim().toLowerCase();
    final value = form.form.trim();
    if (value.isEmpty) continue;
    final display = _germanFormsHintLabels[label];
    if (display != null) {
      parts.add('$display: $value');
    }
  }
  if (parts.length == 1 && parts.first == headword) {
    return null; // 没有冠词也没有任何可用词形，等于没提示
  }
  return parts.join(' · ');
}

/// 从德语句子提取候选名词（带变音符号，忽略句首词），用于查 AI 词典缓存；
/// 只做候选集，不确定的词由调用方跳过。
List<String> germanNounCandidates(String sentence, {int max = 8}) {
  final pattern = RegExp(r'[A-ZÄÖÜ][A-Za-zÄÖÜäöüß-]+');
  final firstNonSpace = sentence.trimLeft();
  final leading =
      sentence.length -
      firstNonSpace.length; // 句首词（大写也可能是句首效应）的起点
  final seen = <String>{};
  final result = <String>[];
  for (final match in pattern.allMatches(sentence)) {
    if (match.start == leading) continue; // 句首词不当作名词推断性别
    final word = match.group(0)!;
    if (word.length > 24) continue;
    if (!seen.add(word)) continue;
    result.add(word);
    if (result.length >= max) break;
  }
  return result;
}

/// forms 里值得带到 Anki 背面 / 词卡提示的德语词形标签（原文标签 → 展示名）。
const Map<String, String> _germanFormsHintLabels = {
  'präsens': 'Präsens',
  'praesens': 'Präsens',
  'präteritum': 'Präteritum',
  'praeteritum': 'Präteritum',
  'partizip ii': 'Partizip II',
  'partizip 2': 'Partizip II',
  'präposition': 'Präposition',
  'praeposition': 'Präposition',
  'komparativ': 'Komparativ',
  'superlativ': 'Superlativ',
  'bestandteile': 'Bestandteile',
};

/// 德语词元启发式归一：把已学词形折叠到词元口径计数（child/children 此类
/// 英德通用的屈折对在德语里对应 Kind/Kinder、Haus/Häuser 等）。
///
/// 规则：小写 + ß→ss + 变音折叠（ä→a、ö→o、ü→u）+ 名词复数尾缀剥离
/// （-ern/-en/-e/-er/-es 与部分动词 -ete/-et）。折叠前先查：
/// - [_lemmaPreserve]：同一折叠形会与另一个真词撞车（Leiter/leiten、
///   Miete/mieten、Lehrer/lehren、Steuer/steuern、fragen/fragen 名词复数与
///   动词同形）时保留原形，宁可多计一个词元也不误并两个真词；
/// - [_foldGuards]：变音词折叠后会撞上常用基础词（schön→schon、
///   würde→wurde、Maße→Masse）时改用保留变音的归一键（schön / würd / maß）。
///
/// 这是统计口径，不是查词词干——不用于词典查询键。词形入库时已小写，
/// 拿不到「句首大写=名词」的信号，所以不靠大小写断言词性。
String germanLemma(String surface) {
  final raw = surface.trim().toLowerCase();
  if (raw.isEmpty) return raw;
  if (_lemmaPreserve.contains(raw)) return raw;
  final irregular = _irregularVerbLemmas[raw];
  if (irregular != null) return irregular;

  final folded = raw
      .replaceAll('ß', 'ss')
      .replaceAll('ä', 'a')
      .replaceAll('ö', 'o')
      .replaceAll('ü', 'u');
  final key = _stripInflection(folded);

  // 折叠改动过拼写且撞上真实基础词：改用保变音归一键。
  if (raw != folded && _foldGuards.contains(key)) {
    final preserved = _stripInflection(raw);
    if (!_foldGuards.contains(preserved)) return preserved;
  }
  return key;
}

String _stripInflection(String word) {
  // 尾缀长者优先；去掉 -st/-te/-end（angest、Miete、Abend 类误伤）。
  const suffixes = ['ern', 'en', 'ete', 'et', 'er', 'es', 'e'];
  for (final sfx in suffixes) {
    if (word.length - sfx.length >= 3 && word.endsWith(sfx)) {
      return word.substring(0, word.length - sfx.length);
    }
  }
  return word;
}

/// 折叠会误并真词时保留原形的词（已小写）。
const Set<String> _lemmaPreserve = {
  // 动词与同形名词：德语里本身同形（die Fragen = 名词复数 = 动词 fragen），
  // 无法靠规则分开，优先不误并动词义。
  'frage',
  'fragen',
  'miete',
  'mieten',
  'leiter',
  'leiten',
  'lehrer',
  'lehren',
  'steuer',
  'steuern',
  // 含尾缀但并非屈折的词。
  'abend',
  'jugend',
  'seite',
  'leute',
  'heute',
  'karte',
  'bitte',
  'knete',
  'beete',
};

/// 常用不规则动词的变位形 → 词元（小写）。
///
/// 词干元音会变（lesen/las/gelesen、können/kann/konnte…），纯尾缀剥离与
/// 变音折叠都对不上，直接查表；只收高频、变位差异大的词。
const Map<String, String> _irregularVerbLemmas = {
  // lesen
  'lese': 'lesen', 'lesen': 'lesen', 'liest': 'lesen', 'las': 'lesen',
  'lasen': 'lesen', 'gelesen': 'lesen',
  // können
  'kann': 'können', 'kannst': 'können', 'können': 'können',
  'konnte': 'können', 'konntest': 'können', 'konnten': 'können',
  'gekonnt': 'können',
  // müssen / dürfen / sollen / wollen / mögen
  'muss': 'müssen', 'musst': 'müssen', 'müssen': 'müssen',
  'musste': 'müssen', 'mussten': 'müssen', 'gemusst': 'müssen',
  'darf': 'dürfen', 'darfst': 'dürfen', 'dürfen': 'dürfen',
  'durfte': 'dürfen', 'durften': 'dürfen', 'gedurft': 'dürfen',
  'soll': 'sollen', 'sollst': 'sollen', 'sollen': 'sollen',
  'sollte': 'sollen', 'sollten': 'sollen',
  'will': 'wollen', 'willst': 'wollen', 'wollen': 'wollen',
  'wollte': 'wollen', 'wollten': 'wollen',
  'mag': 'mögen', 'magst': 'mögen', 'mögen': 'mögen',
  'mochte': 'mögen', 'mochten': 'mögen',
  // gehen / sehen / sprechen
  'gehe': 'gehen', 'gehst': 'gehen', 'geht': 'gehen', 'gehen': 'gehen',
  'ging': 'gehen', 'gingen': 'gehen', 'gegangen': 'gehen',
  'sehe': 'sehen', 'siehst': 'sehen', 'sieht': 'sehen', 'sehen': 'sehen',
  'sah': 'sehen', 'sahen': 'sehen', 'gesehen': 'sehen',
  'spreche': 'sprechen', 'spricht': 'sprechen', 'sprechen': 'sprechen', 'sprach': 'sprechen',
  'sprachen': 'sprechen', 'gesprochen': 'sprechen',
  // fahren / schreiben / essen / nehmen / geben
  'fahre': 'fahren', 'fährst': 'fahren', 'fährt': 'fahren',
  'fahren': 'fahren', 'fuhr': 'fahren', 'fuhren': 'fahren',
  'gefahren': 'fahren',
  'schreibe': 'schreiben', 'schreibt': 'schreiben', 'schrieb': 'schreiben',
  'schrieben': 'schreiben', 'geschrieben': 'schreiben',
  'esse': 'essen', 'isst': 'essen', 'essen': 'essen', 'aß': 'essen',
  'aßen': 'essen', 'gegessen': 'essen',
  'nehme': 'nehmen', 'nimmt': 'nehmen', 'nehmen': 'nehmen',
  'nahm': 'nehmen', 'nahmen': 'nehmen', 'genommen': 'nehmen',
  'gebe': 'geben', 'gibst': 'geben', 'gibt': 'geben', 'geben': 'geben',
  'gab': 'geben', 'gaben': 'geben', 'gegeben': 'geben',
};

/// 折叠后会撞上高频基础词的归一键（小写、已折叠）。
const Set<String> _foldGuards = {
  'schon', // schön→schon
  'wurd', // würde→wurd、wurde→wurd
  'mass', // Maße→mass、Masse→mass
  'war', // wäre→ware→war，不能和 Ware 合并
  'kuch', // Küchen→kuchen→kuch，不能和 Kuchen 合并
};
