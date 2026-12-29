/// 收藏导出 Anki TSV 渲染器
///
/// 顶层纯函数 [buildFavoritesAnkiTsvBytes] 不依赖 BuildContext / l10n，
/// 可直接作为 `compute` 入口在 isolate 中执行。
///
/// 输出为 Anki「文本文件」导入格式（UTF-8、制表符分隔）：
/// 前四行是导入指令，之后每行一张卡（正面 / 背面 / 标签）。
/// 顺序沿用 [FavoritesExportDocument]：先按来源分组的收藏句子，
/// 再按词形字母序的收藏词汇，保证同一次导出结果确定。
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../models/favorites_export/favorites_export_data.dart';
import 'favorites_pdf_builder.dart' show FavoritesExportLabels;

/// compute 入口参数（含本地化标签，避免 isolate 内拿不到 l10n）。
class FavoritesAnkiTsvRequest {
  final FavoritesExportDocument document;
  final FavoritesExportLabels? labels;
  const FavoritesAnkiTsvRequest(this.document, {this.labels});
}

Uint8List buildFavoritesAnkiTsvBytesFromRequest(FavoritesAnkiTsvRequest request) =>
    buildFavoritesAnkiTsvBytes(request.document, labels: request.labels);

/// 生成 Anki TSV 字节（compute 入口）
///
/// [hasAudio] 用于过滤实际裁剪成功的音频片段：服务层打包 ZIP 时只保留生成成功的
/// `[sound:...]` 引用；默认视为全部可用（纯 TSV / 测试）。
Uint8List buildFavoritesAnkiTsvBytes(
  FavoritesExportDocument document, {
  bool Function(String fileName)? hasAudio,
  FavoritesExportLabels? labels,
}) {
  final exampleLabel = labels?.ankiExampleLabel ?? '例句';
  final sourceMaterialLabel = labels?.ankiSourceMaterialLabel ?? '来源素材';
  final sourceSentenceLabel = labels?.ankiSourceSentenceLabel ?? '来源句';
  final sentenceTag = labels?.ankiSentenceTag ?? 'echoloop 句子';
  final vocabularyTag = labels?.ankiVocabularyTag ?? 'echoloop 德语 词汇';
  bool audioAvailable(FavoriteAudioClip? clip) =>
      clip != null &&
      clip.fileName.isNotEmpty &&
      (hasAudio == null || hasAudio(clip.fileName));

  final buffer = StringBuffer()
    // Anki 导入指令；`#tags column:3` 让第三列按标签而不是普通字段导入
    ..write('#separator:tab\n')
    ..write('#html:true\n')
    ..write('#columns:正面\t背面\t标签\n')
    ..write('#tags column:3\n');

  for (final group in document.sentenceGroups) {
    for (final sentence in group.sentences) {
      final front = _ankiField(sentence.text);
      if (front.isEmpty) continue;
      final parts = <String>[];
      final translation = sentence.translation;
      if (translation != null && translation.trim().isNotEmpty) {
        parts.add(_ankiField(translation));
      }
      if (audioAvailable(sentence.audio)) {
        parts.add('[sound:${sentence.audio!.fileName}]');
      }
      buffer.write('$front\t${parts.join('<br>')}\t$sentenceTag\n');
    }
  }

  for (final entry in document.vocabulary) {
    final front = _ankiField(entry.term);
    if (front.isEmpty) continue;
    buffer.write(
      '$front\t${_vocabularyBack(entry, audioAvailable(entry.audio), exampleLabel: exampleLabel, sourceMaterialLabel: sourceMaterialLabel, sourceSentenceLabel: sourceSentenceLabel)}\t'
      '$vocabularyTag\n',
    );
  }

  return Uint8List.fromList(utf8.encode(buffer.toString()));
}

/// 词汇卡背面：音标 → 释义 → 词典例句（含译文）→ 来源句 → 原声
String _vocabularyBack(
  FavoriteVocabularyEntry entry,
  bool includeAudio, {
  required String exampleLabel,
  required String sourceMaterialLabel,
  required String sourceSentenceLabel,
}) {
  final parts = <String>[];

  final phonetic = entry.phonetic;
  if (phonetic != null) {
    final stripped = phonetic.replaceAll(
      RegExp(r'^[\s/\[\]]+|[\s/\[\]]+$'),
      '',
    );
    if (stripped.isNotEmpty) parts.add(_ankiField('/$stripped/'));
  }

  final definition = entry.definition;
  if (definition != null) parts.add(_ankiField(definition));

  final formsHint = entry.formsHint;
  if (formsHint != null) parts.add(_ankiField(formsHint));

  final example = entry.example;
  if (example != null) {
    parts.add('$exampleLabel：${_ankiField(example.text)}');
    final translation = example.translation;
    if (translation != null) parts.add(_ankiField(translation));
  }

  final sourceName = entry.sourceName;
  if (sourceName != null && sourceName.trim().isNotEmpty) {
    parts.add('$sourceMaterialLabel：${_ankiField(sourceName)}');
  }
  final sourceSentence = entry.sourceSentence;
  if (sourceSentence != null && sourceSentence != example?.text) {
    parts.add('$sourceSentenceLabel：${_ankiField(sourceSentence)}');
  }

  final clip = entry.audio;
  if (includeAudio && clip != null) {
    parts.add('[sound:${clip.fileName}]');
  }

  return parts.join('<br>');
}

/// 字段清洗：字段内不能出现裸 tab / 裸换行
///
/// 顺序：先去掉控制字符（保留 tab / CR / LF 交由后续替换），
/// 再转义 HTML（`#html:true` 下 `<` `>` `&` 会被当标签解析），
/// 最后换行转 `<br>`、tab 转空格。
String _ankiField(String text) {
  final cleaned = text.replaceAll(
    RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'),
    '',
  );
  final escaped = cleaned
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
  return escaped
      .replaceAll('\r\n', '<br>')
      .replaceAll('\r', '<br>')
      .replaceAll('\n', '<br>')
      .replaceAll('\t', ' ');
}
