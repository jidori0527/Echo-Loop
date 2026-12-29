import 'package:drift/drift.dart';

import '../../services/app_logger.dart';
import '../app_database.dart';
import '../tables/audio_items.dart';
import '../tables/subtitle_versions.dart';

part 'audio_item_dao.g.dart';

/// 音频元数据 DAO
/// 提供音频项的 CRUD 操作
/// 未删除音频的来源信息（名称 + 路径，媒体类型由路径扩展名判定）
typedef ActiveAudioSource = ({String name, String? audioPath});

/// 每个音频最多保留的字幕历史版本数（写入侧裁剪最旧的）。
const int kMaxSubtitleVersions = 20;

@DriftAccessor(tables: [AudioItems, SubtitleVersions])
class AudioItemDao extends DatabaseAccessor<AppDatabase>
    with _$AudioItemDaoMixin {
  AudioItemDao(super.db);

  /// 获取所有未删除的音频项
  Future<List<AudioItem>> getAllActive() {
    return (select(audioItems)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.isPinned),
            (t) => OrderingTerm.desc(t.addedDate),
          ]))
        .get();
  }

  /// 监听所有未删除的音频项
  Stream<List<AudioItem>> watchAllActive() {
    return (select(audioItems)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.isPinned),
            (t) => OrderingTerm.desc(t.addedDate),
          ]))
        .watch();
  }

  /// 根据 ID 获取音频项
  Future<AudioItem?> getById(String id) {
    return (select(
      audioItems,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// 批量获取未软删除音频的来源信息（audioItemId → 名称与路径）
  ///
  /// 已删除或不存在的 ID 不在结果中，调用方据此显示「未知来源」。
  /// 媒体类型由调用方按 audioPath 判定，DAO 只返回数据。
  Future<Map<String, ActiveAudioSource>> getActiveSourcesByIds(
    Iterable<String> ids,
  ) async {
    final idList = ids.toList();
    if (idList.isEmpty) return {};
    final rows = await (select(
      audioItems,
    )..where((t) => t.id.isIn(idList) & t.deletedAt.isNull())).get();
    return {
      for (final row in rows)
        row.id: (name: row.name, audioPath: row.audioPath),
    };
  }

  /// 根据社区合集中的 remoteAudioId 反查本地行。
  ///
  /// 同步时用于判断"远端新增音频在本地是否已存在"；忽略软删除行，避免复用
  /// 已从本地移除的条目。
  Future<AudioItem?> getByRemoteAudioId(String remoteAudioId) {
    return (select(audioItems)
          ..where(
            (t) => t.remoteAudioId.equals(remoteAudioId) & t.deletedAt.isNull(),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  /// 插入或更新音频项
  Future<void> upsert(AudioItemsCompanion entry) {
    return into(audioItems).insertOnConflictUpdate(entry);
  }

  /// 批量插入或更新音频项。
  ///
  /// 用 `insertOnConflictUpdate`（INSERT … ON CONFLICT DO UPDATE）语义：已存在行
  /// 只更新 companion 中显式携带的列，**不触碰** companion 未包含的大字段
  /// （`transcript_srt` / `word_timestamps_json`）。
  ///
  /// 不能用 `InsertMode.insertOrReplace`——它在 SQLite 是整行 DELETE+INSERT，会把
  /// 模型层不携带的大字段重置为 NULL，导致"句数词数还在但字幕内容丢失"。
  Future<void> batchInsert(List<AudioItemsCompanion> entries) async {
    await batch((b) {
      for (final entry in entries) {
        b.insert(audioItems, entry, onConflict: DoUpdate((_) => entry));
      }
    });
  }

  /// 彻底删除音频及其全部收藏（句子、单词、意群，含回收站），并归档收藏的复习快照。
  ///
  /// [keepFavorites] 为 true 时保留收藏词汇/句子，只删除音频及其进度；
  /// 收藏的来源音频外键为 ON DELETE SET NULL，会保留来源句文本与时间。
  Future<void> hardDeleteManyWithLearningCleanup(
    Set<String> ids, {
    bool keepFavorites = false,
  }) async {
    if (ids.isEmpty) return;
    final stopwatch = Stopwatch()..start();
    await transaction(() async {
      var words = 0;
      var groups = 0;
      var schedules = 0;
      if (!keepFavorites) {
        // 归档依赖收藏行定位复习快照，必须先于删除收藏。
        final archivedAt = DateTime.now().toUtc();
        final reviewDao = attachedDatabase.favoriteReviewDao;
        schedules =
            await reviewDao.archiveSentenceSchedulesForAudios(
              ids,
              archivedAt: archivedAt,
            ) +
            await reviewDao.archiveVocabularySchedulesForAudios(
              ids,
              archivedAt: archivedAt,
            );
        words = await attachedDatabase.savedWordDao.deleteForAudios(ids);
        groups = await attachedDatabase.savedSenseGroupDao.deleteForAudios(ids);
      }
      await hardDeleteMany(ids);
      AppLogger.log(
        'AudioItemDao',
        '事务内已执行音频学习数据清理 event=audio_learning_cleanup_applied '
            'targetAudios=${ids.length} words=$words senseGroups=$groups '
            'archivedSchedules=$schedules keepFavorites=$keepFavorites '
            'elapsedMs=${stopwatch.elapsedMilliseconds}',
      );
    });
  }

  /// 批量硬删除音频项。
  ///
  /// 用于 Podcast 退订等大批量清理场景。调用方负责磁盘文件和非 FK
  /// 上下文字段清理；`subtitle_versions` 没有外键，随音频一并显式删除，
  /// 避免留下无主字幕历史。
  Future<void> hardDeleteMany(Set<String> ids) async {
    if (ids.isEmpty) return;
    await (delete(
      subtitleVersions,
    )..where((t) => t.audioItemId.isIn(ids))).go();
    await (delete(audioItems)..where((t) => t.id.isIn(ids))).go();
  }

  /// 软删除音频项
  Future<void> softDelete(String id) {
    final now = DateTime.now();
    return (update(audioItems)..where((t) => t.id.equals(id))).write(
      AudioItemsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncStatus: Value(2), // pendingDelete
      ),
    );
  }

  /// 硬删除音频项（真正从数据库移除）
  Future<void> hardDelete(String id) {
    return hardDeleteMany({id});
  }

  /// 获取指定音频的词级时间戳 JSON
  ///
  /// 独立查询，避免列表加载时读取大 JSON 字段。
  Future<String?> getWordTimestamps(String audioItemId) async {
    final query = select(audioItems)..where((t) => t.id.equals(audioItemId));
    final row = await query.getSingleOrNull();
    return row?.wordTimestampsJson;
  }

  /// 更新词级时间戳（独立更新，不影响其他字段）
  Future<void> updateWordTimestamps(String audioItemId, String? json) {
    return (update(audioItems)..where((t) => t.id.equals(audioItemId))).write(
      AudioItemsCompanion(wordTimestampsJson: Value(json)),
    );
  }

  /// 清除下载态：丢弃本地音频文件对应的派生元数据，把 item 还原为「未下载」。
  ///
  /// 用于社区/播客音频「删除音频」：仅回收本地音频文件占用，item 与字幕保留，
  /// 需要时可重新下载。清空的列都是「由被删音频文件派生、离开文件即失去意义」的：
  /// - [audioPath]：下载就绪的单一真实来源，置空即让列表重现下载按钮
  /// - [audioContentStatus]：文件内容有效性检测结果，重下后由 checkAudioContent 重测
  /// - [originalAudioSha256]：转码前原始文件指纹，文件已删；社区不用、播客/导入重下重算
  ///
  /// [keepAudioSha256] 为 true 时保留 [audioSha256]：社区音频的该指纹由 enroll 写入，
  /// 是重新下载时定位社区文件的稳定标识，清掉会导致重下
  /// 报错；播客/导入音频的指纹由本地文件派生，清空后由重下重算。
  ///
  /// **不触碰字幕 / 学习进度 / 时长**（字幕单独管理；时长在未下载态仍需在列表展示）。
  Future<void> clearDownloadState(
    String audioItemId, {
    required bool keepAudioSha256,
  }) {
    return (update(audioItems)..where((t) => t.id.equals(audioItemId))).write(
      AudioItemsCompanion(
        audioPath: const Value(null),
        audioContentStatus: const Value(null),
        originalAudioSha256: const Value(null),
        audioSha256: keepAudioSha256 ? const Value.absent() : const Value(null),
      ),
    );
  }

  /// 获取指定音频的字幕内容（完整 SRT 文本）。
  ///
  /// 独立查询，避免列表加载时读取大字段。
  Future<String?> getTranscriptSrt(String audioItemId) async {
    final query = select(audioItems)..where((t) => t.id.equals(audioItemId));
    final row = await query.getSingleOrNull();
    return row?.transcriptSrt;
  }

  /// 更新字幕内容（独立更新，不影响其他字段）。
  ///
  /// 覆盖/清空已有字幕前会把旧内容写入字幕历史版本（同内容不重复记）。
  Future<void> updateTranscriptSrt(String audioItemId, String? srt) {
    return transaction(() async {
      final row = await (select(
        audioItems,
      )..where((t) => t.id.equals(audioItemId))).getSingleOrNull();
      if (row != null) {
        await _snapshotSubtitleVersion(
          row,
          srt,
          newWordTimestampsJson: row.wordTimestampsJson,
        );
      }
      await (update(audioItems)..where((t) => t.id.equals(audioItemId))).write(
        AudioItemsCompanion(transcriptSrt: Value(srt)),
      );
    });
  }

  /// 某音频的字幕历史版本（最新在前），最多 [limit] 条。
  Future<List<SubtitleVersion>> listSubtitleVersions(
    String audioItemId, {
    int limit = kMaxSubtitleVersions,
  }) {
    return (select(subtitleVersions)
          ..where((t) => t.audioItemId.equals(audioItemId))
          ..orderBy([
            (t) => OrderingTerm.desc(t.createdAt),
            (t) => OrderingTerm.desc(t.id),
          ])
          ..limit(limit))
        .get();
  }

  /// 读取单个历史版本（不存在返回 null）。
  Future<SubtitleVersion?> getSubtitleVersion(int versionId) {
    return (select(
      subtitleVersions,
    )..where((t) => t.id.equals(versionId))).getSingleOrNull();
  }

  /// 覆盖前把旧字幕记入历史表：旧内容为空、或与新内容（SRT 与词级
  /// 时间戳都相同）相同则不记；超过 [kMaxSubtitleVersions] 删最旧。
  Future<void> _snapshotSubtitleVersion(
    AudioItem row,
    String? newSrt, {
    required String? newWordTimestampsJson,
  }) async {
    final oldSrt = row.transcriptSrt;
    if (oldSrt == null || oldSrt.trim().isEmpty) return;
    final oldWords = row.wordTimestampsJson;
    final nextWords = newWordTimestampsJson;
    if (oldSrt == newSrt && oldWords == nextWords) return;
    final duplicate =
        await (select(subtitleVersions)
              ..where(
                (t) =>
                    t.audioItemId.equals(row.id) &
                    t.transcriptSrt.equals(oldSrt) &
                    (oldWords == null
                        ? t.wordTimestampsJson.isNull()
                        : t.wordTimestampsJson.equals(oldWords)),
              )
              ..limit(1))
            .get();
    if (duplicate.isNotEmpty) return;
    await into(subtitleVersions).insert(
      SubtitleVersionsCompanion.insert(
        audioItemId: row.id,
        transcriptSrt: oldSrt,
        wordTimestampsJson: Value(row.wordTimestampsJson),
        sentenceCount: Value(row.sentenceCount),
        wordCount: Value(row.wordCount),
        transcriptSource: Value(row.transcriptSource),
        transcriptLanguage: Value(row.transcriptLanguage),
        createdAt: DateTime.now().toUtc(),
      ),
    );
    final rows =
        await (select(subtitleVersions)
              ..where((t) => t.audioItemId.equals(row.id))
              ..orderBy([(t) => OrderingTerm.desc(t.id)]))
            .get();
    if (rows.length > kMaxSubtitleVersions) {
      final keepIds = rows.take(kMaxSubtitleVersions).map((r) => r.id).toSet();
      await (delete(
            subtitleVersions,
          )..where((t) => t.audioItemId.equals(row.id) & t.id.isNotIn(keepIds)))
          .go();
    }
  }

  /// 把某历史版本恢复到当前字幕；恢复前当前内容也会进历史，可再撤回。
  /// 返回 false 表示版本或音频条目已不存在。
  Future<bool> restoreSubtitleVersion(int versionId) {
    return transaction(() async {
      final version = await getSubtitleVersion(versionId);
      if (version == null) return false;
      final row = await (select(
        audioItems,
      )..where((t) => t.id.equals(version.audioItemId))).getSingleOrNull();
      if (row == null) return false;
      await _snapshotSubtitleVersion(
        row,
        version.transcriptSrt,
        newWordTimestampsJson: version.wordTimestampsJson,
      );
      await (update(audioItems)..where((t) => t.id.equals(row.id))).write(
        AudioItemsCompanion(
          transcriptSrt: Value(version.transcriptSrt),
          wordTimestampsJson: Value(version.wordTimestampsJson),
          sentenceCount: Value(version.sentenceCount),
          wordCount: Value(version.wordCount),
          transcriptSource: Value(version.transcriptSource),
          transcriptLanguage: Value(version.transcriptLanguage),
        ),
      );
      return true;
    });
  }

  /// 查询需要 backfill 字幕内容的行：有遗留文件路径但 transcript_srt 列为空。
  ///
  /// 启动时全量 backfill 用，从这些行的 [transcriptPath] 文件读入 SRT。
  /// 列填满后返回空，后续启动为 no-op。
  Future<List<AudioItem>> getRowsNeedingSrtBackfill() {
    return (select(audioItems)..where(
          (t) =>
              t.transcriptSrt.isNull() &
              t.transcriptPath.isNotNull() &
              t.transcriptPath.isNotValue(''),
        ))
        .get();
  }

  /// 取所有行（含软删）的音频/字幕文件相对路径集合。
  ///
  /// 用于「清空缓存」时构造孤儿文件清扫的白名单：磁盘上不在此集合中的
  /// 文件即为孤儿。**不过滤 deletedAt**——软删行在硬删前仍持有其文件，
  /// 不能当作孤儿删除。空字符串/null 路径自动忽略。
  Future<Set<String>> getAllReferencedRelPaths() async {
    final rows = await (selectOnly(
      audioItems,
    )..addColumns([audioItems.audioPath, audioItems.transcriptPath])).get();
    final paths = <String>{};
    for (final row in rows) {
      final audioPath = row.read(audioItems.audioPath);
      if (audioPath != null && audioPath.isNotEmpty) paths.add(audioPath);
      final transcriptPath = row.read(audioItems.transcriptPath);
      if (transcriptPath != null && transcriptPath.isNotEmpty) {
        paths.add(transcriptPath);
      }
    }
    return paths;
  }

  /// 原子保存字幕内容：SRT + 词级时间戳，单事务写入两个大字段。
  ///
  /// 供 AI 转录、编辑保存等「字幕内容整体落库」场景使用，避免分两次写入中途崩溃
  /// 出现 SRT 与词级时间戳不一致。[wordTimestampsJson] 为 null 表示同时清空词级
  /// 时间戳（如编辑后无词级数据）。句/词计数、来源、路径等模型列由
  /// `audioLibraryProvider.updateAudioItem` 单独写入（与本方法列不相交）。
  Future<void> saveTranscriptContent(
    String audioItemId, {
    required String srt,
    required String? wordTimestampsJson,
  }) {
    return transaction(() async {
      final row = await (select(
        audioItems,
      )..where((t) => t.id.equals(audioItemId))).getSingleOrNull();
      if (row != null) {
        await _snapshotSubtitleVersion(
          row,
          srt,
          newWordTimestampsJson: wordTimestampsJson,
        );
      }
      await (update(audioItems)..where((t) => t.id.equals(audioItemId))).write(
        AudioItemsCompanion(
          transcriptSrt: Value(srt),
          wordTimestampsJson: Value(wordTimestampsJson),
        ),
      );
    });
  }
}
