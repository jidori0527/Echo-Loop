/// 德语地区变体：用于评分时把奥地利/瑞士常用写法归一到标准德语词。
enum GermanRegion {
  germany('de-DE', 'Deutschland'),
  austria('de-AT', 'Österreich'),
  switzerland('de-CH', 'Schweiz');

  final String code;
  final String name;
  const GermanRegion(this.code, this.name);
}
