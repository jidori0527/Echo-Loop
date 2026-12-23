/// h1 组集成测试公共辅助：有截止时间的 pump 轮询与失败诊断。
///
/// 集成测试运行在真实设备上，真实计时器、原生媒体与数据库写入都可能比预期
/// 慢；固定 sleep 无法证明条件已经满足，设备卡住时还会让用例静默拖到外部
/// 超时。这里统一用「每轮检查明确条件 + 超时立即失败」的 pump 轮询替代，
/// 并在失败信息里打印当前页面关键文本与调用方补充的业务状态。
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 默认等待截止时间。
const Duration h1WaitTimeout = Duration(seconds: 15);

/// 默认单轮推进时长：每轮先等真实异步再推帧，让原生回调与帧循环都前进。
const Duration h1Step = Duration(milliseconds: 50);

Future<void> _h1Advance(WidgetTester tester, Duration step) async {
  await tester.runAsync(() => Future<void>.delayed(step));
  await tester.pump(step);
}

/// 收集当前页面可见文本，供等待超时的失败信息定位停在哪个界面。
List<String> h1VisibleTexts(WidgetTester tester, {int limit = 24}) {
  final texts = <String>[];
  for (final element in find.byType(Text).evaluate()) {
    final widget = element.widget as Text;
    final text = widget.data ?? widget.textSpan?.toPlainText();
    final trimmed = text?.trim();
    if (trimmed == null || trimmed.isEmpty) continue;
    texts.add(trimmed);
    if (texts.length >= limit) break;
  }
  return texts;
}

/// 组装失败诊断：调用方的业务状态 + 当前页面关键文本。
String h1Diagnostics(WidgetTester tester, {String Function()? details}) {
  final lines = <String>[];
  if (details != null) {
    final extra = details().trim();
    if (extra.isNotEmpty) lines.add(extra);
  }
  final texts = h1VisibleTexts(tester);
  lines.add(texts.isEmpty ? '页面文本：（未找到 Text）' : '页面文本：${texts.join(' | ')}');
  return lines.join('\n');
}

/// 推进若干轮真实异步与帧，用于等待纯动画收尾等不需要业务条件的场景。
///
/// 轮数固定、每轮有截止的短延时，不会无限等待；业务条件优先使用
/// [h1PumpUntil] / [h1WaitFor]。
Future<void> h1PumpFrames(
  WidgetTester tester, {
  int rounds = 4,
  Duration step = h1Step,
}) async {
  for (var i = 0; i < rounds; i++) {
    await _h1Advance(tester, step);
  }
}

/// 在截止时间内反复推进帧与真实异步，直到同步条件 [condition] 成立。
///
/// 条件每轮重新求值；超时调用 [fail]，失败信息包含 [reason]、诊断信息与
/// 当前页面关键文本。
Future<void> h1PumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  required String reason,
  Duration timeout = h1WaitTimeout,
  Duration step = h1Step,
  String Function()? details,
}) async {
  final stopwatch = Stopwatch()..start();
  while (true) {
    if (condition()) return;
    if (stopwatch.elapsed >= timeout) {
      fail(
        '等待超时（${timeout.inMilliseconds}ms）：$reason\n'
        '${h1Diagnostics(tester, details: details)}',
      );
    }
    await _h1Advance(tester, step);
  }
}

/// 等待目标 Finder 出现；超时失败并打印页面文本。
Future<void> h1WaitFor(
  WidgetTester tester,
  Finder finder, {
  required String reason,
  Duration timeout = h1WaitTimeout,
  String Function()? details,
}) => h1PumpUntil(
  tester,
  () => finder.evaluate().isNotEmpty,
  reason: reason,
  timeout: timeout,
  details: details,
);

/// 等待目标 Finder 消失（如弹窗关闭、视频画面卸载）。
Future<void> h1WaitForAbsent(
  WidgetTester tester,
  Finder finder, {
  required String reason,
  Duration timeout = h1WaitTimeout,
  String Function()? details,
}) => h1PumpUntil(
  tester,
  () => finder.evaluate().isEmpty,
  reason: reason,
  timeout: timeout,
  details: details,
);

/// 轮询异步探针直到条件成立（如数据库写入、调度快照到期）。
///
/// 每轮用 [WidgetTester.runAsync] 求值并推进帧；探针自身卡住或整体超时都会
/// 在截止时间失败，失败信息带最近一次探针值与页面文本。
Future<T> h1PumpUntilValue<T>(
  WidgetTester tester,
  Future<T> Function() probe,
  bool Function(T value) condition, {
  required String reason,
  Duration timeout = h1WaitTimeout,
  Duration step = h1Step,
  String Function(T? last)? details,
}) async {
  final stopwatch = Stopwatch()..start();
  T? last;
  while (true) {
    if (stopwatch.elapsed >= timeout) {
      fail(
        '等待超时（${timeout.inMilliseconds}ms）：$reason\n'
        '${h1Diagnostics(tester, details: () => details?.call(last) ?? '')}',
      );
    }
    final remaining = timeout - stopwatch.elapsed;
    final probeLimit = remaining > step ? remaining : step;
    Object? probeError;
    StackTrace? probeStack;
    var probed = false;
    T? value;
    await tester.runAsync(() async {
      try {
        value = await probe().timeout(probeLimit);
        probed = true;
      } on TimeoutException {
        // 探针自身超时按条件未满足处理，由外层截止时间统一报失败。
      } catch (error, stack) {
        probeError = error;
        probeStack = stack;
      }
    });
    if (probeError != null) {
      Error.throwWithStackTrace(probeError!, probeStack!);
    }
    if (probed) {
      last = value;
      if (condition(value as T)) return value as T;
    }
    await _h1Advance(tester, step);
  }
}

/// 在截止时间内执行异步动作；超时用 [fail] 报出正在等待的动作。
///
/// 动作或超时的失败在 [WidgetTester.runAsync] 外重新抛出，避免被 runAsync
/// 吞成待处理 FlutterError 后测试继续往下跑。
Future<void> h1RunBounded(
  WidgetTester tester,
  Future<void> Function() action, {
  required String reason,
  Duration timeout = h1WaitTimeout,
}) async {
  Object? actionError;
  StackTrace? actionStack;
  var timedOut = false;
  await tester.runAsync(() async {
    try {
      await action().timeout(timeout);
    } on TimeoutException {
      timedOut = true;
    } catch (error, stack) {
      actionError = error;
      actionStack = stack;
    }
  });
  if (timedOut) {
    fail(
      '等待超时（${timeout.inMilliseconds}ms）：$reason\n'
      '${h1Diagnostics(tester)}',
    );
  }
  if (actionError != null) {
    Error.throwWithStackTrace(actionError!, actionStack!);
  }
}

/// 幂等收尾复习会话并卸载根组件。
///
/// flutter_test 在用例失败时不会卸载 widget 树，keepAlive 的复习 Provider
/// 与真实学习计时器会继续留在进程里；这里先销毁会话，再把根组件换成空组件
/// 释放 ProviderScope，避免 teardown 等待与结果上报被残留资源拖住。
Future<void> h1CleanupReviewSession(
  WidgetTester tester,
  Future<void> Function() disposeSession, {
  required String reason,
}) async {
  await h1RunBounded(
    tester,
    disposeSession,
    reason: '$reason（会话收尾）',
    timeout: const Duration(seconds: 5),
  );
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}
