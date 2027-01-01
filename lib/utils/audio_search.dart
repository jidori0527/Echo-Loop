// 本地搜索工具（合集详情内搜索、资源库全局搜索共用）。
//
// 纯客户端匹配标题与描述，不访问后端。关键词按不区分大小写的普通子串匹配，
// 正则特殊字符一律按字面量处理；德语版额外支持 ae/oe/ue/ss 与 ä/ö/ü/ß 的
// 转写等价匹配，并让原文精确命中的条目排在仅转写命中的条目之前。
import '../models/audio_item.dart';
import '../models/collection.dart';
import 'german_search.dart';

/// 描述中匹配位置超过此字符数时，截掉匹配位置之前的文本，保证关键词在 3 行内可见。
const int _kSnippetLeadingLimit = 40;

/// 截取描述时，关键词前保留的上下文字符数。
const int _kSnippetContextChars = 20;

/// 连续空白（含换行），展示描述前统一压成单个空格。
final RegExp _kWhitespaceRun = RegExp(r'\s+');

/// 将关键词转换为匹配模式；去除首尾空格后为空时返回 null（表示不过滤）。
/// 返回的模式包含德语变音转写等价写法（如 ue ↔ ü）。
RegExp? buildSearchKeywordPattern(String rawKeyword) {
  return GermanSearchQuery.tryParse(rawKeyword)?.anyPattern;
}

/// 按关键词过滤节目，标题或描述任一命中即保留。
/// 原文精确命中排在仅转写等价命中的条目前面，两组内部保持传入顺序。
List<AudioItem> filterAudioItemsByKeyword(
  List<AudioItem> items,
  String rawKeyword,
) {
  final query = GermanSearchQuery.tryParse(rawKeyword);
  if (query == null) return items;
  return filterByGermanSearch(
    items,
    query,
    (item) => [item.name, item.description],
  );
}

/// 按关键词过滤合集，名称、描述或作者昵称任一命中即保留。
/// 原文精确命中排在仅转写等价命中的条目前面，两组内部保持传入顺序。
List<Collection> filterCollectionsByKeyword(
  List<Collection> collections,
  String rawKeyword,
) {
  final query = GermanSearchQuery.tryParse(rawKeyword);
  if (query == null) return collections;
  return filterByGermanSearch(
    collections,
    query,
    (collection) => [
      collection.name,
      collection.description,
      collection.authorNickname,
    ],
  );
}

/// 为描述生成展示用文本。匹配靠前时返回原文；匹配靠后时从关键词附近开始截取，
/// 并以「…」标记前文被省略，避免长描述里的命中内容被 maxLines 截断掉。
String buildDescriptionSnippet(String description, String rawKeyword) {
  // 展示区只有一行，换行会让第一段之后的命中内容不可见，先把空白压成单个空格。
  final flatDescription = description.replaceAll(_kWhitespaceRun, ' ').trim();
  final query = GermanSearchQuery.tryParse(rawKeyword);
  final match = query?.firstPreferredMatch(flatDescription);
  if (match == null || match.start <= _kSnippetLeadingLimit) {
    return flatDescription;
  }

  var start = match.start - _kSnippetContextChars;
  // 尽量从单词边界开始，但不能越过关键词本身。
  final spaceIndex = flatDescription.indexOf(' ', start);
  if (spaceIndex != -1 && spaceIndex < match.start) start = spaceIndex + 1;
  // 不能切开 UTF-16 代理对（如 emoji），否则会渲染成乱码。
  if (_isLowSurrogate(flatDescription.codeUnitAt(start))) start += 1;

  return '…${flatDescription.substring(start)}';
}

bool _isLowSurrogate(int codeUnit) => codeUnit >= 0xDC00 && codeUnit <= 0xDFFF;
