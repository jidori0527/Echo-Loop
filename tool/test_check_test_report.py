#!/usr/bin/env python3
"""tool/check_test_report.py 的回归测试（python3 -m unittest tool/test_check_test_report.py）。"""

import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from check_test_report import evaluate, main  # noqa: E402


def _events(*items):
    return list(items)


class CheckTestReportTest(unittest.TestCase):
    def test_pass(self):
        code, _ = evaluate(
            _events(
                {"type": "testStart", "test": {"id": 1, "name": "a"}},
                {"type": "testDone", "testID": 1, "result": "success"},
                {"type": "done", "success": True},
            )
        )
        self.assertEqual(code, 0)

    def test_failure_with_error_payload_is_hard_fail(self):
        code, messages = evaluate(
            _events(
                {"type": "testStart", "test": {"id": 1, "name": "a"}},
                {"type": "error", "testID": 1, "error": "Expected true, got false"},
                {"type": "testDone", "testID": 1, "result": "failure"},
                {"type": "done", "success": False},
            )
        )
        self.assertEqual(code, 1)
        self.assertTrue(any("Expected true" in line for line in messages))

    def test_failure_without_payload_is_never_pass(self):
        code, _ = evaluate(
            _events(
                {"type": "testStart", "test": {"id": 1, "name": "a"}},
                {"type": "testDone", "testID": 1, "result": "error"},
                {"type": "done", "success": True},
            )
        )
        self.assertEqual(code, 2)

    def test_negative_done_without_failures_is_retryable(self):
        code, _ = evaluate(
            _events(
                {"type": "testStart", "test": {"id": 1, "name": "a"}},
                {"type": "testDone", "testID": 1, "result": "success"},
                {"type": "done", "success": False},
            )
        )
        self.assertEqual(code, 2)

    def test_missing_done_is_retryable(self):
        code, _ = evaluate(
            _events(
                {"type": "testStart", "test": {"id": 1, "name": "a"}},
                {"type": "testDone", "testID": 1, "result": "success"},
            )
        )
        self.assertEqual(code, 2)

    def test_missing_file_is_fail(self):
        code = main(["check_test_report.py", "/nonexistent/test-results.json"])
        self.assertEqual(code, 1)

    def test_zero_tests_is_fail(self):
        code, _ = evaluate(_events({"type": "done", "success": True}))
        self.assertEqual(code, 1)

    def test_real_failure_wins_over_orphans(self):
        code, _ = evaluate(
            _events(
                {"type": "testStart", "test": {"id": 1, "name": "a"}},
                {"type": "testStart", "test": {"id": 2, "name": "b"}},
                {"type": "error", "testID": 1, "error": "boom"},
                {"type": "testDone", "testID": 1, "result": "failure"},
                {"type": "testDone", "testID": 2, "result": "error"},
                {"type": "done", "success": False},
            )
        )
        self.assertEqual(code, 1)

    def test_json_file_roundtrip(self):
        payload = [
            {"type": "testStart", "test": {"id": 1, "name": "a"}},
            {"type": "testDone", "testID": 1, "result": "success"},
            {"type": "done", "success": True},
        ]
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as fh:
            for item in payload:
                fh.write(json.dumps(item) + "\n")
            path = fh.name
        try:
            self.assertEqual(main(["check_test_report.py", path]), 0)
        finally:
            os.unlink(path)


if __name__ == "__main__":
    unittest.main()
