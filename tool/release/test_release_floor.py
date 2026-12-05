from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

from release_floor import BASELINE_FILE, BASELINE_REF


CLI = Path(__file__).with_name("release_floor.py").resolve()


class ReleaseFloorTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.remote = self.root / "remote.git"
        subprocess.run(["git", "init", "--quiet", "--bare", self.remote], check=True)
        self.android = self.runner("android")
        self.ios = self.runner("ios")

    def runner(self, name):
        checkout = self.root / name
        subprocess.run(["git", "init", "--quiet", checkout], check=True)
        subprocess.run(["git", "remote", "add", "origin", self.remote], cwd=checkout, check=True)
        return checkout

    def call(self, checkout, *args, check=True):
        return subprocess.run(
            [sys.executable, CLI, *map(str, args)], cwd=checkout,
            text=True, capture_output=True, check=check,
        )

    def test_effective_floor_respects_store_receipt_and_manual_overrides(self):
        self.call(self.android, "record", "android", 306)
        self.call(self.ios, "record", "ios", 312)
        play = self.call(self.android, "read", "android", "--android-floor", 305, "--play-floor", 308)
        self.assertEqual(play.stdout.strip(), "308")
        manual = self.call(self.android, "read", "android", "--android-floor", 311, "--android-floor", 300)
        self.assertEqual(manual.stdout.strip(), "311")
        ios = self.call(self.ios, "read", "ios", "--android-floor", 305, "--ios-floor", 305)
        self.assertEqual(ios.stdout.strip(), "312")
        initial = self.call(self.ios, "read", "ios", "--android-floor", 315)
        self.assertEqual(initial.stdout.strip(), "315")
        without_manual = self.call(self.android, "read", "android")
        self.assertEqual(without_manual.stdout.strip(), "306")

    def test_concurrent_install_numbers_persist_without_downgrades(self):
        with ThreadPoolExecutor(max_workers=2) as pool:
            android = pool.submit(self.call, self.android, "record", "android", 306)
            ios = pool.submit(self.call, self.ios, "record", "ios", 307)
            self.assertEqual(android.result().stdout.strip(), "306")
            self.assertEqual(ios.result().stdout.strip(), "307")
        same = self.call(self.ios, "record", "ios", 306)
        self.assertEqual(same.stdout.strip(), "307")
        data = subprocess.check_output(
            ["git", "--git-dir", self.remote, "show", f"{BASELINE_REF}:{BASELINE_FILE}"], text=True,
        )
        self.assertEqual(json.loads(data), {"android": 306, "ios": 307})

    def test_missing_global_floor_and_unreachable_remote_are_distinct_failures(self):
        fresh = self.call(self.android, "read", "android", "--play-floor", 306, check=False)
        self.assertIn("全渠道 Android 构建号基线", fresh.stderr)
        subprocess.run(["git", "remote", "set-url", "origin", self.root / "absent"], cwd=self.android, check=True)
        unreachable = self.call(self.android, "read", "android", "--android-floor", 305, check=False)
        self.assertNotEqual(unreachable.returncode, 0)


if __name__ == "__main__":
    unittest.main()
