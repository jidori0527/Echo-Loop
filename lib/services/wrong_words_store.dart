import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 错词本条目：记录标准拼写、出现次数、最近来源与时间。
class WrongWordEntry {
  final String word;
  final int count;
  final String lastSource;
  final int lastAtMs;

  const WrongWordEntry({
    required this.word,
    required this.count,
    required this.lastSource,
    required this.lastAtMs,
  });

  Map<String, Object?> toJson() => {
    'word': word,
    'count': count,
    'lastSource': lastSource,
    'lastAtMs': lastAtMs,
  };

  factory WrongWordEntry.fromJson(Map<String, dynamic> json) => WrongWordEntry(
    word: json['word'] as String? ?? '',
    count: (json['count'] as num?)?.toInt() ?? 1,
    lastSource: json['lastSource'] as String? ?? 'dictation',
    lastAtMs: (json['lastAtMs'] as num?)?.toInt() ?? 0,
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
        byWord[word] = WrongWordEntry(
          word: word,
          count: (old?.count ?? 0) + 1,
          lastSource: source,
          lastAtMs: now,
        );
      }
      final merged = byWord.values.toList()
        ..sort((a, b) => b.lastAtMs.compareTo(a.lastAtMs));
      final capped = merged.length > 200 ? merged.sublist(0, 200) : merged;
      entries.value = List<WrongWordEntry>.unmodifiable(capped);
      await _persist();
    } catch (_) {
      // 内存里已收进错词；持久化失败不影响听写结果
    }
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
