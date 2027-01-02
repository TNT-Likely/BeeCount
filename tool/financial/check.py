"""在 BeeCount 根目录执行财务回归，并按 Flutter 的 JSON 事件核对实际完成范围。"""

import json
import os
import subprocess
import sys
import tempfile
from collections import Counter
from pathlib import Path

# 每个文件至少完成的非隐藏用例数。允许补充用例，缩减时必须单独审查。
SUITES = {
    "test/repositories/financial_contract_test.dart": 6,
    "test/repositories/repository_outbox_atomicity_test.dart": 9,
    "test/repositories/transaction_patch_atomicity_test.dart": 7,
    "test/repositories/transaction_join_batch_read_test.dart": 19,
    "test/repositories/account_balance_adjustment_test.dart": 4,
    "test/repositories/account_exclude_from_total_test.dart": 10,
    "test/repositories/transaction_exclude_flags_test.dart": 2,
    "test/repositories/statistics_exclude_flags_test.dart": 2,
    "test/repositories/budget_exclude_flags_test.dart": 1,
    "test/repositories/multi_currency_repository_test.dart": 13,
    "test/repositories/multi_currency_statistics_test.dart": 6,
    "test/repositories/transaction_ledger_move_test.dart": 3,
    "test/repositories/unified_accounts_overhaul_test.dart": 20,
    "test/presentation/v4/transaction_batch_binding_test.dart": 10,
    "test/modules/recording/change_notes_test.dart": 4,
    "test/providers/change_notes_provider_test.dart": 2,
    "test/data/repositories/local/transaction_notes_test.dart": 19,
    "test/widgets/v4_home_batch_entry_test.dart": 16,
    "test/widgets/v4_recording_flow_test.dart": 92,
    "test/widgets/v4_transfer_inline_test.dart": 21,
    "test/widgets/v4_ledgers_page_test.dart": 18,
    "test/cloud/sync/category_outbox_transaction_test.dart": 5,
    "test/cloud/sync/change_tracker_test.dart": 17,
    "test/cloud/sync/pending_ledger_sync_test.dart": 5,
    "test/cloud/sync/fixture_oracle_test.dart": 2,
    "test/cloud/sync/transaction_field_contract_test.dart": 7,
    "test/cloud/sync/budget_backfill_snapshot_test.dart": 14,
    "test/cloud/sync/sync_engine_e2e_test.dart": 43,
    "test/cloud/sync/sync_outbox_test.dart": 24,
    "test/cloud/sync/invite_replay_ledger_metadata_test.dart": 40,
    "test/cloud/sync/financial_replay_test.dart": 10,
    "test/services/cloud_backup_legacy_restore_test.dart": 33,
    "test/data/migration_v30_test.dart": 3,
    "test/data/financial_upgrade_test.dart": 3,
    "test/data/database_query_indexes_test.dart": 3,
}


def verify(events, expected):
    suites, running, seen = {}, {}, set()
    counts = Counter()
    finished = False
    for event in events:
        if finished:
            raise ValueError("报告结束后仍有事件")
        kind = event["type"]
        if kind == "suite":
            suite = event["suite"]
            path = Path(suite["path"]).resolve().relative_to(Path.cwd()).as_posix()
            if path not in expected or suite["id"] in suites or path in suites.values():
                raise ValueError(f"意外或重复测试文件 {path}")
            suites[suite["id"]] = path
        elif kind == "testStart":
            test = event["test"]
            ident = test["id"]
            if ident in seen:
                raise ValueError(f"重复测试编号 {ident}")
            seen.add(ident)
            running[ident] = (suites[test["suiteID"]], test["name"])
        elif kind == "testDone":
            path, name = running.pop(event["testID"])
            if event["skipped"] or event["result"] != "success":
                raise ValueError(f"未通过或跳过 {path} · {name}")
            # 加载文件和 setUpAll 等隐藏事件不能当作业务测试。
            if not event["hidden"]:
                counts[path] += 1
        elif kind == "done":
            if event["success"] is not True:
                raise ValueError("Flutter 测试未通过")
            finished = True
    if running or not finished:
        raise ValueError("测试未全部结束或缺少最终报告")
    for path, minimum in expected.items():
        if counts[path] < minimum:
            raise ValueError(f"{path} 实际完成 {counts[path]} 项，至少需要 {minimum} 项")
    return counts


def main():
    # 每次新建报告，旧提交的结果永远不能抵扣本次缺项。
    with tempfile.TemporaryDirectory() as directory:
        report = Path(directory) / "results.json"
        # 成功时隐藏合成故障的调试输出。失败时保留 Flutter 的断言与堆栈。
        log = Path(directory) / "flutter.log"
        with log.open("w", encoding="utf-8") as output:
            result = subprocess.run([
                "flutter", "test", "--no-pub", "--concurrency=2", "--reporter=failures-only",
                "--file-reporter", f"json:{report}", *SUITES,
            ], stdout=output, stderr=subprocess.STDOUT)
        if result.returncode:
            print(log.read_text(encoding="utf-8", errors="replace"), file=sys.stderr)
            raise SystemExit("财务回归失败，见上方 Flutter 日志")
        with report.open(encoding="utf-8") as stream:
            counts = verify(map(json.loads, stream), SUITES)

    lines = [f"### 财务回归 · {len(counts)} 个文件 · {sum(counts.values())} 项通过", ""]
    lines.extend(f"- `{path}` · {counts[path]} 项" for path in SUITES)
    print("\n".join(lines))
    if summary := os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(summary, "a", encoding="utf-8") as output:
            print(*lines, "", sep="\n", file=output)


if __name__ == "__main__":
    main()
