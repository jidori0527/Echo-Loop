import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../analytics/audio_event_params.dart';
import '../analytics/models/event_names.dart';
import '../features/usage/usage_event.dart';
import '../features/usage/usage_providers.dart';
import '../database/app_database.dart' as db;
import '../database/providers.dart';
import '../models/dict_entry.dart';
import 'dictionary/dictionary_registry.dart';
import '../services/app_logger.dart';
import '../services/dictionary/dictionary_source.dart';
import '../utils/saved_text_index.dart';
import '../utils/text_normalize.dart';
import 'notification_permission_provider.dart';
import 'favorite_vocabulary_lifecycle_provider.dart';
import 'saved_sense_group_provider.dart';
import 'settings_provider.dart';

part 'saved_word_provider.g.dart';

/// 收藏单词列表 Provider（流式）
///
/// 监听所有收藏单词的变化，按收藏时间倒序。
///
/// 手写而非 `@Riverpod` 生成：riverpod_generator 4.x 无法解析 drift 生成的
/// 数据类（[db.SavedWord]）作为 provider 类型参数，会报 InvalidTypeException。
/// analyzer 本身能正常解析该类型，运行时行为与生成版一致（非 autoDispose，常驻）。
class SavedWordList extends StreamNotifier<List<db.SavedWord>> {
  @override
  Stream<List<db.SavedWord>> build() {
    final dao = ref.watch(savedWordDaoProvider);
    return dao.watchAll();
  }

  /// 收藏单词
  ///
  /// [word] 为归一化后的**表面词形**（用户实际选中/查询的词），非词干/原形——
  /// 正文收藏下划线按表面词形匹配（见 [SavedTextIndex]），保存原形会导致
  /// 正文无法标记。在线词典也仅按该词形精确匹配，避免释义和发音错位。
  /// 可选提供来源音频和句子信息。
  Future<void> saveWord({
    required String word,
    String? displayText,
    String? audioItemId,
    String? sentenceText,
    int? sentenceStartMs,
    int? sentenceEndMs,
  }) async {
    await ref
        .read(favoriteVocabularyLifecycleProvider)
        .saveWord(
          word: word,
          displayText: displayText,
          audioItemId: audioItemId,
          sentenceText: sentenceText,
          sentenceStartMs: sentenceStartMs,
          sentenceEndMs: sentenceEndMs,
        );

    // 埋点：收藏单词
    ref
        .read(usageTrackerProvider)
        .record(
          UsageEvent.wordSaved,
          analyticsParams: {
            EventParams.word: displayText ?? word,
            ...ref.audioEventParams(audioItemId),
          },
        );

    // 价值锚点：首次收藏单词 → 尝试触发通知权限 pre-prompt
    unawaited(
      ref.read(notificationPermissionServiceProvider).maybeTriggerPrompt(),
    );

    // 收藏成功后预热词典，让复习卡片下次直接命中冠词/复数提示。
    _prewarmGermanHint(displayText ?? word);
  }

  /// 收藏成功后后台预热 AI 词典条目（fire-and-forget）。
  ///
  /// 先读缓存，未命中才走一次流式请求，成功后由 AI 源自己落 L2；
  /// 只在新收藏路径调用，取消收藏和失败事务都不预热。所有异常只记日志，
  /// 绝不回传给收藏流程。
  void _prewarmGermanHint(String word) {
    unawaited(() async {
      try {
        final source = ref.read(aiDictionarySourceProvider);
        final targetLanguage = ref.read(appSettingsProvider).nativeLanguage;
        // 德语版免登录、Supabase token 恒空，自建网关查词不验 token；
        // 以 token 为门槛会让预热永远短路（复习卡片冠词提示拿不到数据）。
        // 传空串走网关流式请求，失败只记日志不回传收藏流程。
        final accessToken = '';
        final query = normalizeDictionaryQueryForPrompt(word);
        if (query.isEmpty) {
          return;
        }
        final cached = await source.readCachedEntry(
          query,
          targetLanguage: targetLanguage,
        );
        if (cached != null) return;
        await source
            .lookupStream(
              DictionaryLookupRequest(
                word: query,
                accessToken: accessToken,
                targetLanguage: targetLanguage,
              ),
            )
            .drain<void>();
        AppLogger.log('AI-Dict', '收藏后预热完成 词=$query');
      } catch (error) {
        // 预热是增强项，离线/未登录/网络失败都不影响收藏结果。
        AppLogger.log('AI-Dict', '收藏后预热失败 词=$word error=$error');
      }
    }());
  }

  /// 修改单词或词组的显示文本，唯一键不变
  Future<void> updateDisplayText(String word, String displayText) => ref
      .read(favoriteVocabularyLifecycleProvider)
      .updateWordDisplayText(word, displayText);

  /// 取消收藏单词
  Future<void> removeWord(String word) =>
      ref.read(favoriteVocabularyLifecycleProvider).removeWord(word);
}

/// 收藏单词列表 Provider 实例（常驻，见 [SavedWordList]）
final savedWordListProvider =
    StreamNotifierProvider<SavedWordList, List<db.SavedWord>>(
      SavedWordList.new,
    );

/// 监听已收藏单词的 key 集合（用于正文收藏词下划线标记）
///
/// 收藏标记是辅助功能：数据库未初始化（如宿主 widget 测试环境）时
/// 降级为空集，不崩宿主页（CLAUDE.md §7.18 默认值降级规则）。
/// 降级必须留日志——keepAlive 会把空集缓存整个会话，静默降级会把
/// 真实 DB 故障伪装成「用户没有收藏词」。
@Riverpod(keepAlive: true)
class SavedWordTexts extends _$SavedWordTexts {
  @override
  Stream<Set<String>> build() {
    try {
      final dao = ref.watch(savedWordDaoProvider);
      return dao.watchSavedWordTexts();
    } catch (e) {
      debugPrint('[SavedWordTexts] 数据库不可用，收藏词集合降级为空集: $e');
      return Stream.value(const <String>{});
    }
  }
}

/// 收藏文本匹配索引（正文收藏标记的唯一消费入口）
///
/// 合并两张收藏表的 key 并统一归一化分桶（见 [SavedTextIndex]）。
/// keepAlive + 派生自两个流 provider：索引只在收藏集合变化时重建，
/// 被所有可见句子共享（避免每个句子组件各自重复归一化全部 key）。
@Riverpod(keepAlive: true)
SavedTextIndex savedTextIndex(Ref ref) {
  final words = ref.watch(savedWordTextsProvider).value ?? const <String>{};
  final phrases =
      ref.watch(savedSenseGroupTextsProvider).value ?? const <String>{};
  if (words.isEmpty && phrases.isEmpty) return const SavedTextIndex.empty();
  return SavedTextIndex.build(savedWords: words, savedPhrases: phrases);
}

/// 收藏单词列表的批量字典条目
///
/// 监听 [savedWordListProvider]，当单词列表变化时批量查询所有字典释义。
/// 避免每个列表项独立异步查询导致释义延迟闪烁。
@riverpod
Future<Map<String, DictEntry>> savedWordDictEntries(Ref ref) async {
  final wordsAsync = await ref.watch(savedWordListProvider.future);
  if (wordsAsync.isEmpty) return {};
  final wordStrings = wordsAsync.map((w) => w.word).toList();
  return ref.watch(dictionaryServiceProvider).lookupAll(wordStrings);
}

/// 单个单词的未删除收藏行（含来源句），未收藏为 null。
///
/// 手写而非 `@Riverpod`：生成器无法解析 drift 数据类（见 [SavedWordList]）。
final activeSavedWordProvider = StreamProvider.autoDispose
    .family<db.SavedWord?, String>(
      (ref, word) => ref.watch(savedWordDaoProvider).watchActiveByWord(word),
    );
