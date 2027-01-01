/// 收藏词卡德语提示的按需补全。
///
/// 复习开始时先批量读本地 AI 词典缓存（L1 内存 → L2 SQLite）；未命中的词
/// 在总预算内以有限并发走一次 AI 词典补查，成功后由 `AiDictionarySource`
/// 自己落 L2，下次复习即可直接命中。提示属于增强项：任何异常、超时或
/// 未登录都只退化为已拿到的部分，绝不阻塞复习流程。
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/dictionary/dictionary_entry.dart';
import '../../models/dictionary/dictionary_lookup_result.dart';
import '../../services/app_logger.dart';
import '../../services/dictionary/dictionary_source.dart';
import '../../utils/german_forms.dart';
import '../../utils/text_normalize.dart';
import '../dictionary/dictionary_registry.dart';
import '../settings_provider.dart';

/// 单个词的词典条目读取（读缓存或走 AI 补查），未命中返回 null。
typedef GermanHintEntryReader = Future<AiDictionaryEntry?> Function(String word);

/// 复习开始补全提示的总预算。
///
/// 超时后直接使用已拿到的结果，避免 AI 排队把「开始复习」按钮拖成转圈。
const Duration kGermanHintPrefetchBudget = Duration(milliseconds: 2500);

/// 单次复习最多补查的词数，避免冷启动时一次消耗过多 AI 额度。
const int kGermanHintPrefetchMaxWords = 8;

/// 补查并发上限，控制首屏等待期间的在途请求数。
const int kGermanHintPrefetchConcurrency = 2;

/// 缓存优先、预算内小并发的提示补全器。
class GermanHintPrefetcher {
  GermanHintPrefetcher({
    required this.readCached,
    required this.lookup,
    this.budget = kGermanHintPrefetchBudget,
    this.maxLookups = kGermanHintPrefetchMaxWords,
    this.concurrency = kGermanHintPrefetchConcurrency,
  });

  final GermanHintEntryReader readCached;
  final GermanHintEntryReader lookup;
  final Duration budget;
  final int maxLookups;
  final int concurrency;

  /// 读取缓存并补齐未命中的词，返回 `原始词形 → 提示` 映射。
  ///
  /// 去重按 [normalizeDictionaryQueryForPrompt]（保留大小写）：德语
  /// Essen（餐）与 essen（吃）是不同词条，不能共用一个小写缓存键；
  /// 同一词形的大小写完全一致的重复仍只读一次缓存、最多补查一次，
  /// 返回时按调用方传入的每个原始词形写回，交给现有 deck 按
  /// `SavedWord.effectiveDisplayText` 取值。
  Future<Map<String, String>> load(List<String> words) async {
    final stopwatch = Stopwatch()..start();
    // 预算是整个 loader 的硬上限：缓存读取也计入，慢 IO 不能把复习入口拖住。
    final deadline = stopwatch.elapsed + budget;
    var timedOut = false;
    final originalsByKey = <String, List<String>>{};
    for (final word in words) {
      final key = normalizeDictionaryQueryForPrompt(word);
      if (key.isEmpty) continue;
      (originalsByKey[key] ??= <String>[]).add(word);
    }
    if (originalsByKey.isEmpty) return const <String, String>{};

    // 先读本地缓存；单条读取失败只当未命中，不阻塞其余词。
    final entries = <String, AiDictionaryEntry?>{};
    var cacheReadFailures = 0;
    for (final key in originalsByKey.keys) {
      final remaining = deadline - stopwatch.elapsed;
      if (remaining <= Duration.zero) {
        timedOut = true;
        entries[key] = null;
        continue;
      }
      try {
        entries[key] = await readCached(key).timeout(remaining);
      } on TimeoutException {
        timedOut = true;
        entries[key] = null;
      } catch (_) {
        cacheReadFailures++;
        entries[key] = null;
      }
    }

    final misses = entries.entries
        .where((entry) => entry.value == null)
        .map((entry) => entry.key)
        .take(maxLookups)
        .toList(growable: false);
    final cacheHits = entries.values.where((entry) => entry != null).length;

    var fetchedCount = 0;
    if (misses.isNotEmpty) {
      final remainingBudget = deadline - stopwatch.elapsed;
      if (remainingBudget <= Duration.zero) {
        timedOut = true;
      } else {
        final fetchedEntries = <String, AiDictionaryEntry>{};
        var nextIndex = 0;

        // 固定数量的 worker 从同一下标队列取词，等价于并发上限信号量。
        Future<void> worker() async {
          while (true) {
            final index = nextIndex++;
            if (index >= misses.length) return;
            final remaining = deadline - stopwatch.elapsed;
            if (remaining <= Duration.zero) {
              timedOut = true;
              return;
            }
            final key = misses[index];
            try {
              final entry = await lookup(key).timeout(remaining);
              if (entry != null) fetchedEntries[key] = entry;
            } on TimeoutException {
              // 单个词吃满预算：标记后按已拿到的部分返回。
              timedOut = true;
            } catch (_) {
              // 单个词失败、超时或离线都只算未命中，绝不影响其它词。
            }
          }
        }

        final workers = Future.wait<void>([
          for (var i = 0; i < concurrency && i < misses.length; i++) worker(),
        ]);
        try {
          // 外层再兜一次剩余总预算，防止某个读取器自身占住事件循环。
          await workers.timeout(remainingBudget, onTimeout: () {
            timedOut = true;
            return const <void>[];
          });
        } catch (_) {
          // worker 内部已吞异常；这里只兜住意外，结果按已拿到的部分返回。
        }
        entries.addAll(fetchedEntries);
        fetchedCount = fetchedEntries.length;
      }
    }

    final hints = <String, String>{};
    for (final entry in entries.entries) {
      final hint = germanFormsHint(entry.value);
      if (hint == null) continue;
      for (final original in originalsByKey[entry.key]!) {
        hints[original] = hint;
      }
    }

    AppLogger.log(
      'AI-Dict',
      '复习提示预取 词=${words.length} 唯一词=${originalsByKey.length} '
          '缓存命中=$cacheHits 补查候选=${misses.length} '
          '补全成功=$fetchedCount 缓存读取失败=$cacheReadFailures '
          '预算超时=$timedOut 耗时=${stopwatch.elapsedMilliseconds}ms',
    );
    return hints;
  }
}

/// 生产缓存读取器：走 [AiDictionarySource.readCachedEntry]，不发请求。
final germanHintCacheReaderProvider = Provider<GermanHintEntryReader>((ref) {
  final source = ref.watch(aiDictionarySourceProvider);
  final targetLanguage = ref.watch(
    appSettingsProvider.select((settings) => settings.nativeLanguage),
  );
  return (word) => source.readCachedEntry(word, targetLanguage: targetLanguage);
});

/// 生产补查器：德语版免登录、Supabase token 恒空（自建网关不验 token），
/// 故不再以 token 为门槛，传空串走网关流式查词；缓存命中由上层先读。
/// 任何失败只当未命中，不阻塞复习。
final germanHintLookupProvider = Provider<GermanHintEntryReader>((ref) {
  final source = ref.watch(aiDictionarySourceProvider);
  final targetLanguage = ref.watch(
    appSettingsProvider.select((settings) => settings.nativeLanguage),
  );
  final accessToken = '';
  return (word) async {
    if (word.trim().isEmpty) return null;
    final result = await source.lookup(
      DictionaryLookupRequest(
        word: word,
        accessToken: accessToken,
        targetLanguage: targetLanguage,
      ),
    );
    return switch (result) {
      AiDictResult(:final entry) => entry,
      _ => null,
    };
  };
});

/// 复习开始使用的补全器；测试可整体替换来加速预算/超时场景。
final germanHintPrefetcherProvider = Provider<GermanHintPrefetcher>((ref) {
  return GermanHintPrefetcher(
    readCached: ref.watch(germanHintCacheReaderProvider),
    lookup: ref.watch(germanHintLookupProvider),
  );
});
