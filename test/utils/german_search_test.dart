import 'package:echo_loop/utils/german_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GermanSearchQuery', () {
    test('空字符串与纯空白解析为 null', () {
      expect(GermanSearchQuery.tryParse(''), isNull);
      expect(GermanSearchQuery.tryParse('   '), isNull);
    });

    test('ae/oe/ue/ss 与 äöüß 双向等价且不区分大小写', () {
      final query = GermanSearchQuery.tryParse('STRASSE')!;
      expect(query.hasMatch('Straße'), isTrue);
      expect(query.matchKind('Straße'), GermanSearchMatchKind.transliterated);
      expect(query.hasMatch('Strasse'), isTrue);
      expect(query.matchKind('Strasse'), GermanSearchMatchKind.exact);
      expect(query.matchKind('STRASSE'), GermanSearchMatchKind.exact);

      final umlautQuery = GermanSearchQuery.tryParse('Über')!;
      expect(umlautQuery.hasMatch('Ueber'), isTrue);
      expect(
        umlautQuery.matchKind('Ueber'),
        GermanSearchMatchKind.transliterated,
      );
      expect(umlautQuery.hasMatch('über'), isTrue);
      expect(umlautQuery.matchKind('über'), GermanSearchMatchKind.exact);

      expect(GermanSearchQuery.tryParse('oel')!.hasMatch('Öl'), isTrue);
      expect(GermanSearchQuery.tryParse('Öl')!.hasMatch('Oel'), isTrue);
      expect(GermanSearchQuery.tryParse('fuss')!.hasMatch('Fuß'), isTrue);
      expect(GermanSearchQuery.tryParse('Fuß')!.hasMatch('Fuss'), isTrue);
    });

    test('单字母不会误替换成变音字母或 ß', () {
      expect(GermanSearchQuery.tryParse('a')!.hasMatch('Ärger'), isFalse);
      expect(GermanSearchQuery.tryParse('o')!.hasMatch('Öl'), isFalse);
      expect(GermanSearchQuery.tryParse('u')!.hasMatch('Über'), isFalse);
      expect(GermanSearchQuery.tryParse('s')!.hasMatch('Fuß'), isFalse);
    });

    test('转写组合不会退化为匹配单个字母', () {
      expect(GermanSearchQuery.tryParse('ae')!.hasMatch('Tag'), isFalse);
      expect(GermanSearchQuery.tryParse('oe')!.hasMatch('Ofen'), isFalse);
      expect(GermanSearchQuery.tryParse('ue')!.hasMatch('Uhr'), isFalse);
      expect(GermanSearchQuery.tryParse('ss')!.hasMatch('Sonne'), isFalse);
    });

    test('正则特殊字符按字面量处理', () {
      final query = GermanSearchQuery.tryParse('C++ (a)*')!;
      expect(query.hasMatch('C++ (a)*'), isTrue);
      expect(query.hasMatch('C++ aaa'), isFalse);
      expect(GermanSearchQuery.tryParse('.*')!.hasMatch('anything'), isFalse);
    });

    test('中文与德语混合文本、代理对 emoji 均正常匹配', () {
      final chinese = GermanSearchQuery.tryParse('德语')!;
      expect(chinese.hasMatch('学习德语'), isTrue);
      expect(chinese.matchKind('学习德语'), GermanSearchMatchKind.exact);
      expect(chinese.hasMatch('English'), isFalse);

      final mixed = GermanSearchQuery.tryParse('德语 uebung')!;
      expect(mixed.hasMatch('德语 Übung'), isTrue);
      expect(mixed.matchKind('德语 Übung'), GermanSearchMatchKind.transliterated);

      final emoji = GermanSearchQuery.tryParse('ä😀')!;
      expect(emoji.hasMatch('Ä😀'), isTrue);
      expect(emoji.hasMatch('ae😀'), isTrue);
      expect(emoji.matchKind('ae😀'), GermanSearchMatchKind.transliterated);
    });

    test('多字段匹配任一字段精确命中即算精确', () {
      final query = GermanSearchQuery.tryParse('ueber')!;
      expect(
        query.matchKindOfFields(['Über uns', 'Ueber alles']),
        GermanSearchMatchKind.exact,
      );
      expect(
        query.matchKindOfFields([null, '', 'Über uns']),
        GermanSearchMatchKind.transliterated,
      );
      expect(query.matchKindOfFields([null, '']), isNull);
    });

    test('高亮优先采用精确命中区间，没有精确命中时才用转写命中', () {
      final query = GermanSearchQuery.tryParse('ueber')!;
      const mixedText = 'Über uns und Ueber alles';
      final exactRanges = query.preferredMatches(mixedText);
      expect(
        exactRanges
            .map((range) => mixedText.substring(range.start, range.end))
            .toList(),
        ['Ueber'],
      );

      const umlautText = 'Über uns';
      final fallbackRanges = query.preferredMatches(umlautText);
      expect(
        fallbackRanges
            .map((range) => umlautText.substring(range.start, range.end))
            .toList(),
        ['Über'],
      );
    });

    test('首个优先匹配区间即使精确命中在后也不被前面的转写命中抢走', () {
      final query = GermanSearchQuery.tryParse('ueber')!;
      const text = 'Über früh, Ueber spät';
      final match = query.firstPreferredMatch(text)!;
      expect(text.substring(match.start, match.end), 'Ueber');
      expect(match.start, text.indexOf('Ueber'));
    });
  });

  group('filterByGermanSearch', () {
    test('精确命中排在前面，同组保持传入顺序', () {
      final query = GermanSearchQuery.tryParse('ueber')!;
      final items = ['Über uns', 'Ueber uns', 'Überblick'];

      final result = filterByGermanSearch(
        items,
        query,
        (item) => <String?>[item],
      );

      expect(result, ['Ueber uns', 'Über uns', 'Überblick']);
    });
  });
}
