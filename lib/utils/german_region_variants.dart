import '../models/german_region.dart';

/// 地区词汇 → 标准德语（评分比对用，两边同时归一）。
const Map<String, String> _austriaVariants = {
  'jänner': 'januar',
  'semmel': 'brötchen',
  'sackerl': 'tüte',
  'palatschinke': 'pfannkuchen',
  'erdäpfel': 'kartoffeln',
  'topfen': 'quark',
  'marille': 'aprikose',
  'servus': 'hallo',
  'matur': 'abitur',
  'heuer': 'dieses jahr',
};

const Map<String, String> _switzerlandVariants = {
  'velo': 'fahrrad',
  'trottoir': 'gehsteig',
  'billett': 'fahrkarte',
  'natel': 'handy',
  'parkieren': 'parken',
  'grüezi': 'hallo',
  'merci': 'danke',
  'rüebli': 'karotte',
  'poulet': 'hähnchen',
  'glace': 'eis',
  // 瑞士无 ß 拼写：归一后仍会在比对器里统一 ß→ss。
  'strasse': 'straße',
  'gross': 'groß',
  'heiss': 'heiß',
  'weiss': 'weiß',
  'spass': 'spaß',
  'schliessen': 'schließen',
  'ausser': 'außer',
};

/// 单个词（小写）按地区归一，非地区词原样返回。
String normalizeGermanRegionToken(String lowerWord, GermanRegion region) {
  switch (region) {
    case GermanRegion.germany:
      return lowerWord;
    case GermanRegion.austria:
      return _austriaVariants[lowerWord] ?? lowerWord;
    case GermanRegion.switzerland:
      return _switzerlandVariants[lowerWord] ?? lowerWord;
  }
}
