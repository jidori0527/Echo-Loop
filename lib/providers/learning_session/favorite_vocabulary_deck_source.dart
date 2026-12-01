/// 收藏词汇复习的内容适配器。
library;

import '../../features/memory_scheduler/application/memory_scheduler.dart';
import '../../features/memory_scheduler/data/memory_schedule_mapper.dart';
import '../../features/scheduled_flashcard/domain/scheduled_flashcard.dart';
import '../../models/favorite_review_settings.dart';
import '../../models/flashcard_item.dart';
import '../../database/app_database.dart';
import '../../database/daos/favorite_review_dao.dart';
import 'favorite_review_deck_source.dart';

/// 把单词和意群转换为共享收藏复习队列的输入项。
final class FavoriteVocabularyDeckSource
    implements FlashcardDeckSource<FlashcardItem> {
  FavoriteVocabularyDeckSource({
    required FavoriteReviewDao favoriteReviewDao,
    required MemoryScheduler scheduler,
    required FavoriteReviewSettings settings,
    DateTime Function()? now,
    Future<Map<String, String>> Function(List<String> words)? loadGermanHints,
  }) : _favoriteReviewDao = favoriteReviewDao,
       _scheduler = scheduler,
       _settings = settings,
       _now = now,
       _loadGermanHints = loadGermanHints;

  final FavoriteReviewDao _favoriteReviewDao;
  final MemoryScheduler _scheduler;
  final FavoriteReviewSettings _settings;
  final DateTime Function()? _now;

  /// 读取本地 AI 词典缓存里的德语提示（冠词 / 复数），未命中返回空映射。
  final Future<Map<String, String>> Function(List<String> words)?
  _loadGermanHints;
  final MemoryScheduleMapper _scheduleMapper = MemoryScheduleMapper();

  @override
  Future<List<ScheduledFlashcard<FlashcardItem>>> load() async =>
      (await _source()).load();

  /// 切换顺序时重新查询到期队列，但不恢复或写入任何调度状态。
  Future<List<ScheduledFlashcard<FlashcardItem>>> loadForReordering() async =>
      (await _source()).loadForReordering();

  Future<FavoriteReviewDeckSource<FlashcardItem>> _source() async {
    final now = (_now ?? DateTime.now)().toUtc();
    final rows = await _favoriteReviewDao.getDueVocabulary(now);
    // 先收集单词，一次性读本地 AI 词典缓存；未命中不影响复习流程。
    final hints = <String, String>{};
    final loader = _loadGermanHints;
    if (loader != null) {
      final words = <String>{
        for (final row in rows)
          if (row.word != null) row.word!.word,
      }.toList(growable: false);
      if (words.isNotEmpty) {
        try {
          hints.addAll(await loader(words));
        } catch (_) {
          // 提示属于增强项，读取失败不阻塞复习。
        }
      }
    }
    final items = <FavoriteReviewDeckItem<FlashcardItem>>[];
    for (final row in rows) {
      final schedule = _scheduleMapper.scheduleFromRow(row.schedule);
      final word = row.word;
      final senseGroup = row.senseGroup;
      final content = switch ((word, senseGroup)) {
        (final SavedWord word, null) => FlashcardWordItem(
          savedWord: word,
          germanHint: hints[word.word],
        ),
        (null, final SavedSenseGroup group) => FlashcardPhraseItem(
          savedPhrase: group,
        ),
        _ => null,
      };
      if (content == null) continue;
      items.add(
        FavoriteReviewDeckItem(
          content: content,
          subject: schedule.subject,
          createdAt: content.createdAt,
          schedule: schedule,
        ),
      );
    }
    return FavoriteReviewDeckSource<FlashcardItem>(
      items: items,
      scheduler: _scheduler,
      settings: _settings,
      now: () => now,
    );
  }
}
