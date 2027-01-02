# App 与 Cloud 隔离验收

流程 skill 随项目维护在 `.agents/skills/isolated-app-cloud-qa`；Codex 与 Claude Code 项目安装见 [项目 skill](PROJECT_SKILLS_ZH.md)。不再需要 honeycomb 或全局安装。新 run 自动记录 skill 仓库 SHA、完整目录 hash 与版本，并保存私有源码副本；可用 `--skill-dir` 指定另一份源码。旧 `--skill-repo` 仅保留兼容，已存在 run 的 manifest 和数据不会迁移。

先按改动范围选择验收：纯 App 改动默认只使用独立设备、本地合成数据和相关真实 UI，不需要启动 Cloud 测试环境；仅当修改 Cloud，或验收目标明确需要真实接口、同步链路和跨端往返时，才执行 App 与 Cloud 联调。是否启动 Cloud 不取决于 App 本身是否具有同步功能。

仅 App 仍需独立包及共享容器、产物身份核验、新设备保护、正常入口重启、脱敏报告和完整清理。Cloud 身份、Web 交接及双向同步在报告中标记“不适用（仅 App）”，无需 Cloud checkout、服务端依赖或 pnpm。`isolated_app_cloud.py prepare` 已支持 `--app-only`（仅 App 隔离 iOS 模拟器）与 `--cloud-repo`（App + Cloud 联调）两条路径，所有入口统一传 `--round <轮次>` 默认复用同轮设备并支持原地增量重建，不因纯 App 验收而启动 Cloud；跨 worktree 调用主 checkout 脚本时可传 `--app-repo "$PWD"`。现有 iOS 角标脚本 `notification_badge_check.py` 依赖联调 fixture，按纯 App 场景使用前需改用本地可见断言，不能沿用 Cloud 探针。

Android 角标已有仅 App 入口 `scripts/qa/android_notification_badge.py`，提供 `prepare / build / run / review`。它创建私有 Android AVD 和独立 QA 包，使用正常入口 APK 验证实际桌面角标、点击通知、持续任务及未来提醒，不启动 Cloud。环境要求、命令与范围见 [Android 角标专项](../../.agents/skills/isolated-app-cloud-qa/references/beecount.md#android-角标专项)。交接后只使用 `review`，不重放 fixture。

折叠屏验收在同一 runner 的 `prepare` 增加 `--device-profile foldable`。用独立 APK 和设备工具操作正常入口，再核对运行进程与已安装包。具体步骤见 [Android 折叠屏正常入口](../../.agents/skills/isolated-app-cloud-qa/references/beecount.md#android-折叠屏正常入口)。

以下环境和命令用于联调。当前支持首页复制交易、交易小票、父子分类改名同步、Web 交易图片、MCP 小票附件和账户金额可信度六种联调场景。单元/widget 测试与 fake-provider 同步测试仍是快速回归层，实服同步另行执行。

## 联调环境要求

- macOS、Xcode、已安装的 iOS runtime（默认 iOS 26.5）、项目支持的 Flutter；不得安装到现用模拟器。
- Python 3.12+；Cloud checkout 已 fetch `origin/main`，其 `.venv/bin/python` 包含兼容该版本的依赖。验收只读取这套 Python 运行时，不切换 Cloud 当前分支，不修改已有环境文件。
- Ruby 的 `xcodeproj`（项目 CocoaPods 已使用）：用于生成独立的 QA 原生 UI 测试工程，处理正常入口首次系统权限弹窗并断言主页交易可见。
- Node.js 20+ 与 pnpm：人工 Cloud 验收前在本次源码副本构建 web 前端，API 使用同一 QA origin，不能连接默认开发端口或现用 Cloud。
- QA 资源写入新建的系统临时目录，至少留出两个 App 构建及容器备份的空间。

## 联调执行

先运行不接触设备/服务端数据的脚本保护测试及功能回归：

```sh
python3 -m unittest discover -s scripts/qa -p 'test_*.py' -v
flutter test test/utils/transaction_copy_test.dart test/widgets/transaction_copy_gesture_test.dart
```

准备环境（以下为参数示例，按实际 checkout 路径替换）：

```sh
qa_round='<稳定轮次ID>'
git -C ../BeeCount-Cloud fetch origin main
python3 scripts/qa/isolated_app_cloud.py prepare \
  --round "$qa_round" --app-repo "$PWD" \
  --cloud-repo ../BeeCount-Cloud
```

纯 App iOS 验收可直接执行：

```sh
python3 scripts/qa/isolated_app_cloud.py prepare --app-only --round "$qa_round" --app-repo "$PWD"
```

多会话同时开发时，轻任务与定向单测不排队；高开销编译与设备自动化由 `scripts/qa/qa_scheduler.py` 按步骤动态调度（常规 2 并行、持续低负荷允许 3 并行，原生完整编译最多 2 项；高压时自动降并发或延后新步骤，不打断进行中任务与人工验收）。可通过 `python3 scripts/qa/pr_lifecycle.py overview` 或 `scheduler` 查看当前状态。

默认场景为 `transaction-copy`；分类关联修复使用 `prepare --scenario category-parent`。分类场景在真实 App 分类管理页改名父分类，等待浏览器在同一 QA 账本将父分类改为「QA Web伙食」、子分类「QA早餐」改为「QA早饭」，再通过实际同步引擎拉回并核对父子身份。网页操作由浏览器实际执行，不能以直接写 API 替代这两项 Web UI 验收。

分类删除使用 `prepare --scenario category-delete`。真实 App 编辑页删除无账单的父子分类，核对两条删除事件和 53/53 计数。隔离客户端再只发送父分类删除事件，复现 53/54。看到 `QA_STAGE_READY_CLOUD_CATEGORY_CLEANUP` 后，用这轮隔离管理员在数据清理页或真实管理 API 扫描并确认清理「QA旧版孤儿子分类」。App 核对收到子分类删除事件、计数恢复 53/53，以及保留交易和正常入口重启后的数据。

交易小票使用 `prepare --scenario transaction-receipt`。真实首页长按生成小票，核对字段开关及默认隐藏账户/账本；实际保存到相册、打开系统分享并由隔离原生 UI runner 取消，反复进入后检查原交易和 Cloud snapshot 未改变。覆盖美元收入原币金额、日元精度、转账双账户及暗色模式；经真实编辑器修改备注上传，再用真实 Cloud web 写 API 修改金额/备注并拉回，重新生成小票并核对。正常入口重启保留四笔交易和最终同步字段。系统分享取消不代表向外部联系人发送过图片；Android、真机、iPad 与相册权限拒绝需另行验收。

图片场景使用 `prepare --scenario web-transaction-images --cloud-ref <Cloud 功能提交 SHA>`。先通过 App 的实际附件服务保存合成图片并由真实引擎上传，再在同源 QA 网页完成新建、追加、单张移除后再追加、替换、删除全部和重新上传；每个阶段由 App 引擎拉回，核对附件身份、顺序和文件 SHA256，并打开生产预览页确认显示。App 预览页实际删除后，再核对 Web 附件为空。最终通过网页留下两张图片供人工验收，正常入口重启时再次核对元数据和文件内容。

测试在日志中输出 `QA_STAGE_READY_WEB_*` 等待实际浏览器操作。禁止用直接写 API 替代 Web 上传、移除和替换的前端验收。初始 App 图片是通过实际附件服务建立的合成 fixture，不代表系统相册选择器已经测试；该范围必须在报告中明确。Web 的取消、非法文件、失败重试、重复图片及窄屏预览另由浏览器实际执行，证据进入本次独立报告。

MCP 小票使用 `prepare --scenario mcp-receipt-attachments --cloud-ref <Cloud 功能提交 SHA>`。用新私有 PAT 经真实 Streamable HTTP 初始化、发现工具、上传两张同名合成小票并创建交易；由生产引擎拉回，实际打开 App 图片预览。覆盖不传/null 保留、重排、移除后追加、替换、清空、App 预览页删除上传、只读 PAT 与非法引用拒绝、重复同步和正常入口重启。此场景不等待 Web 操作；Web 查看与预览另由浏览器验收。

分类场景的正常入口检查断言主页合成交易可见，并读取 QA 数据库核对父分类名称、子分类稳定身份与本地 `parent_id` 关系。两种场景共用隔离措施，执行结果与截图仍只进入独立报告包。

账户金额可信度使用 `prepare --scenario account-balance-trust --cloud-ref <Cloud 功能提交 SHA>`。真实 App 页面创建欠款卡与溢缴卡、消费、超额还款、再次消费、检查普通账户全部流水及导入外币 CSV；上传后等待 `QA_STAGE_READY_WEB_ACCOUNT_TRUST`。在同一 QA 网页把「QA信用卡」改名为「QA Web信用卡」，并用正数 5000 创建欠款卡「QA Web欠款卡」，再由 App 拉回，核对账户身份、初始余额、交易关系、币种与重复同步。Web 首页另核验账户全局余额与当前账本交易排行。正常入口重启核验导入交易可见及最终账户字段持久化。

Cloud 默认取 `origin/main`；需要联调独立修复分支时，通过 `--cloud-ref <分支或 SHA>` 指定已提交的版本。manifest 记录解析后的实际 SHA，Cloud 当前 checkout 不切换。

命令打印本次私有 run 路径、新模拟器 UDID 和本地 Cloud origin。将打印的实际路径赋值给 `qa_run_dir`，不要引用旧 run：

```sh
qa_run_dir='/实际打印的/beecount-qa-随机目录'
python3 scripts/qa/isolated_app_cloud.py build --run "$qa_run_dir"
python3 scripts/qa/isolated_app_cloud.py preflight --run "$qa_run_dir"
python3 scripts/qa/isolated_app_cloud.py run --run "$qa_run_dir"
python3 scripts/qa/isolated_app_cloud.py restart-check --run "$qa_run_dir"
python3 scripts/qa/isolated_app_cloud.py review --run "$qa_run_dir"
```

通知角标回归（issue #557）在 `restart-check` 成功后，使用同一正常入口 QA App 执行：

```sh
python3 scripts/qa/notification_badge_check.py --run "$qa_run_dir"
```

原生 UI runner 核对新设备和正常入口二进制身份，向独立 QA 包注入合成 APNs 通知，实际读取主屏幕角标并验证冷启动、后台返回、前台横幅、点击通知和重复切换。该命令不重装 App，证据写入 `notification-badge.json` 和 `badge-*.png`；不将 APNs 注入写成本地定时提醒投递验收，也不代表 iOS 15 或真机已经验收。执行后运行 `review` 保留同一环境。

`build` 对目标工作树（`--app-repo`，默认当前 checkout）的 tracked 文件与 QA 入口做增量或全量源码同步，构建后记录独占 Xcode DerivedData、固化 Runner 与 Flutter 载荷摘要并核验实际主包和扩展的 ID / 签名 entitlement。同轮改代码后直接在原 run 上重新 `build` 复用设备与构建缓存；仅在设备/运行时不兼容或需保护已交接人工数据时，用 `--new-run --reason "<理由>"` 增开设备。不要将旧 artifact 当作新代码已通过。

`run` 用 `flutter drive --use-application-binary` 安装已经检查的同一产物，并明确指定新 UDID。测试使用生产首页、编辑器、真实 Repository、真实运行时 provider、SyncEngine 和鉴权，fixture 为合成数据。测试用例不得在普通 `flutter test -d <现用设备>` 下运行。

`restart-check` 构建正常 `lib/main.dart` 入口，先私密备份 QA 容器，核验新产物后只在本次 QA 设备安装/启动。独立 `.qa.smoke.xctrunner` / `.qa.smoke` 原生测试产物先核验身份，再在同一新 UDID 处理系统权限弹窗、断言主页修改后的复制交易和 55.5 金额可见；读取 QA sandbox 确认持久化并截取实际 App 画面。原生测试不启用并行设备克隆，结果包仍为私有证据。

`review` 是自动验收后的人工验收交接：核验当前安装的正常入口产物，启动本次 Cloud 和模拟器，打开 QA App，保持环境运行。复用同一数据库、凭证、origin 和现有 App；不执行迁移、重装、重新准备 fixture 或自动用例，不覆盖用户手工验收数据。旧 run 没有记录 Python 路径时加 `--cloud-repo <原 Cloud checkout>`。

交接前构建同一 Cloud SHA 的 web 前端，静态产物仅放到本次 `cloud-data/static`。构建子进程使用明确环境与同源 `/api/v1`，不继承现用 Vite API 设置。新环境启动 API 前就创建静态目录，保证网页路由已注册；QA 身份路由优先于 SPA fallback。已经交接的环境复用原网页产物，不重复安装或构建。

打开 QA Cloud 的浏览器页面，使用本次私有凭证登录和 App 相同的 QA 账号，选中同一账本并展示交易列表。凭证只在内存与授权的 QA 登录表单中使用，不打印到聊天、日志或公开报告。保留登录页面供用户继续操作；自动验收、浏览器页面查看与用户人工验收分开记录。

自动验收或报告打包完成后保持本地服务和模拟器运行。交付时说明 App 入口、Cloud 地址、run 身份及版本，并通过 `pr_lifecycle.py report` 按内容哈希将报告独立归档到 run 与工作树外。正常入口、`check-handoff` 与报告校验通过后，可执行 `pr_lifecycle.py prune-build "$qa_round" --apply` 提前释放本轮构建中间物与独占 DerivedData，继续保留运行中的设备、人工账本和 Cloud 供复核。接续合并时按 PR 查找记录，确认所有关联 PR 已合并后立即清理；本机亦可通过 `pr_lifecycle.py launchd` 安装每 15 分钟自动补查任务（带 `reconcile-config --disable` 开关）。用户提前结束验收或要求完整清理时也执行，明确要求继续保留环境时除外。

以下命令只用于临时停止，不属于完整清理：

```sh
python3 scripts/qa/isolated_app_cloud.py stop --run "$qa_run_dir"
```

`stop` 只停止 manifest 中 PID/启动时间/命令匹配的 QA 服务以及对应 QA 模拟器，保留数据和证据。验收结束时必须再按[完整清理说明](../../.agents/skills/isolated-app-cloud-qa/references/cleanup.md)删除本轮所有 run（含失败、重试和替代环境）的模拟器本身、数据库、附件、私有备份、源码副本、构建缓存和专用浏览器 profile。只保留 run 外已校验的独立报告、ZIP 和最小清理回执；已发布包不改写。结束聊天、创建 PR 或输出报告不触发清理。禁止使用全局 shutdown、默认 compose volume 清理或按进程名批量 kill。

## 隔离保证

- 新模拟器名含 run ID，创建前全部已有 UDID 写入保护名单；所有设备操作都显式使用本次新 UDID。
- QA 源码副本使用 `com.tntlikely.beecount.qa`、独立 extension、`group.com.tntlikely.beecount.qa`，移除正式 iCloud entitlements 与 Info 配置。正式 checkout 的 iOS 配置和 widget 代码不改写。
- Cloud 固定为指定 ref 的源码快照；独立 cwd 无 `.env` / `.env.local`，子进程使用明确环境变量，新数据库、附件、备份、restore、RAG 与 rclone 路径都在 run 内。
- Cloud 绑定随机 loopback 端口，App 测试先核对 QA 服务标记和真实 provider origin。凭证随机生成，管理员凭证预设，避免服务默认打印管理员密码。
- 备份调度与 RAG 定时刷新关闭，汇率代理关闭；外币验收使用明确折算快照。
- 集成测试前后备份 QA data 和 App Group 容器；原始日志、测试数据库、凭证及构建产物仅留在权限 `0700` 的 run 中。

## 验收与证据

`evidence/acceptance.json` 记录实际执行的逐项结果与源/新交易 syncId；截图由 integration driver 生成。`cloud-projection.json` 读取新 Cloud 数据库的真实 projection；`environment.json` 记录源码/产物 hash 和环境身份；`restart-persistence.json` 与正常入口截图补充持久化结果。

核心流程：首页长按 → 预填 → 取消/编辑保存 → App 上传 → Cloud snapshot 与数据库核对 → 真实 web 写 API 修改 → App 拉回 → 多次同步不增笔数。补充收入、转账余额、外币和标记、附件/周期不继承、首页切换账本、共享 editor 身份及资源引用。

服务不可用场景由私有 QA wrapper 对 `/api/*` 返回 503，再恢复实际服务；这是 Cloud 故障模拟，不宣称设备飞行模式已测试。现用宿主机网络不受影响。

权限阻断用例只修改 QA 本地已知角色与资源镜像。先让 QA 服务返回 503，并等待已有同步结束，再构造缓存，避免背景刷新覆盖 fixture；用例结束后恢复真实服务与本地镜像。Cloud 当前支持 owner/editor，不得将本地 viewer 阻断写成服务端 viewer 或撤销成员验收。

### 独立报告交付

执行结果、截图和 JSON 留在忽略目录或仓库外；不加入功能分支的提交。项目维护测试源码、runner 和本流程说明。

将检查后的证据整理为离线 HTML 报告，按“界面效果 → 操作闭环 → App/Cloud 数据对照 → 场景分组结果 → 范围与限制”组织。默认展示人能读懂的结论、关键数值与截图；SHA、设备身份、命令及完整 JSON 放在折叠技术附录中。截图可查看原图，手机宽度下仍可阅读。

报告逐项标记 `PASS / FAIL / 未执行`，注明实际 App/Cloud/skill SHA、命令和退出码。不能将计划、fake 测试或接口 200 当作实服同步通过；需要核对交易身份、笔数、业务字段与原交易未改变。区分真实权限与本地缓存 fixture、Cloud 写 API 与 web 前端、503 与实际断网。

完整包包含 `index.html`、打开说明、合成数据截图、脱敏 JSON、文件 manifest 与 SHA256 校验表，压缩为独立 ZIP。打包前检查凭证、token、私人绝对路径与文件清单，解压后核验校验表并检查报告布局。不要将原始 run manifest 直接复制到公开包，其中包含私有路径。

报告是自动验收时的证据快照，人工验收后的数据可能变化。报告中单列当前环境交接状态；生成 ZIP 不要求先停止服务，也不能将正在运行的环境写成已清理。

已经授权交付目标 PR 时，使用 [BeeCount PR 验收证据 skill](../../.agents/skills/beecount-pr-qa-evidence/SKILL.md) 发布完整 Markdown，附原版 HTML 和 ZIP 并回下载核验。跨仓联调共用一份报告，其他关联 PR 写本仓验收摘要、覆盖范围和依赖，并链接到报告所在的 PR。

原始 credential/env 文件、完整日志、App 二进制、数据库和私人备份不得提交。公开报告不含测试密码、token 或私人绝对路径；截图只含本次合成数据。
