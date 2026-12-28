/// 德语发音专项训练：最小对立词听辨（元音长短、变音、ich-Laut/sch、词尾清浊等）。
library;

class PronunciationDrillItem {
  final String category;
  final String first;
  final String second;

  /// 0 = first，1 = second；按序列交替，避免总是同一个位置。
  final int correctSide;

  const PronunciationDrillItem({
    required this.category,
    required this.first,
    required this.second,
    required this.correctSide,
  });

  String get correctWord => correctSide == 0 ? first : second;
}

const List<String> _pronunciationPairs = [
  'ich-Laut / sch|Kirche|Kirsche',
  'ich-Laut / sch|Mädchen|Maschen',
  'U / Ü|Mutter|Mütter',
  'U / Ü|Kuss|Küsse',
  'U / Ü|Zug|Züge',
  'O / Ö|schon|schön',
  'O / Ö|Ofen|Öfen',
  'O / Ö|Sohn|Söhne',
  'ie / ei|Wein|Wien',
  'lang / kurz|Stadt|Staat',
  'lang / kurz|Bett|Beet',
  'lang / kurz|Miete|Mitte',
  'Auslaut|Rad|Rat',
  'Auslaut|Bund|Bunt',
];

final List<PronunciationDrillItem> pronunciationDrillItems = [
  for (var i = 0; i < _pronunciationPairs.length; i++)
    () {
      final parts = _pronunciationPairs[i].split('|');
      return PronunciationDrillItem(
        category: parts[0],
        first: parts[1],
        second: parts[2],
        correctSide: i % 2,
      );
    }(),
];
