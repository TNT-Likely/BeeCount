# 服务契约

这里负责连接外部系统，例如向汇率源发请求、从文件读取字节、调用平台通知。判断一段代码是否属于服务，可以问 **换掉网络来源、文件格式或平台 SDK，哪部分需要跟着改**。把这部分和它专用的解析、协议转换放在一起。

## 用一次汇率刷新划分职责

| 问题 | 归属 | 项目中的例子 |
|---|---|---|
| 当前账本用什么本位币，何时刷新，向界面发布哪个状态 | Provider 观察当前作用域，传入参数并管理生命周期 | [currency_providers.dart](../providers/currency_providers.dart) 创建服务，调用 `fetch(base)` |
| 请求哪个源、何时超时、响应是什么格式 | 服务接触网络，返回结果或可区分的失败 | [ExchangeRateService](currency/exchange_rate_service.dart) 可注入 Dio，提供日期、来源和报价 |
| 手动汇率和自动汇率谁优先，缺失时如何处理 | 业务规则。新规则归 [modules](../modules/README.md) 的相应业务 | 已有 [rate_math.dart](currency/rate_math.dart) 实现手动优先，缺失不默认为 1。随对应需求迁移，先保留[行为测试](../../test/services/rate_math_test.dart) |
| 读取或写入本地汇率 | [仓储](../data/repositories/exchange_rate_repository.dart)持有本地查询与事务 | 页面以本地数据为准，后台拉取成功后再更新本地 |

## 新增能力

- 先复用 `lib/services/<能力>/`。名称用小写英文和下划线，如 `currency`、`platform`、`system`、`import`。文件名描述具体能力，如 `exchange_rate_service.dart`、[file_reader.dart](import/file_reader.dart)。只有一个函数也可以，按需拆分客户端和解析器。根目录旧文件保留到所属操作迁移时。
- 页面负责选择、确认、导航和提示。Provider 或 `app/composition` 组装实例。平台回调、后台任务或其他服务也可以调用技术能力。把必要参数、窄接口或回调传进来，不要求调用方交出整个 `Ref`、`ProviderContainer`、`BuildContext` 或总仓储。谁创建长期订阅、计时器或客户端，谁负责释放。
- 业务用例需要外部数据时，优先把结果作为输入。确实要由用例决定何时调用时，传入纯 Dart 函数或最小接口，由外层绑定实现。模块不导入具体服务。平台入口复用已授权的公开操作，不另写一次入账、权限或冲突规则。
- 按[本地优先原则](../../docs/architecture/local-first-principles.md)给网络请求设超时，区分失败和正常空结果。网络调用不得进入本地保存路径或数据库事务。需要同步的用户写入由仓储在同一事务内登记待推，提交后才唤醒同步。离线和后台失败保留已提交的结果。

## 改旧代码

先按[迁移清单](../../docs/architecture/p1-migrations.md)选本次操作。例如 P1-37 的[链接服务](platform/app_link_service.dart)保留链接解析，授权后调用公开记账操作。P1-45 涉及的[图片入口](../utils/image_billing_helper.dart)还混有交互，按[旧工具契约](../utils/README.md)拆分。搜索页已有的 [PostProcessor.syncC](billing/post_processor.dart) 接收容器，是旧绑定方式，新服务不照搬。

在调用边界验证成功、超时或拒绝、重复触发和资源释放。可参照[服务测试](../../test/services/exchange_rate_service_test.dart)与[Provider 测试](../../test/providers/currency_providers_test.dart)分别替换网络客户端和服务。涉及真实写入另跑[财务回归](../../tool/financial/README.md)。

[架构 CI](../../tool/architecture/README.md) 用 PATH 检查新文件的能力目录，用 R13 检查服务对页面、App 装配、Provider、Riverpod、总仓储和本地仓储实现的新增依赖。R06 另管 AI 与自动化的财务写入。超时、授权、原子性及通过旧依赖新增的调用要靠评审和行为测试验证。
