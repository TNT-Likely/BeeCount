# BeeCount 项目适配

App 仓维护 `scripts/qa/isolated_app_cloud.py`、`scripts/qa/test_isolation.py`、`integration_test/*_live_test.dart` 和 `docs/contributing/ISOLATED_APP_CLOUD_QA_ZH.md`。执行前读项目 guide 与当前 runner，先选择验收范围，以下命令中的路径和 ref 按本次 checkout 替换。

## 仅 App

纯 App 改动默认使用独立设备、本地新数据库和合成数据，执行相关真实 UI、正常入口重启及持久化检查，不启动 Cloud、不创建服务账号、不构建 Web，也无需 Cloud checkout、服务端 Python 依赖或 pnpm。报告注明 Cloud 与双向同步“不适用（仅 App）”。

保留同样的隔离身份核验：私有 run 与所有权标记、源码/skill hash、原有设备保护名单、run 所属的 UDID/serial、独立包和共享容器、安装前产物核验及已有 QA 数据备份。按被测功能设置本地 fixture 和可见断言；交接同一正常入口 App，清理实际创建的本轮资源。

`isolated_app_cloud.py prepare` 支持 `--app-only`（仅 App）和 `--cloud-repo`（App + Cloud 联调）。所有入口（App-only、Cloud 联调、Android）统一传 `--round "$qa_round"`，默认复用同轮已登记的兼容设备；改代码后直接在同 run 上原地增量重建，保留设备、数据库、附件与备份。旧工作树直接调用主 BeeCount checkout 的脚本并传 `--app-repo "$PWD"`。确有设备/运行时不兼容或需保护人工验收数据时，才加 `--new-run --reason "<理由>"` 增开设备。Android 使用下方私有 AVD 入口。复用所需的源码副本、产物和设备核验能力，按实际独立 App 入口执行；需要适配测试驱动时移除 Cloud 探针、鉴权、同步 fixture 及 Cloud 特有的可见文字依赖，不能伪造服务成功结果。现有 `notification_badge_check.py` 依赖已完成联调的正常入口 App，仅用于复用该类 run，不作为纯 App 验收必须启动 Cloud 的理由。

```sh
qa_round='<稳定轮次ID>'
python3 scripts/qa/isolated_app_cloud.py prepare --app-only --round "$qa_round" --app-repo "$PWD"
qa_run_dir='<本次输出的私有run目录>'
python3 scripts/qa/isolated_app_cloud.py build --run "$qa_run_dir" --app-repo "$PWD"
python3 scripts/qa/isolated_app_cloud.py run --run "$qa_run_dir"
python3 scripts/qa/isolated_app_cloud.py review --run "$qa_run_dir"
# 交付检查通过后，可提前释放可再生构建中间物与独占 DerivedData（保留运行中的设备与账本）
python3 scripts/qa/pr_lifecycle.py prune-build "$qa_round" --apply
```

### Android 角标专项

`scripts/qa/android_notification_badge.py` 是仅 App 入口，在 macOS 本机已安装的 Android SDK / API 37.2 镜像上创建私有 Pixel AVD；不启动 Cloud。保护全部已有 adb serial 和 AVD，主包为 `com.tntlikely.beecount.qa.dev.debug`，测试包再加 `.test`。安装前核对 APK 实际包名、FileProvider、instrumentation 目标和两包一致的签名；不是只检查 Gradle 配置。传 `--round "$qa_round"` 默认复用同轮 AVD，支持原地增量重建与 `prune-build`。

```sh
python3 scripts/qa/android_notification_badge.py prepare --round "$qa_round" --app-repo "$PWD"
qa_run_dir='<本次输出的Android私有run目录>'
python3 scripts/qa/android_notification_badge.py build --run "$qa_run_dir" --app-repo "$PWD"
python3 scripts/qa/android_notification_badge.py run --run "$qa_run_dir"
python3 scripts/qa/android_notification_badge.py review --run "$qa_run_dir"
```

使用正常 `lib/main.dart` APK，由独立原生 runner 点击真实桌面图标、展开通知栏并点击通知；核对旧版通知、带 tag 通知、前后台切换、桌面角标、持续任务、不显示角标的渠道，以及前台清理后未来真实闹钟仍可触发。合成通知和闹钟由测试 fixture 准备，不代表 Flutter 每日重复调度或各厂商桌面都已实测。Android 17 的系统分组摘要不计入 fixture 通知身份。

失败证据按 attempt 保留。`run` 是自动 fixture 回放，交接后禁止再运行；`review` 只核对已安装产物并恢复同一正常 App，不重装或改写人工数据。清理时按实际 serial、AVD 名称、PID 和本轮私有目录核对，只关闭该模拟器并删除私有 AVD / run，不删除 SDK、已有 AVD 或已连接手机上的 App。

### Android 折叠屏正常入口

在同一 Android SDK 镜像上使用 `--device-profile foldable` 创建轮次专属的 `7.6in Foldable` AVD。用同一 run 分别构建已固定的基线和候选。每次安装前核对独立 QA APK 的实际应用 ID、FileProvider、签名和文件摘要，有数据时执行私有备份。

```sh
python3 scripts/qa/android_notification_badge.py prepare --round "$qa_round" --app-repo "$PWD" --device-profile foldable
qa_run_dir='<本次输出的 Android 私有 run 目录>'
python3 scripts/qa/android_notification_badge.py build --run "$qa_run_dir" --app-repo "$PWD"
# 确认本轮模拟器已完成开机
python3 scripts/qa/android_notification_badge.py install --run "$qa_run_dir"
```

用验收客户端的设备工具选择本轮模拟器，打开 `com.tntlikely.beecount.qa.dev.debug`，完成首次设置和实际界面操作并截图。设备工具需要支持验证所使用的姿态。按实际窗口与折叠信号记录结果，单纯缩放窗口的结果单列。

```sh
python3 scripts/qa/android_notification_badge.py check-installed --run "$qa_run_dir"
# 人工验收交接时保护本轮环境与数据
python3 scripts/qa/android_notification_badge.py check-installed --run "$qa_run_dir" --handoff
```

`check-installed` 校验运行进程和已安装 APK 的摘要。界面可操作、姿态变化和本地结果由对应操作证据证明。角标的自动 fixture 与 `review` 命令仅适用于原 Pixel 配置。

如果原 run 的设备尚未就绪，`prepare` 保留该 run，待本轮设备可用后复用。确需更换设备时提供 `--new-run --reason "<原因>"`。

## App 与 Cloud 联调

涉及双向同步、附件、业务写入、Cloud 投影或迁移时，按 [双向同步基线](../../../../qa/cloud_sync/README.md) 运行 `scripts/qa/cloud_sync_baseline.py`。指定候选 Cloud 提交，在 SQLite 与 PostgreSQL 核对四向同步，并把同一轮 JSON、HTML、ZIP 和对应提交附在相关 PR。宿主基线与下方设备界面验收分别登记。

仅当修改 Cloud，或验收目标明确涉及真实接口、同步链路和跨端往返时执行以下流程，并记录选择联调的原因。

```sh
python3 -m unittest discover -s scripts/qa -p 'test_*.py' -v
python3 scripts/qa/isolated_app_cloud.py prepare \
  --round "$qa_round" --app-repo "$PWD" \
  --cloud-repo ../BeeCount-Cloud --cloud-ref <已提交的分支或SHA> \
  --flutter <Flutter可执行文件>
```

`prepare` 会创建或复用同轮私有 run 和模拟器，并打印 run 路径、UDID 和 loopback Cloud origin。同一功能已有身份和场景均匹配的未交接本轮 run 时，传相同 `--round` 默认复用设备（Cloud SHA 变化时原地刷新 Cloud 源码与新库，不另建模拟器）；增开新设备须传 `--new-run --reason "<理由>"`。人工验收交接后用 `review` 恢复，交付通过后可执行 `pr_lifecycle.py prune-build "$qa_round" --apply` 释放构建中间物。

```sh
qa_run_dir='<本次打印的run目录>'
python3 scripts/qa/isolated_app_cloud.py build --run "$qa_run_dir" --app-repo "$PWD" --flutter <Flutter可执行文件>
python3 scripts/qa/isolated_app_cloud.py preflight --run "$qa_run_dir"
python3 scripts/qa/isolated_app_cloud.py run --run "$qa_run_dir" --flutter <Flutter可执行文件>
python3 scripts/qa/isolated_app_cloud.py restart-check --run "$qa_run_dir" --flutter <Flutter可执行文件>
python3 scripts/qa/isolated_app_cloud.py review --run "$qa_run_dir"
```

默认 Cloud ref 为 `origin/main`，本地 checkout 分支不切换。联调修复时显式指定 ref，manifest 记录实际 SHA。Cloud checkout 的 `.venv/bin/python` 只读复用；数据库迁移在新目录执行。runtime 参数取本机已安装版本，默认值不代表本机一定可用。

runner 默认从本 App 仓 `.agents/skills/isolated-app-cloud-qa` 记录 skill 的仓库 SHA、完整目录内容 hash 和 metadata.version，并保存私有源码副本。显式使用另一份项目 skill 时传 `--skill-dir <skill目录>`。旧 `--skill-repo` 仅保留历史命令兼容；新环境无需 honeycomb checkout。安装位置、客户端目录与 skill 的版本证据分别记录实际值。

按当前 runner 的 `--scenario` 选择验收场景：默认首页复制 `transaction-copy`，支持时可选分类父子关系 `category-parent` 、网页图片 `web-transaction-images` 或 MCP 小票 `mcp-receipt-attachments`。图片场景由 `web_transaction_images_live_test.dart` 与真实 Web UI 配合；看到 `QA_STAGE_READY_<阶段>` 后完成对应网页操作，再等待下一阶段。等待操作超时仍是该次驱动失败；保留原始退出码，并将后续独立复核结果分开报告。合成 App 图片 fixture 不代表系统相册选择器已验收。

MCP 场景使用 `prepare --scenario mcp-receipt-attachments --cloud-ref <功能 SHA>`，由 `mcp_receipt_attachments_live_test.dart` 使用本次私有 PAT 经真实 Streamable HTTP 的 initialize、tools/list、tools/call 上传合成小票，再创建/编辑交易。不能用直接调用 Python tool 函数或 JWT 写 API 替代 MCP 协议验收。核对 MCP→App 的有序文件身份、SHA 与生产预览，以及 App 实际预览删除→MCP 查询；覆盖省略/null 保留、空列表清空、替换和只读 PAT 拒绝。客户端文件上传脚本也应在同一私有环境实跑，远程 Cloud 不读取客户端路径。Web 图片查看与正常入口重启独立核对；MCP 审计日志排除 Base64 与文件名，公开验收包排除 PAT、Base64 和私人文件名，仅保留合成数据与可公开元数据。

本地文件入口还需独立运行 `scripts/mcp_local_files.py` 的真实 stdio MCP 客户端链路：`upload_attachment(file_path=...)` 的工具 schema 不暴露 Base64；使用大于 680KB 的合成原图，核对本地文件、Cloud 实际存储与 App 下载文件的字节数及 SHA256 全部相同，禁止为适应模型参数而缩放、转码或拆分图片。验证目录外文件、符号链接越界和空文件拒绝，其余读写工具及原始 Cloud 错误结果仍能转发。Claude Code 安装与 health-check 单独记录，具体模型会话内的手工验收交给用户；不把 SDK 验收写成 LLM 客户端 UI 验收。

`review` 启动或复用同一 run 的 Cloud，恢复已核验的正常入口 QA App 并打开模拟器；不迁移、重装或重新生成 fixture。旧 run 缺少 Python 路径时加 `--cloud-repo <原 checkout>`。交付后保持运行供人工验收；关联 PR 全部确认已合并后，默认立即执行[完整清理](cleanup.md)，包括本轮失败和重试的 run，除非用户明确要求继续保留。用户提前确认验收结束或要求完整清理时也执行。`stop --run "$qa_run_dir"` 仅用于临时停止，保留数据；终结清理还必须删除模拟器本身和临时 run 数据。报告记录自动验收快照，另写清理回执；打包、创建 PR 和结束聊天不触发清理。

人工 Cloud 验收需要 Node.js/pnpm，在本次固定 SHA 的源码副本构建 web，产物进入本次静态目录并使用同源 QA API。准备阶段创建静态目录，QA 身份路由优先于 SPA fallback。用浏览器打开本次 origin，登录与 App 相同的私有 QA 账号，选中同一账本并保留交易列表；不打印密码或 token。页面可查看不等于完整 web UI 回归通过。

## 本适配的身份和证据

QA 主包 `com.tntlikely.beecount.qa`，扩展 `.qa.BeeCountWidgetExtension`，App Group `group.com.tntlikely.beecount.qa`；所有已有模拟器受保护。产物身份不符时不可安装。

`restart-check` 用项目 CocoaPods 已使用的 Ruby `xcodeproj` 生成原生 UI 测试工程。构建后的 `.qa.smoke.xctrunner` / `.qa.smoke` ID 先核验，再在同一 UDID 处理首次通知权限弹窗、断言复制交易与金额可见；不启用并行模拟器克隆。

`evidence/` 下：逐项 `acceptance.json`、真实 Cloud `cloud-projection.json`、`environment.json`、正常入口 `restart-persistence.json` 和合成数据截图。environment 还记录原生 UI 测试退出码；不能仅凭进程存活和数据库有数据判定正常入口完成。原始日志、credentials/env、构建产物、原生 xcresult 及 `private-backups/` 留在私有 run，不复制到 PR。

首页复制用例覆盖：实际长按菜单与预填、取消后再次复制、独立新身份、编辑备注与重复保存、当前日期、标签/账户/标记/币种、收入/转账余额/外币、原附件及周期关系不继承、首页切换账本、服务 503 后恢复、真实 owner/editor 邀请与共享资源引用、Cloud web 写 API 修改后拉回、多次同步及正常入口持久化。

权限阻断用例修改的是 QA 本地已知角色与资源镜像。先启用 QA 503 并等待已有同步结束，避免后台刷新恢复实际 editor 角色或资源；finally 恢复服务及镜像。Cloud 当前支持 owner/editor，不得宣称已测服务端 viewer 或撤销成员。服务 503 不能宣称已测飞行模式。Android、真机和 web 前端需要独立适配，当前 iOS 用例不能替代。

## 报告交付

完整验收结果在忽略目录或仓库外制作离线 HTML 与 ZIP，不提交到功能分支。用界面截图、操作流程和本地结果展示结论，联调时再附 App/Cloud 对照；仅 App 无需 Cloud projection 或 Web 交接。按场景分组列实际断言，技术元数据与 JSON 放折叠附录。包内加入打开说明、manifest 与 SHA256 校验表；不得复制包含私人路径的原始 run manifest。

已有授权目标 PR 时按 [PR 验收交接](pr-lifecycle.md) 发布完整报告和附件，登记各 PR 与本轮资源的关联。跨仓 PR 各自保留验收摘要、覆盖范围与依赖，并共用一份验收报告。
