---
name: beecount-qa-cleanup
description: 按 BeeCount QA 轮次或 PR 核对并回收已登记的隔离验收环境，适用于 Agent 合并成功、接续网页合并或用户明确结束验收。
---

# BeeCount 验收回收

区分五类操作，避免混用：

- **临时停止（保留数据）**：`isolated_app_cloud.py stop --run "$qa_run_dir"`，仅关闭本轮服务与模拟器，不删除数据。
- **提前释放构建空间（保留运行中的人工验收环境）**：`pr_lifecycle.py prune-build <轮次> [--run RUN_ID]` 预览，确认后加 `--apply`，释放 `app-source/build`、Pods、原生测试缓存、已交付前端 `node_modules` 及本轮已登记的独占 Xcode DerivedData；保留设备安装、账本数据、Cloud 服务、静态网页和独立报告。
- **终结清理（全部 PR 合并或用户明确结束验收）**：使用主 BeeCount checkout 的 `scripts/qa/pr_lifecycle.py cleanup <轮次或规范 PR URL>` 查看当前清理清单；全部关联 PR 确认合并后加 `--apply` 自动回收；仅在用户明确结束验收时加 `--end-review`；明确保留用 `keep <轮次> on`。
- **自动补查与定时任务**：`pr_lifecycle.py reconcile` 全量列出所有轮次（含无 PR、保留、等待、异常）并按规范 PR URL 去重查询，正常等待返回 0、存在阻塞或损坏记录返回非零；`reconcile --apply` 仅销毁所有预期 PR 已合并且无保留、无活跃任务、身份与独立报告均核实的轮次（绝不使用 `--end-review`）。用户级每 15 分钟补查由 `pr_lifecycle.py launchd <status|install|enable|disable|uninstall>` 管理，并通过 `reconcile-config --disable/--enable` 提供禁用开关。
- **历史资源与工作树审计**：`pr_lifecycle.py audit [--family-repos]` 只读盘点旧轮次、Xcode DerivedData 候选、各工具托管 Git 工作树与证据健康状况，不直接删历史未登记目录或工作树。

脚本只针对已登记的私有 run 与已核验的外部构建目录。保持 run 标记、manifest 及外部最小身份，记录准确的 UDID / AVD、受保护设备和服务 PID 身份。合并条件使用各关联 PR 的 GitHub 实际状态。独立的验收 HTML、ZIP 和回执保存在 run 与工作树外。

引用 [完整清理规则](../isolated-app-cloud-qa/references/cleanup.md) 处理脚本尚未覆盖的已登记资源。只关闭本轮专用浏览器 profile 或明确属于本轮的标签页。保留正式账本、真机、其他项目设备及共享缓存（如 Xcode `ModuleCache`）。逐项回读，报告已移除、已核实不存在（`verified_absent`）和待处理（`pending` / `blocked_*`）。目录不存在或端口被复用时，根据删除意图与已记录身份核验，禁止按设备名或目录前缀（如 `Runner-*`）批量删除。
