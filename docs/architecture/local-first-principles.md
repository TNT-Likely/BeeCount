# BeeCount Local-First（本地优先）工程基准原则

BeeCount 的核心前提是**本地优先（Local-First）**：App 始终以本地 SQLite（Drift）与本地持久状态为第一事实源，**UI 读本地、写本地**；远端云端状态的变化通过同步引擎（`SyncEngine` / WebSocket / 后台静默刷新）异步落到本地，再以响应式方式驱动界面更新。

任何新增功能、页面改造、云端能力接入与 Code Review 都必须严格遵守以下基准原则。

---

## 1. 数据读取：永远本地优先（Cache-First / Local-First）

- **禁止 Network-First 阻塞首屏**：业务页面（账单、周期记账、分类、账户、预算、标签、日历、统计、汇率、共享账本等）进入时，**禁止**先发起网络请求并用全屏 `CircularProgressIndicator` 阻塞展示。
- **云端主导资源的降级规范（SWR / Stale-While-Revalidate）**：对于由服务端主导执行的云端对象（例如 BeeCount Cloud 周期规则），必须优先读取本地持久缓存或同步镜像立即渲染，再在后台静默拉取最新快照并无感更新；仅在**从未产生过任何本地缓存的绝对首次**允许轻占位，且一旦有缓存，弱网或离线必须继续呈现本地缓存而非全屏报错。
- **同步引擎顺手预热缓存**：远端变化由 `SyncEngine` 在同步/实时事件链路中后台落本地（表或持久缓存），确保用户点进功能页之前本地数据就已经是热的。
- **能力探测本地持久化**：服务端版本与能力位（如 `recurring_rules_v1`、`transaction_move_v1`）统一复用 `/version` 结果并持久化到本地 `SharedPreferences`，禁止在启动页（Splash）、页面路由入口、或 SQLite 事务锁内同步发起阻塞 HTTP 探测。

## 2. 数据写入：先写本地，异步同步

- **写操作本地即时生效**：常规业务写入（记账、编辑、删除、分类/账户/标签/预算/偏好变更）必须先落本地并即时刷新 UI，同步工作通过持久化 outbox（`local_changes`）或非阻塞后台任务（`unawaited`）异步推送，禁止让用户等待远端 HTTP 完成。
- **禁止在本地写路径中附带网络调用**：如作者标记（`TxAuthorService`）、统计刷新等辅助步骤只能读取本地同步/缓存状态（例如 `currentUserId`），严禁在本地保存链路中触发 token refresh 或静默登录请求。
- **禁止持 SQLite 写锁做网络 I/O**：`db.transaction(() async { ... })` 内部只允许纯本地数据库操作，任何网络判断或远程调用必须完全移出数据库事务之外。

## 3. 认证与网络健壮性红线

- **分离"读本地登录态"与"网络续期"**：
  - UI 初始化、页面路由、本地写路径一律使用同步本地态（`BeeCountCloudAuthService.cachedCurrentUser` / `currentUserId`），不触发网络请求。
  - 冷启动 `initialize()` 恢复本地持久化 session 后立即对外发出本地状态，若 token 过期只在后台 `unawaited` 静默刷新。
- **断网 / 弱网绝不抹除本地登录态**：`refreshSession` 仅在服务端明确返回 `401 / 403` 认证拒绝时清理本地 session；遇到 `SocketException`、`TimeoutException`、`ClientException` 或 `5xx` 临时错误必须完整保留本地 session。
- **所有 HTTP 请求必须有明确超时**：底层网络客户端禁止无超时挂起（默认统一保护超时上限，且 UI 路径禁止串行等待多源长超时链）。

## 4. Riverpod 与 UI 零闪屏规范

- **高频本地核心数据禁止滥用 `.autoDispose`，重型交易统计流避免永久挂流**：账本、周期规则、日历、记账分类网格、附件目录等高频核心本地实体 Provider 必须保留内存态（不使用 `.autoDispose` 或显式 `keepAlive`）并绑定对应数据源失效依赖；监听全量 `transactions` 聚合的重型管理页流（如 `categoriesWithCountProvider`）保留 `.autoDispose`，在页面层用按 `repo` 弱引用快照实现二次进入零转圈、退出页面零后台 SQL。
- **同作用域刷新保留旧数据（`skipLoadingOnReload: true`），跨作用域切换严禁混用**：
  - 仅在同一数据作用域（同账本、同本位币、同账号）响应刷新 tick（`syncGenerationProvider`、`statsRefreshProvider`、`sharedResourceRefreshProvider`、`budgetRefreshProvider`、`rateRefreshTickProvider` 等）时才启用 `skipLoadingOnReload: true`，禁止把旧本位币汇率或旧账本标签在加载窗口内标成新作用域或允许提交写入。
  - **高危红线**：表单类页面（尤其是记账/转账/周期规则编辑器）严禁因为后台同步或能力探测刷新而卸载子树导致用户草稿丢失。
- **禁止在 `build()` 中反复新建 `Future`**：自定义图标路径解析、本地目录获取等一次性结果必须做同步内存缓存；已有内存数据的弹窗/子视图（如已传入 `candidates` 的账本选择器、已传入 `categoriesWithCount` 的子分类弹窗）必须同步渲染，禁止套无意义的 `Future.value` + `FutureBuilder`。
- **局部辅助网络区不抢占主列表**：账本页远端恢复区、同步状态条等仅在有明确结果或错误时按需渲染，禁止在每次本地写入后弹出大面积转圈导致界面跳动。

## 5. SQLite 索引与本地查询红线

- **高频过滤与 JOIN 列必须建立非唯一索引**：新增表或新增高频按外键/条件查询时，同步在 `BeeDatabase._ensureQueryIndexes()` 幂等补齐索引并补充 `EXPLAIN QUERY PLAN` 回归测试（参见 [database-query-indexes.md](database-query-indexes.md)）。
- **禁止循环 N+1 与全表拉内存聚合**：
  - 禁止在 `for` 循环中逐条查分类/账户/交易/预算统计；
  - 计数与汇总优先使用 SQL `COUNT` / `SUM` / `GROUP BY` 或单次查询构建 `Map` 做 O(N) 聚合。

## 6. 变更前 / PR 自检清单

1. 新页面或修改的页面在**完全飞行模式（断网）**下能否秒开并看到完整本地内容？
2. 离开页面再重新进入、切换 Tab / 筛选周期时，是否会闪现整页 `CircularProgressIndicator`？
3. 后台同步推送一条远端变更（`syncGenerationProvider++`）时，当前停留页是否保持稳定、正在编辑的表单草稿是否完好无损？
4. 所有新增或修改的 HTTP 调用是否配置了超时？断网失败是否会误清本地状态或阻断本地写入？
5. 所有新增 SQLite 查询是否命中索引、无 N+1 循环查库？
