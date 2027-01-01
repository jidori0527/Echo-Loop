/// 文本归一化工具
///
/// 提供缓存键生成所需的文本归一化和哈希功能。
/// 用于 AI 翻译/解析的三级缓存（内存 → SQLite → API）查找。
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

/// 归一化文本，用于缓存键匹配
///
/// 处理步骤：去首尾空白 → 转小写 → 合并连续空白。
/// 确保同一句话的不同格式变体映射到同一缓存键。
String normalizeForCache(String text) {
  return text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

/// 生成文本的 SHA-256 哈希值
///
/// 先归一化文本，再计算哈希。返回 64 字符十六进制字符串。
String hashText(String text) {
  final normalized = normalizeForCache(text);
  return sha256.convert(utf8.encode(normalized)).toString();
}

/// 翻译缓存版本号（app 侧独立于后端 prompt version）。
///
/// 进入 [translationContextHash]：改译文展示契约 / 归一规则时 bump，即让旧缓存
/// 全部自然 miss（无需删表）。与 `translation_v2:` 的 type 换代配合使用。
const String translationCacheVersion = '1';

/// 生成翻译的**上下文相关**缓存键（context hash）。
///
/// 由 前句 + 目标句 + 后句 + [translationCacheVersion] 组成（各段先 [normalizeForCache]
/// 归一，`\n` 分隔），对齐后端「单句 + 上下文」缓存语义（CAT 的 ICE match）：不同上下文
/// / 不同版本产生不同键、互不串缓存，同一 (音频, 句索引) 的前后句确定 → 键稳定、命中率不减。
/// 目标语言不进 hash（已编码在缓存 type `translation_v2:$lang` 中）。缺前/后句传 null（首/末句）。
String translationContextHash(String text, {String? previous, String? next}) {
  final keyText = [
    normalizeForCache(previous ?? ''),
    normalizeForCache(text),
    normalizeForCache(next ?? ''),
    translationCacheVersion,
  ].join('\n');
  return sha256.convert(utf8.encode(keyText)).toString();
}

/// 各种弯/花撇号（U+2019 ’ / U+2018 ‘ / U+02BC ʼ / U+FF07 ＇ / 反引号 ` / U+00B4 ´）
/// 统一为直撇号 `'`：排版文本（如 "I'd"）多用弯撇号，而词典库（ECDICT / 网页源）
/// 用直撇号存储，不归一会查不中且粗体标题渲染异常。
final RegExp _smartApostrophes = RegExp('[’‘ʼ＇`´]');

/// 剥离查词输入首尾的非拉丁字母/数字字符（保留词内连字符/点，如 COVID-19）。
///
/// 德语版：必须用 Unicode 拉丁字母类，`[A-Za-z]` 会把 `Über`/`Öl`/`süß`/`café`
/// 的首尾字母当成标点剥掉（`Über` → `ber`、`Fuß` → `fu`）。非拉丁文字（如中文）
/// 仍会被剥空，保持「纯 CJK 不可查」的既有行为。
/// 右侧先不剥离直撇号 `'`，再由 [_stripQuotedTrailingApostrophes] 判断：
/// 仅 `dogs'` 这类复数所有格尾撇号保留，普通引用尾引号剥离。
final RegExp _edgeNonAlnum = RegExp(
  r"^[^\p{Script=Latin}\p{N}]+|[^\p{Script=Latin}\p{N}']+$",
  unicode: true,
);

/// 剥离引用用途的尾部撇号，同时保留 `dogs'` / `James'` 这类所有格。
String _stripQuotedTrailingApostrophes(String text) {
  var result = text;
  while (result.endsWith("'")) {
    if (result.length >= 2 && result[result.length - 2].toLowerCase() == 's') {
      break;
    }
    result = result.substring(0, result.length - 1);
  }
  return result;
}

/// 归一化查词输入，供本地 / AI / 网页等所有词典源共用，保证大小写处理一致。
///
/// 处理步骤：去首尾空白 → 弯撇号归一为直撇号 → 剥离首尾标点（右侧直撇号除外）
/// → 一律转小写 → 折叠内部连续空白为单个空格（多词词组换行/多空格归一）。
/// 全大写缩写（NASA / FBI 等）不做特殊保留，统一小写化。
String normalizeWord(String word) {
  return normalizeDictionaryQueryForPrompt(word).toLowerCase();
}

/// 归一化查词输入但保留大小写，供 AI 词典请求 / 后端 prompt 使用。
///
/// 处理步骤：去首尾空白 → 弯撇号归一为直撇号 → 剥离首尾标点（右侧直撇号除外）
/// → 折叠内部连续空白为单个空格。AI 词典缓存键也用它保留大小写
/// （Essen 名词与 essen 动词分开缓存）；收藏等词表键仍用 [normalizeWord] 小写。
String normalizeDictionaryQueryForPrompt(String word) {
  final stripped = word
      .trim()
      .replaceAll(_smartApostrophes, "'")
      .replaceAll(_edgeNonAlnum, '');
  return _stripQuotedTrailingApostrophes(stripped)
      .replaceAll(RegExp(r'\s+'), ' ');
}

/// AI 词典缓存键哈希（SQLite `sentence_ai_cache` hash 列）。
///
/// 必须保留大小写（sha256 直接对原文取，不走 [hashText] 的小写归一）：
/// 德语 Essen（餐）与 essen（吃）是两个词。PDF 导出等只读缓存方也用它，
/// 保证与 [AiDictionarySource] 写入端一致。
String aiDictionaryCacheHash(String word, String language) {
  final normalized = normalizeDictionaryQueryForPrompt(word);
  return sha256.convert(utf8.encode('$normalized|$language')).toString();
}

/// 旧版全小写 AI 词典缓存键（hashText 会把语言标签也小写），
/// 仅供只读回退命中旧缓存，不再用于新写入。
String legacyAiDictionaryCacheHash(String word, String language) =>
    hashText('$word|$language');

/// 把 AI 模型指纹并入缓存哈希。
///
/// [modelTag] 为空（默认模型）时返回原 [hash]，既有缓存键保持不变；
/// 启用自定义模型时把当前模型指纹混入哈希，切换模型后自然 miss 旧答案。
String withAiModelTag(String hash, String modelTag) {
  if (modelTag.isEmpty) return hash;
  return sha256.convert(utf8.encode('$hash|$modelTag')).toString();
}
