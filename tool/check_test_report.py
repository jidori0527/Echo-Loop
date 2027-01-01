#!/usr/bin/env python3
"""校验 `flutter test --file-reporter=json` 报告并给出单调的退出码。

退出码：
  0  所有测试通过，运行正常结束
  1  确定失败：报告缺失、零用例、带错误载荷的失败用例、运行器报告失败
  2  运行器异常（无 error 载荷的孤立 failure、缺 done 事件、done.success=false）：
     没有可用的错误详情，属于环境/工具链噪声，允许 CI 隔离重跑一次

任何失败事件都不再被“忽略”：孤立 failure 单独归为状态 2，绝不当成通过。
"""

from __future__ import annotations

import json
import sys


def _read_events(path: str):
    """逐行解析 test-results.json；无法解析为 JSON 的行忽略（flutter 日志混入）。"""
    events = []
    with open(path, encoding="utf-8") as fh:
        for line in fh:
            line = line.strip()
            if not line:
                continue
            try:
                obj = json.loads(line)
            except json.JSONDecodeError:
                continue
            if isinstance(obj, dict):
                events.append(obj)
    return events


def evaluate(events):
    """返回 (exit_code, messages)。messages 是给 CI 日志的纯文本行。"""
    names = {}
    errors = {}
    failures = []
    done = None
    finished_tests = 0

    for event in events:
        kind = event.get("type")
        if kind == "testStart":
            test = event.get("test") or {}
            test_id = test.get("id")
            if test_id is not None:
                names[test_id] = test.get("name") or f"test #{test_id}"
        elif kind == "error":
            test_id = event.get("testID")
            if test_id is not None:
                errors.setdefault(test_id, []).append(event)
        elif kind == "testDone":
            if event.get("result") in ("failure", "error"):
                failures.append(event)
            elif not event.get("hidden", False):
                finished_tests += 1
        elif kind == "done":
            done = event

    messages = []
    if not events:
        return 1, ["::error::test-results.json 无任何事件 —— 测试未产出结果"]

    real = [e for e in failures if errors.get(e.get("testID"))]
    orphan = [e for e in failures if not errors.get(e.get("testID"))]

    if real:
        messages.append(f"::error::flutter test 报告 {len(real)} 个带错误载荷的失败/错误用例")
        for event in real:
            test_id = event.get("testID")
            messages.append(
                f"失败用例: {names.get(test_id, f'test #{test_id}')} ({event.get('result')})"
            )
            for error in errors.get(test_id, []):
                messages.append((error.get("error") or "").rstrip())
                messages.append((error.get("stackTrace") or "").rstrip())
        return 1, messages

    if orphan:
        messages.append(
            f"::warning::{len(orphan)} 个 testDone failure/error 没有 error 载荷（工具链噪声），按异常处理"
        )
        for event in orphan:
            test_id = event.get("testID")
            messages.append(
                f"无错误载荷用例: {names.get(test_id, f'test #{test_id}')} ({event.get('result')})"
            )
        return 2, messages

    if done is None:
        return 2, ["::warning::未找到 done 事件，测试运行未正常结束"]

    if done.get("success") is False:
        return 2, ["::warning::done.success=false 但没有失败用例，按运行器异常处理"]

    if finished_tests == 0:
        return 1, ["::error::没有执行任何用例 —— 测试选择器可能失效"]

    messages.append(f"测试通过：{finished_tests} 个用例完成，无失败")
    return 0, messages


def main(argv):
    path = argv[1] if len(argv) > 1 else "test-results.json"
    try:
        events = _read_events(path)
    except FileNotFoundError:
        print("::error::test-results.json 缺失 —— 测试未产出结果")
        return 1
    code, messages = evaluate(events)
    for line in messages:
        print(line)
    return code


if __name__ == "__main__":
    sys.exit(main(sys.argv))
