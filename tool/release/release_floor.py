#!/usr/bin/env python3
"""Read and advance the production delivery numbers using the workflow's Git credentials."""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys

from android_version_code import LEGACY_VERSION_CODE, MAX_VERSION_CODE


BASELINE_REF = "refs/heads/release/build-number-baseline"
BASELINE_FILE = "build-numbers.json"
PLATFORMS = ("android", "ios")


def number(value: object) -> int:
    if type(value) not in (int, str) or not re.fullmatch(r"[0-9]{1,10}", str(value)):
        raise ValueError("构建号水位必须是整数")
    parsed = int(value)
    if not 0 <= parsed <= MAX_VERSION_CODE:
        raise ValueError("构建号水位超出支持范围")
    return parsed


def git(*args: str, input: str | None = None, check: bool = True):
    return subprocess.run(
        ["git", *args], input=input, text=True, capture_output=True, check=check,
    )


def read_baseline() -> tuple[str | None, dict[str, int]]:
    ref = git("ls-remote", "--exit-code", "--refs", "origin", BASELINE_REF, check=False)
    if ref.returncode == 2:
        return None, dict.fromkeys(PLATFORMS, 0)
    ref.check_returncode()
    git("fetch", "--quiet", "--no-tags", "origin", BASELINE_REF)
    tip = git("rev-parse", "--verify", "FETCH_HEAD").stdout.strip()
    data = json.loads(git("show", f"{tip}:{BASELINE_FILE}").stdout)
    if not isinstance(data, dict) or set(data) != set(PLATFORMS):
        raise ValueError("已保存的构建号基线格式无效")
    return tip, {platform: number(data[platform]) for platform in PLATFORMS}


def effective_floor(platform: str, *, android: list[str], ios: str, play: str) -> int:
    _, recorded = read_baseline()
    configured_android = [number(value or "0") for value in android]
    android_floor = max([recorded["android"], *configured_android])
    if android_floor < LEGACY_VERSION_CODE:
        raise ValueError("缺少已核对的全渠道 Android 构建号基线")
    if platform == "android":
        return max(android_floor, number(play or "0"))
    return max(android_floor, recorded["ios"], number(ios or "0"))


def record_delivery(platform: str, value: int) -> int:
    value = number(value)
    if not value:
        raise ValueError("交付构建号必须大于 0")
    for _ in range(4):
        tip, data = read_baseline()
        if value <= data[platform]:
            return data[platform]
        data[platform] = value
        blob = git("hash-object", "-w", "--stdin", input=json.dumps(data) + "\n").stdout.strip()
        tree = git("mktree", input=f"100644 blob {blob}\t{BASELINE_FILE}\n").stdout.strip()
        parent = ["-p", tip] if tip else []
        commit = git(
            "-c", "user.name=github-actions[bot]",
            "-c", "user.email=41898282+github-actions[bot]@users.noreply.github.com",
            "commit-tree", tree, *parent, "-m", f"ci(release): 记录 {platform} 构建号 {value}",
        ).stdout.strip()
        # A concurrent push must be read back before attempting a new fast-forward.
        pushed = git("push", "origin", f"{commit}:{BASELINE_REF}", check=False)
        if pushed.returncode == 0:
            return value
    raise ValueError("无法推进发布基线，请检查构建号分支的写权限")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    read = commands.add_parser("read")
    read.add_argument("platform", choices=PLATFORMS)
    read.add_argument("--android-floor", action="append", default=[])
    read.add_argument("--ios-floor", default="")
    read.add_argument("--play-floor", default="")
    record = commands.add_parser("record")
    record.add_argument("platform", choices=PLATFORMS)
    record.add_argument("number", type=number)
    args = parser.parse_args()
    try:
        if args.command == "read":
            print(effective_floor(args.platform, android=args.android_floor, ios=args.ios_floor, play=args.play_floor))
        else:
            print(record_delivery(args.platform, args.number))
    except (ValueError, subprocess.CalledProcessError) as error:
        print(f"发布基线操作失败：{error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
