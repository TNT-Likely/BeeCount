"""逐个核对展示包、共享刷新信号与 Agent SDK 的实际测试结果。"""

import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tool/financial"))
from check import verify


FLUTTER = {
    "test/widgets/v4_presentation_import_boundary_test.dart": 2,
    "test/providers/ai_config_sync_dirty_test.dart": 12,
    "test/cloud/sync/provider_bootstrap_target_hydration_test.dart": 8,
    "test/widgets/v4_ai_provider_pages_test.dart": 15,
    "test/widgets/v4_ai_settings_page_test.dart": 9,
}
AGENT = {"test/package_boundary_test.dart": 1}


def run(command, suites):
    with tempfile.TemporaryDirectory() as directory:
        report = Path(directory) / "results.json"
        subprocess.run([
            *command, "--reporter=failures-only", "--file-reporter", f"json:{report}",
            *suites,
        ], check=True)
        with report.open(encoding="utf-8") as stream:
            counts = verify(map(json.loads, stream), suites)
    lines = [f"- `{Path(path).resolve().relative_to(ROOT)}` · {counts[path]} 项通过"
             for path in suites]
    print(*lines, sep="\n", flush=True)
    if summary := os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(summary, "a", encoding="utf-8") as output:
            print(*lines, "", sep="\n", file=output)


if __name__ == "__main__":
    os.chdir(ROOT)
    run(["flutter", "test", "--no-pub", "--concurrency=2"], FLUTTER)
    # dart test 的 suite.path 相对包目录。执行和核验必须以同一目录为准。
    os.chdir(ROOT / "packages/agentcore")
    run(["dart", "test"], AGENT)
