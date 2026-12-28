import 'package:drift/drift.dart';

/// 字幕历史版本表。
///
/// 每次字幕被覆盖（AI 重转、本地上传、编辑保存、导入、清空）前，把旧字幕
/// 快照写入本表，用户可在管理字幕弹窗里查看并恢复。每个音频只保留最近
/// [kMaxSubtitleVersions] 份（写入侧裁剪），避免长音频 SRT 无限堆积。
class SubtitleVersions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 关联的音频条目 id（audio_items.id）。
  TextColumn get audioItemId => text()();

  /// 该版本的字幕完整 SRT 文本。
  TextColumn get transcriptSrt => text()();

  /// 该版本的字幕词级时间戳 JSON（可能为空，如编辑后无词级数据）。
  TextColumn get wordTimestampsJson => text().nullable()();

  /// 该版本的句子数（恢复时同步回 audio_items）。
  IntColumn get sentenceCount => integer().withDefault(const Constant(0))();

  /// 该版本的单词数（恢复时同步回 audio_items）。
  IntColumn get wordCount => integer().withDefault(const Constant(0))();

  /// 该版本的字幕来源：0=local, 1=ai（可能为空）。
  IntColumn get transcriptSource => integer().nullable()();

  /// 该版本的字幕语言（如 'de' / 'multi'，可能为空）。
  TextColumn get transcriptLanguage => text().nullable()();

  /// 快照创建时间（UTC）。
  DateTimeColumn get createdAt => dateTime()();
}
