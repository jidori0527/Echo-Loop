import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/german_forms.dart';
import 'dictionary/dictionary_registry.dart';
import 'dictionary/lookup_controller.dart';

/// 从 AI 词典本地缓存（只读，不发请求）取句子中名词的原始冠词。
///
/// 键是句子原文（同时作为 provider family 的缓存键）；返回 `{名词: der/die/das}`。
/// 仅当用户之前查过该词（AI 词典有缓存）时有值；查不到的名词不在此 map 里，
/// 语法着色仍按既有冠词启发式兜底。
final sentenceNounArticlesProvider = FutureProvider.autoDispose
    .family<Map<String, String>, String>((ref, sentence) async {
      final candidates = germanNounCandidates(sentence);
      if (candidates.isEmpty) return const {};
      try {
        final source = ref.read(aiDictionarySourceProvider);
        final targetLanguage = ref
            .read(dictionaryLookupContextProvider)
            .targetLanguage;
        final result = <String, String>{};
        for (final word in candidates) {
          try {
            final entry = await source.readCachedEntry(
              word,
              targetLanguage: targetLanguage,
            );
            final article = germanBaseArticle(entry);
            if (article != null) result[word] = article;
          } catch (_) {
            // 单个词缓存读取失败不影响其它词
          }
        }
        return result;
      } catch (_) {
        // 测试环境 / 未初始化数据库时降级为空表
        return const {};
      }
    });
