/// 德语发音专项训练：最小对立词听辨（元音长短、变音、ich-Laut/sch、清浊辅音等）。
library;

import 'dart:math';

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
  // 标准德语词尾清化会让 Rad/Rat、Bund/Bunt 孤立朗读时同音，改用能听出清浊的
  // 词首最小对立词，避免把不可避免的中和现象当成发音错误。
  'd / t (Anlaut)|danken|tanken',
  'g / k (Anlaut)|Garten|Karten',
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

/// 生成一轮发音训练：打乱题目顺序，并在每次出现时随机决定播放哪一个词。
///
/// 两词都能作为「听到的词」，交换左右只改变作答位置而不改变训练内容；
/// 固定交替会让用户靠位置猜对，而不是靠听辨发音。
List<PronunciationDrillItem> buildPronunciationDrillSession({Random? random}) {
  final rng = random ?? Random();
  final order = List<int>.generate(pronunciationDrillItems.length, (i) => i)
    ..shuffle(rng);
  return [
    for (final index in order)
      () {
        final source = pronunciationDrillItems[index];
        return PronunciationDrillItem(
          category: source.category,
          first: source.first,
          second: source.second,
          correctSide: rng.nextBool() ? 0 : 1,
        );
      }(),
  ];
}
