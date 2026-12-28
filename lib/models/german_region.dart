/// 德语地区变体：用于评分时把奥地利/瑞士常用写法归一到标准德语词。
enum GermanRegion {
  germany('de-DE', 'Deutschland'),
  austria('de-AT', 'Österreich'),
  switzerland('de-CH', 'Schweiz');

  final String code;
  final String name;
  const GermanRegion(this.code, this.name);
}

/// 德语转写请求语言：启用奥地利/瑞士选项时用 de-AT / de-CH，
/// 网关据此附带地区提示并单独缓存；其它语言原样返回。
String germanApiLanguageForRegion(String language, GermanRegion region) {
  if (region == GermanRegion.germany) return language;
  final lower = language.trim().toLowerCase();
  if (lower == 'de' || lower == 'deu' || lower == 'ger') {
    return 'de-${region.code.split('-').last}';
  }
  return language;
}
