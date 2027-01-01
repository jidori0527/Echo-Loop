/// 德语停用词集合
///
/// 用于关键词提取时过滤常见功能词，使提取结果更有意义。
/// 关键词提取面向德语学习，只使用德语停用词：英语词（Not / Still / also /
/// Most / Mine 等）在德语材料里往往是内容词，不能因为英语列表而被误吞。
/// 停用词为小写，匹配时需先去除标点再转小写。
library;

/// 去除首尾标点的正则。
///
/// 必须用 Unicode 字母类，`[A-Za-z]` 会把 `über` 的首字母 ü 当成标点剥掉。
final _punctuationPattern = RegExp(r"^[^\p{L}']+|[^\p{L}']+$", unicode: true);

/// 判断单词是否为德语停用词
///
/// 去除首尾标点、转小写后与德语停用词集合匹配。
bool isStopword(String word) {
  final normalized = word.replaceAll(_punctuationPattern, '').toLowerCase();
  return germanStopwords.contains(normalized);
}

/// 德语停用词集合（小写）
///
/// 德语功能词：冠词、代词、助动词/情态动词、介词、连词、常见限定词。
/// 关键词提取用于复述提示，过滤这些词后剩下的才是内容词。
const Set<String> germanStopwords = {
  // ── 定冠词/不定冠词/否定冠词 ──
  'der', 'die', 'das', 'den', 'dem', 'des',
  'ein', 'eine', 'einen', 'einem', 'einer', 'eines',
  'kein', 'keine', 'keinen', 'keinem', 'keiner', 'keines',
  // ── 人称代词 ──
  'ich', 'du', 'er', 'sie', 'es', 'wir', 'ihr',
  'mich', 'mir', 'dich', 'dir', 'sich', 'uns', 'euch',
  'ihn', 'ihm', 'ihnen',
  // ── 指示/不定代词 ──
  'dieser', 'diese', 'dieses', 'diesen', 'diesem',
  'jeder', 'jede', 'jedes', 'jeden', 'jedem',
  'welcher', 'welche', 'welches', 'welchen', 'welchem',
  'man', 'wer', 'was', 'wo', 'wann', 'warum', 'wieso', 'weshalb',
  'alle', 'allen', 'allem', 'alles', 'viele', 'vielen', 'etwas', 'nichts',
  'jemand', 'niemand',
  // ── 物主代词 ──
  'mein', 'meine', 'meinen', 'meinem', 'meiner', 'meines',
  'dein', 'deine', 'deinen', 'deinem', 'deiner', 'deines',
  'sein', 'seine', 'seinen', 'seinem', 'seiner', 'seines',
  'ihre', 'ihren', 'ihrem', 'ihrer', 'ihres',
  'unser', 'unsere', 'unseren', 'unserem', 'unserer', 'unseres',
  'euer', 'eure', 'euren', 'eurem', 'eurer', 'eures',
  // ── sein / haben ──
  'bin', 'bist', 'ist', 'sind', 'seid', 'war', 'waren', 'gewesen',
  'habe', 'hast', 'hat', 'haben', 'habt', 'hatte', 'hatten', 'gehabt',
  // ── 情态动词 / 助动词 ──
  'werde', 'wirst', 'wird', 'werden', 'werdet', 'wurde', 'wurden', 'worden',
  'würde', 'würden', 'würdest',
  'kann', 'kannst', 'können', 'konnte', 'konnten', 'könnte', 'könnten',
  'muss', 'musst', 'müssen', 'musste', 'mussten', 'müsste', 'müssten',
  'soll', 'sollst', 'sollen', 'sollte', 'sollten',
  'will', 'willst', 'wollen', 'wollte', 'wollten',
  'darf', 'darfst', 'dürfen', 'durfte', 'durften', 'dürfte', 'dürften',
  'mag', 'magst', 'mögen', 'mochte', 'mochten',
  'hätte', 'hätten', 'wäre', 'wären', 'warst', 'wart',
  // ── 介词（含高频缩合形式） ──
  'in', 'an', 'auf', 'für', 'mit', 'von', 'zu', 'bei', 'aus', 'nach',
  'vor', 'über', 'unter', 'zwischen', 'durch', 'gegen', 'ohne', 'um',
  'bis', 'seit', 'wegen', 'trotz', 'statt', 'während', 'außer', 'laut',
  'gemäß', 'gegenüber', 'entlang', 'aufgrund', 'mithilfe', 'dank',
  'am', 'im', 'zum', 'zur', 'vom', 'beim', 'ins', 'ans', 'aufs',
  'durchs', 'fürs', 'ums', 'übers', 'unters', 'vors', 'hinterm',
  // ── 连词 ──
  'und', 'oder', 'aber', 'denn', 'weil', 'dass', 'wenn', 'als', 'wie',
  'ob', 'obwohl', 'damit', 'doch', 'sondern', 'bevor', 'nachdem',
  'seitdem', 'solange', 'falls', 'sofern', 'soweit', 'wobei', 'jedoch',
  // ── 高频功能副词/限定词 ──
  'auch', 'noch', 'nur', 'schon', 'sehr', 'mehr', 'weniger',
  'hier', 'dort', 'dann', 'da', 'so', 'nicht', 'nie', 'immer',
  'oft', 'öfter', 'manchmal', 'selten', 'meistens', 'jetzt', 'nun',
  'außerdem', 'trotzdem', 'deshalb', 'deswegen', 'daher', 'darum',
  'zudem', 'sonst', 'vielleicht', 'natürlich', 'allerdings',
  'gibt', 'geben', 'geht', 'gehen', 'macht', 'machen',
};
