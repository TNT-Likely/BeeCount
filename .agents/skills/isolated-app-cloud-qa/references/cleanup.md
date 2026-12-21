# 验收结束后的完整清理

按 [PR 验收交接](pr-lifecycle.md) 确认触发条件和本轮资源。所有关联 PR 合并后在当前会话立即清理，用户提前结束验收或要求完整清理时也执行。用户要求继续保留时保留人工验收环境。

仅 App 和联调都按实际资源清理。仅 App 的 Cloud PID、账号、数据库及 Web profile 均不适用，不因缺少这些资源判定身份不完整，也不为清理而启动 Cloud。

## 保留交付物，核对本轮资源

- 合并触发清理时，从交接记录取得所有关联 PR，并查 GitHub 的实际 `MERGED` 状态。跨 App/Cloud 联调等相关 PR 都合并后再回收共享环境。
- 确认脱敏 HTML、ZIP、清单与 SHA256 已保存在所有待删除 run 之外，且解压校验通过；必要的失败证据先纳入独立报告。已发布 ZIP 不改写，另在 run 外保存最小清理回执。终结清理不再为这些待删除的 QA 数据创建新备份。
- 从交接记录、原始创建记录及逐个 manifest 列出本轮全部 run，包括准备失败、重试和已替代的环境。只处理逐项核验过的确切资源。核对根目录、`.qa-owner`、`run_id`、manifest 中的 root、QA bundle ID；拒绝目录越界或通过符号链接指向其他位置。对已有清理回执的资源，验证当前确实已移除后跳过。
- 逐个列明实际存在的服务 PID/启动时间/命令及工作目录、专用浏览器的 PID/profile 路径、模拟器的确切 UDID/名称/runtime 与该 run 创建前的保护名单。先记录目录占用与清理前的非目标设备，便于核对结果。身份冲突的资源停止操作并报告，不扩大删除范围。

## 停止并删除

1. 停止身份匹配的本轮服务和 QA 设备。联调 run 使用 runner 的 `stop --run <确切目录>`；仅 App 使用其实际独立入口，不执行要求 Cloud 的停止命令。确认进程退出，不能只发信号就删除仍在使用的目录；超时先检查本次进程的实际状态。
2. 关闭本轮创建的浏览器标签页。专用浏览器进程只在命令中的 `--user-data-dir` 精确属于该 run 时停止；核对其子进程也已退出后，再删除 profile。日常浏览器只关闭本轮标签页，不删除用户 profile、不停止其他会话。
3. 再次确认 UDID 不在该 run 的 `protected_udids` 中，且当前设备名称/runtime 与 manifest 一致。对这个确切 UDID 执行 `xcrun simctl shutdown <UDID>`（若仍在运行），然后 `xcrun simctl delete <UDID>`。只 shutdown 或 uninstall App 都不能回收整个模拟器。不得使用 `booted`、`all`、`unavailable` 或设备名称匹配批量删除。
   Android run 核对 serial 不在 `protected_serials` 中、`adb -s <serial> emu avd name` 与 manifest 相符、模拟器 PID/启动时间匹配后，仅对该 serial 执行 `adb -s <serial> emu kill`；退出后随 run 删除私有 AVD 注册和设备目录。端口被其他 AVD 复用时不关闭它，只按已核验的私有目录回收已退出的旧资源；不删除全局 AVD 或操作已连接手机。
4. 核验并删除本轮已登记的外部独占构建目录（如 `manifest['external_build_dirs']` 中的 Xcode DerivedData，必须逐项校验位于 `DerivedData` 直接子目录、非 `ModuleCache*`、非符号链接、`info.plist` 的 `WorkspacePath` 精确属于本 run、inode 未被替换且无活跃进程占用），再对核验后的确切 run 根目录执行受路径约束的递归删除，涵盖数据库、附件、凭证/env、私有备份、原始日志、测试证据副本、源码快照、App/原生 UI 构建与 xcresult、前端依赖与产物、专用浏览器 profile。目录中的链接只删除链接本身，不跟随删除目标。历史未登记的 DerivedData 仅由 `pr_lifecycle.py audit` 列为候选，禁止按 `Runner-*` 前缀批量删除或清空 `ModuleCache`。准备阶段未创建 UDID 的 run 不操作任何设备，仅回收可核验的服务和目录。
5. 本轮额外创建的临时 Git worktree，只有在工作区干净、所需提交已合并或另行保存、不含未归档 QA 证据或大体积人工数据、没有进程继续使用它时，才通过原托管工具（T3 / Codex / Orca / `git worktree remove`）归档或移除；先用 `pr_lifecycle.py audit --family-repos` 核对候选清单。保留常驻 checkout、用户专门保留的工作树、其他任务的 worktree、全局 Flutter/Xcode/runtime、pnpm 缓存及共享虚拟环境。

现有 `stop` 保留数据、`prune-build` 仅释放可再生构建中间物并保留运行中的人工验收环境，两者都不是终结清理命令。不能以“服务已关闭”或“构建已裁剪”替代终结删除步骤，也不能清空系统临时目录、整个 CoreSimulator/Devices 目录、Docker 全局 volume 或共享构建缓存。

## 验证与交接

核对目标 PID 已退出、目标 UDID 不再出现在设备列表且设备目录已移除、run/profile 目录不存在；确认非目标设备及常驻目录仍在，独立报告和 ZIP 校验值未变。记录实际回收情况及残留，失败不能写成已清理。

清理回执仅保留 run ID、PR 合并身份、设备 UDID、删除结果和空间回收概况，不包含凭证、原始日志或数据库。交付时明确“测试环境已删除，独立报告保留”，不再将旧 Cloud 地址标成可用，也不为更新清理状态重新上传或替换原验收包。
