import 'package:drift/drift.dart';

import '../../utils/text_normalize.dart';
import '../app_database.dart';
import '../tables/lookup_histories.dart';

part 'lookup_history_dao.g.dart';

/// 手动查词历史 DAO
///
/// 写入时在同一事务内完成去重刷新与超量裁剪，保证任何时刻表内不超过上限。
/// 表内保存最近一次输入的写法（保留大小写与变音字母），去重仍以
/// [normalizeWord] 语义为准；旧的小写记录在下次重查同词时自然更新显示。
@DriftAccessor(tables: [LookupHistories])
class LookupHistoryDao extends DatabaseAccessor<AppDatabase>
    with _$LookupHistoryDaoMixin {
  LookupHistoryDao(super.db);

  /// 监听最近查询（按查询时间倒序，最多 [kLookupHistoryLimit] 条）。
  Stream<List<LookupHistory>> watchRecent() {
    return (select(lookupHistories)
          ..orderBy([
            (t) => OrderingTerm.desc(t.lookedUpAt),
            (t) => OrderingTerm.desc(t.id),
          ])
          ..limit(kLookupHistoryLimit))
        .watch();
  }

  /// 记录一次成功查询：按 [normalizeWord] 去重的同词只刷新时间与最近输入写法，
  /// 超出上限的最旧记录被删除。
  Future<void> record(String word, DateTime lookedUpAt) {
    final normalizedWord = normalizeWord(word);
    return transaction(() async {
      final rows = await select(lookupHistories).get();
      final sameWordRows = rows
          .where((row) => normalizeWord(row.word) == normalizedWord)
          .toList();
      if (sameWordRows.isEmpty) {
        await into(lookupHistories).insert(
          LookupHistoriesCompanion.insert(word: word, lookedUpAt: lookedUpAt),
        );
      } else {
        final kept = sameWordRows.reduce(
          (current, candidate) =>
              candidate.lookedUpAt.isAfter(current.lookedUpAt)
              ? candidate
              : current,
        );
        final extraIds = sameWordRows
            .where((row) => row.id != kept.id)
            .map((row) => row.id)
            .toList();
        if (extraIds.isNotEmpty) {
          await (delete(
            lookupHistories,
          )..where((t) => t.id.isIn(extraIds))).go();
        }
        await (update(
          lookupHistories,
        )..where((t) => t.id.equals(kept.id))).write(
          LookupHistoriesCompanion(
            word: Value(word),
            lookedUpAt: Value(lookedUpAt),
          ),
        );
      }
      final keptIds =
          await (selectOnly(lookupHistories)
                ..addColumns([lookupHistories.id])
                ..orderBy([
                  OrderingTerm.desc(lookupHistories.lookedUpAt),
                  OrderingTerm.desc(lookupHistories.id),
                ])
                ..limit(kLookupHistoryLimit))
              .map((row) => row.read(lookupHistories.id)!)
              .get();
      await (delete(lookupHistories)..where((t) => t.id.isNotIn(keptIds))).go();
    });
  }

  /// 清空全部查询历史。
  Future<void> clear() => delete(lookupHistories).go();
}
