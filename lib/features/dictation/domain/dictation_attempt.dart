/// 用户对一句话的一次听写作答。
library;

import 'dart:math' as math;

import '../../../models/german_region.dart';
import '../../../utils/dictation_comparison.dart';
import 'cloze_exercise.dart';
import 'dictation_grader.dart';
import 'sentence_practice_mode.dart';

/// 作答状态：先填写，检查后只读；重做回到空白状态。
sealed class DictationAttempt {
  const DictationAttempt({
    required this.isChecked,
    this.region = GermanRegion.germany,
    this.checkMode = DictationCheckMode.standard,
  });

  /// 为 [mode] 创建空白作答。相同参数得到相同题目。
  factory DictationAttempt.start({
    required SentencePracticeMode mode,
    required String text,
    required int blankRatioPercent,
    GermanRegion region = GermanRegion.germany,
    DictationCheckMode checkMode = DictationCheckMode.standard,
  }) {
    ClozeExercise exercise() => ClozeExercise.generate(
      text: text,
      blankRatioPercent: blankRatioPercent,
    );
    return switch (mode) {
      SentencePracticeMode.fullDictation => FullDictationAttempt(
        reference: text,
        region: region,
        checkMode: checkMode,
      ),
      SentencePracticeMode.typedCloze => TypedClozeAttempt.empty(
        exercise(),
        region: region,
        checkMode: checkMode,
      ),
      SentencePracticeMode.wordBankCloze => WordBankClozeAttempt.empty(
        exercise(),
        region: region,
        checkMode: checkMode,
      ),
      SentencePracticeMode.blindListening => throw ArgumentError.value(
        mode,
        'mode',
        '盲听没有作答内容',
      ),
    };
  }

  /// 是否已检查并显示答案。
  final bool isChecked;

  /// 地区变体与 ß/ss 规则（瑞士允许 ss 代 ß）。
  final GermanRegion region;

  /// 判分严格程度，默认德语正字法严格模式。
  final DictationCheckMode checkMode;

  /// 检查后只差变音符号 / ß 写法的词，用于显示复习提示。
  List<String> get umlautWords => const [];

  /// 用户是否还没有填写任何内容。
  bool get isUnanswered;

  int get correctCount;

  int get totalCount;

  bool get isPerfect;

  DictationAttempt checked();

  DictationAttempt restarted();
}

/// 整句听写作答。
final class FullDictationAttempt extends DictationAttempt {
  FullDictationAttempt({
    required this.reference,
    this.input = '',
    super.isChecked = false,
    super.region = GermanRegion.germany,
    super.checkMode = DictationCheckMode.standard,
  });

  final String reference;
  final String input;

  /// 判分结果，仅在检查后读取。
  late final DictationGrade grade = gradeDictation(
    reference: reference,
    input: input,
    region: region,
    mode: checkMode,
  );

  FullDictationAttempt withInput(String value) => FullDictationAttempt(
    reference: reference,
    input: value,
    region: region,
    checkMode: checkMode,
  );

  @override
  bool get isUnanswered => input.trim().isEmpty;

  @override
  int get correctCount => grade.correctCount;

  @override
  int get totalCount => grade.totalCount;

  @override
  bool get isPerfect => grade.isPerfect;

  @override
  List<String> get umlautWords => isChecked
      ? compareDictation(
          reference,
          input,
          region: region,
          mode: checkMode,
        ).umlautWords
      : const [];

  @override
  FullDictationAttempt checked() => FullDictationAttempt(
    reference: reference,
    input: input,
    isChecked: true,
    region: region,
    checkMode: checkMode,
  );

  @override
  FullDictationAttempt restarted() => FullDictationAttempt(
    reference: reference,
    region: region,
    checkMode: checkMode,
  );
}

/// 两种填空作答的共同部分，结果展示只依赖这一层。
sealed class ClozeAttempt extends DictationAttempt {
  const ClozeAttempt({
    required this.exercise,
    required super.isChecked,
    super.region,
    super.checkMode,
  });

  final ClozeExercise exercise;

  /// 第 [blankIndex] 个空的填写内容，未填写为空字符串。
  String inputAt(int blankIndex);

  bool isCorrectAt(int blankIndex) {
    final expected = exercise.blanks[blankIndex].text;
    final result = compareDictation(
      expected,
      inputAt(blankIndex),
      region: region,
      mode: checkMode,
    );
    return result.expectedCount > 0 && result.allCorrect;
  }

  @override
  List<String> get umlautWords {
    if (!isChecked) return const [];
    return {
      for (var i = 0; i < exercise.blanks.length; i++)
        ...compareDictation(
          exercise.blanks[i].text,
          inputAt(i),
          region: region,
          mode: checkMode,
        ).umlautWords,
    }.toList(growable: false);
  }

  Iterable<int> get _blankIndexes =>
      Iterable<int>.generate(exercise.blanks.length);

  @override
  bool get isUnanswered =>
      _blankIndexes.every((index) => inputAt(index).trim().isEmpty);

  @override
  int get correctCount => _blankIndexes.where(isCorrectAt).length;

  @override
  int get totalCount => exercise.blanks.length;

  @override
  bool get isPerfect => correctCount == totalCount;
}

/// 填空听写作答。
final class TypedClozeAttempt extends ClozeAttempt {
  const TypedClozeAttempt({
    required super.exercise,
    required this.inputs,
    super.isChecked = false,
    super.region = GermanRegion.germany,
    super.checkMode = DictationCheckMode.standard,
  });

  TypedClozeAttempt.empty(
    ClozeExercise exercise, {
    GermanRegion region = GermanRegion.germany,
    DictationCheckMode checkMode = DictationCheckMode.standard,
  }) : this(
         exercise: exercise,
         inputs: List.filled(exercise.blanks.length, ''),
         region: region,
         checkMode: checkMode,
       );

  final List<String> inputs;

  @override
  String inputAt(int blankIndex) => inputs[blankIndex];

  TypedClozeAttempt withInputAt(int blankIndex, String value) =>
      TypedClozeAttempt(
        exercise: exercise,
        inputs: [...inputs]..[blankIndex] = value,
        region: region,
        checkMode: checkMode,
      );

  @override
  TypedClozeAttempt checked() => TypedClozeAttempt(
    exercise: exercise,
    inputs: inputs,
    isChecked: true,
    region: region,
    checkMode: checkMode,
  );

  @override
  TypedClozeAttempt restarted() =>
      TypedClozeAttempt.empty(exercise, region: region, checkMode: checkMode);
}

/// 选词听写作答。
final class WordBankClozeAttempt extends ClozeAttempt {
  const WordBankClozeAttempt({
    required super.exercise,
    required this.options,
    required this.placements,
    required this.activeBlank,
    super.isChecked = false,
    super.region = GermanRegion.germany,
    super.checkMode = DictationCheckMode.standard,
  });

  /// 候选词即各空答案的乱序排列；打乱结果由句子决定，重建界面时不变。
  factory WordBankClozeAttempt.empty(
    ClozeExercise exercise, {
    GermanRegion region = GermanRegion.germany,
    DictationCheckMode checkMode = DictationCheckMode.standard,
  }) {
    final options = [for (final blank in exercise.blanks) blank.text]
      ..shuffle(math.Random(stableTextSeed(exercise.text) ^ 0x5bd1e995));
    return WordBankClozeAttempt(
      exercise: exercise,
      options: List.unmodifiable(options),
      placements: List.filled(exercise.blanks.length, null),
      activeBlank: exercise.blanks.isEmpty ? null : 0,
      region: region,
      checkMode: checkMode,
    );
  }

  final List<String> options;

  /// 每个空填入的候选词下标，未填写为 null。候选词可能重复，因此记录下标而不是文本。
  final List<int?> placements;

  /// 下一个点选的候选词会填入的空；全部填满时为 null。
  final int? activeBlank;

  bool isOptionUsed(int optionIndex) => placements.contains(optionIndex);

  @override
  String inputAt(int blankIndex) {
    final option = placements[blankIndex];
    return option == null ? '' : options[option];
  }

  /// 把候选词填入 [activeBlank]，再移到其后的空位；候选词已使用或已填满时不变。
  WordBankClozeAttempt withOptionPlaced(int optionIndex) {
    final blank = activeBlank;
    if (blank == null || isOptionUsed(optionIndex)) return this;
    final next = [...placements]..[blank] = optionIndex;
    final following = next.indexOf(null, blank);
    final target = following < 0 ? next.indexOf(null) : following;
    return _copyWith(placements: next, activeBlank: target < 0 ? null : target);
  }

  /// 选中一个空作为填写目标；已填的词退回候选。
  WordBankClozeAttempt withBlankSelected(int blankIndex) => _copyWith(
    placements: [...placements]..[blankIndex] = null,
    activeBlank: blankIndex,
  );

  WordBankClozeAttempt _copyWith({
    required List<int?> placements,
    required int? activeBlank,
    bool isChecked = false,
  }) => WordBankClozeAttempt(
    exercise: exercise,
    options: options,
    placements: placements,
    activeBlank: activeBlank,
    isChecked: isChecked,
    region: region,
    checkMode: checkMode,
  );

  @override
  WordBankClozeAttempt checked() => _copyWith(
    placements: placements,
    activeBlank: activeBlank,
    isChecked: true,
  );

  @override
  WordBankClozeAttempt restarted() => WordBankClozeAttempt.empty(
    exercise,
    region: region,
    checkMode: checkMode,
  );
}
