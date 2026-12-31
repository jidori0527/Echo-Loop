import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 错词本条目：记录标准拼写、出现次数、最近来源与时间。
class WrongWordEntry {
  final String word;
  final int count;
  final String lastSource;
  final int lastAtMs;

  /// 用户最近一次实际写错的拼写（漏写时为空/缺省）。
  final String? wrongText;

  /// 错误来源句，便于回顾上下文。
  final String? sourceSentence;

  /// 下次复习时间（毫秒时间戳）；null 表示尚未进入复习计划，随时可复习。
  final int? nextReviewAtMs;

  /// 已完成复习次数。
  final int reviewCount;

  /// 连续答对次数，用于拉长复习间隔。
  final int streak;

  const WrongWordEntry({
    required this.word,
    required this.count,
    required this.lastSource,
    required this.lastAtMs,
    this.wrongText,
    this.sourceSentence,
    this.nextReviewAtMs,
    this.reviewCount = 0,
    this.streak = 0,
  });

  Map<String, Object?> toJson() => {
    'word': word,
    'count': count,
    'lastSource': lastSource,
    'lastAtMs': lastAtMs,
    if (wrongText != null) 'wrongText': wrongText,
    if (sourceSentence != null) 'sourceSentence': sourceSentence,
    if (nextReviewAtMs != null) 'nextReviewAtMs': nextReviewAtMs,
    if (reviewCount > 0) 'reviewCount': reviewCount,
    if (streak > 0) 'streak': streak,
  };

  factory WrongWordEntry.fromJson(Map<String, dynamic> json) => WrongWordEntry(
    word: json['word'] as String? ?? '',
    count: (json['count'] as num?)?.toInt() ?? 1,
    lastSource: json['lastSource'] as String? ?? 'dictation',
    lastAtMs: (json['lastAtMs'] as num?)?.toInt() ?? 0,
    wrongText: json['wrongText'] as String?,
    sourceSentence: json['sourceSentence'] as String?,
    nextReviewAtMs: (json['nextReviewAtMs'] as num?)?.toInt(),
    reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
    streak: (json['streak'] as num?)?.toInt() ?? 0,
  );
}

/// 答对时逐次拉长的复习间隔（天）：1 → 3 → 7 → 14 → 30，之后固定 30 天。
const List<int> wrongWordReviewIntervalsDays = [1, 3, 7, 14, 30];

/// 按本次对错计算下一次复习：答对拉长一档，答错回到 1 天并把连对清零。
/// [streak] 为本次复习前的连续答对次数，返回复习后的 streak 与到期时间戳。
({int streak, int nextReviewAtMs}) nextWrongWordReview({
  required int nowMs,
  required bool correct,
  required int streak,
}) {
  if (!correct) {
    return (
      streak: 0,
      nextReviewAtMs: nowMs + const Duration(days: 1).inMilliseconds,
    );
  }
  final nextStreak = streak + 1;
  final step = nextStreak - 1 < wrongWordReviewIntervalsDays.length
      ? nextStreak - 1
      : wrongWordReviewIntervalsDays.length - 1;
  return (
    streak: nextStreak,
    nextReviewAtMs: nowMs +
        Duration(days: wrongWordReviewIntervalsDays[step]).inMilliseconds,
  );
}

/// 本地错词本（SharedPreferences JSON），听写错词/漏词自动收集。
class WrongWordStore {
  WrongWordStore._();

  static final WrongWordStore instance = WrongWordStore._();
  static const storageKey = 'wrong_words_v1';

  final ValueNotifier<List<WrongWordEntry>> entries =
      ValueNotifier<List<WrongWordEntry>>(const []);

  bool _loaded = false;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      entries.value = decoded
          .whereType<Map>()
          .map((e) => WrongWordEntry.fromJson(Map<String, dynamic>.from(e)))
          .where((e) => e.word.trim().isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      // 损坏的本地数据直接当空错词本，不阻塞学习流程
    }
  }

  Future<void> recordErrors(
    Iterable<String> words, {
    String source = 'dictation',
    Map<String, String>? wrongTexts,
    String? sourceSentence,
  }) async {
    final cleaned = words
        .map((w) => w.trim())
        .where((w) => w.isNotEmpty)
        .toSet();
    if (cleaned.isEmpty) return;
    try {
      await ensureLoaded();
      final now = DateTime.now().millisecondsSinceEpoch;
      final byWord = <String, WrongWordEntry>{
        for (final e in entries.value) e.word: e,
      };
      for (final word in cleaned) {
        final old = byWord[word];
        final wrongText = wrongTexts?[word];
        byWord[word] = WrongWordEntry(
          word: word,
          count: (old?.count ?? 0) + 1,
          lastSource: source,
          lastAtMs: now,
          wrongText: wrongText == null || wrongText.isEmpty
              ? old?.wrongText
              : wrongText,
          sourceSentence: sourceSentence ?? old?.sourceSentence,
          // 再次写错：重新到期，连对清零，保留累计复习次数。
          nextReviewAtMs: null,
          reviewCount: old?.reviewCount ?? 0,
          streak: 0,
        );
      }
      // 错词历史完整保存，不再按展示上限截断：截断会永久丢掉更早的错词。
      final merged = byWord.values.toList()
        ..sort((a, b) => b.lastAtMs.compareTo(a.lastAtMs));
      entries.value = List<WrongWordEntry>.unmodifiable(merged);
      await _persist();
    } catch (_) {
      // 内存里已收进错词；持久化失败不影响听写结果
    }
  }

  /// 记录一次复习结果并推进该错词的复习计划。
  Future<void> recordReview(
    String word, {
    required bool correct,
    DateTime? now,
  }) async {
    await ensureLoaded();
    final nowMs = (now ?? DateTime.now()).millisecondsSinceEpoch;
    entries.value = List<WrongWordEntry>.unmodifiable(
      entries.value.map((entry) {
        if (entry.word != word) return entry;
        final update = nextWrongWordReview(
          nowMs: nowMs,
          correct: correct,
          streak: entry.streak,
        );
        return WrongWordEntry(
          word: entry.word,
          count: entry.count,
          lastSource: entry.lastSource,
          lastAtMs: entry.lastAtMs,
          wrongText: entry.wrongText,
          sourceSentence: entry.sourceSentence,
          nextReviewAtMs: update.nextReviewAtMs,
          reviewCount: entry.reviewCount + 1,
          streak: update.streak,
        );
      }),
    );
    try {
      await _persist();
    } catch (_) {
      // 复习计数留在内存里，持久化失败不打断复习
    }
  }

  /// 当前到期的错词（未排期或到期时间已过），按到期先后、最近错误优先排序。
  List<WrongWordEntry> dueEntries({DateTime? now}) {
    final nowMs = (now ?? DateTime.now()).millisecondsSinceEpoch;
    final due = entries.value
        .where((e) => e.nextReviewAtMs == null || e.nextReviewAtMs! <= nowMs)
        .toList()
      ..sort((a, b) {
        final aDue = a.nextReviewAtMs ?? -1;
        final bDue = b.nextReviewAtMs ?? -1;
        final byDue = aDue.compareTo(bDue);
        if (byDue != 0) return byDue;
        return b.lastAtMs.compareTo(a.lastAtMs);
      });
    return due;
  }

  Future<void> remove(String word) async {
    await ensureLoaded();
    entries.value = entries.value
        .where((e) => e.word != word)
        .toList(growable: false);
    try {
      await _persist();
    } catch (_) {}
  }

  Future<void> clear() async {
    await ensureLoaded();
    entries.value = const [];
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(storageKey);
    } catch (_) {}
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode(entries.value.map((e) => e.toJson()).toList()),
    );
  }

  @visibleForTesting
  void resetForTest() {
    _loaded = false;
    entries.value = const [];
  }
}
