import 'package:drift/drift.dart';

/// 用户已学习词形表
///
/// 记录用户在真实学习音频中首次听到的唯一词形。
/// 统计口径使用 surface form，因此 child 和 children 分开记录；
/// [lemma] 为启发式词元归一（见 germanLemma），供词元数=DISTINCT(lemma) 计数。
class LearnedWordForms extends Table {
  /// 自增主键
  IntColumn get id => integer().autoIncrement()();

  /// 统一清洗后的小写词形，全局唯一
  TextColumn get wordForm => text().unique()();

  /// 启发式词元（germanLemma 折叠结果）；存量行迁移时回填。
  TextColumn get lemma => text().nullable()();

  /// 首次学习时间
  DateTimeColumn get firstLearnedAt => dateTime()();
}
