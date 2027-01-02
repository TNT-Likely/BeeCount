"""独立构造测试事件，防止退出成功但缺少必测用例。"""

import unittest

from check import verify


class ReportTest(unittest.TestCase):
    def setUp(self):
        self.path = "test/demo.dart"
        self.expected = {self.path: 1}
        self.events = [
            {"type": "suite", "suite": {"id": 1, "path": self.path}},
            {"type": "testStart", "test": {"suiteID": 1, "id": 2, "name": "保存"}},
            {"type": "testDone", "testID": 2, "result": "success",
             "skipped": False, "hidden": False},
            {"type": "done", "success": True},
        ]

    def test_complete(self):
        self.assertEqual(verify(self.events, self.expected), self.expected)

    def test_incomplete_or_reused_results(self):
        for events in [
            [], self.events[:-1], self.events[:2] + self.events[-1:],
            self.events + self.events, self.events[:3] + self.events[1:],
        ]:
            with self.subTest(events=events), self.assertRaises(ValueError):
                verify(events, self.expected)

    def test_skipped_hidden_or_failed(self):
        for change in [{"skipped": True}, {"hidden": True}, {"result": "error"}]:
            events = self.events.copy()
            events[2] = {**events[2], **change}
            with self.subTest(change=change), self.assertRaises(ValueError):
                verify(events, self.expected)

    def test_missing_case_or_file(self):
        for expected in [{self.path: 2}, {self.path: 1, "test/other.dart": 1}]:
            with self.subTest(expected=expected), self.assertRaises(ValueError):
                verify(self.events, expected)


if __name__ == "__main__":
    unittest.main()
