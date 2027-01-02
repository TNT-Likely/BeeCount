# 旧工具目录契约

`lib/utils/` 只保留已有调用。可以修复原功能、补测试、删除无用代码。新功能先找真正负责它的业务或已有组件，不新增工具文件、调用者或与旧文件无关的功能。不要把同一实现复制出去，或换个 `helpers/` 目录继续堆放。

## 需要复用时放哪里

| 要做的事 | 新代码的归属 | 如何处理现有代码 |
|---|---|---|
| 展示金额、处理界面选项 | 页内展示转换留在页面，跨页适配用 `pages/shared/`，通用控件用[展示包](../../docs/architecture/presentation-packages.md) | 需要显示金额时可直接用 [AmountText](../pages/shared/formatting/amount_text.dart)。新页面无需再导入 [format_money.dart](format_money.dart) |
| 决定平均值的分母、账期或金额规则 | [业务模块](../modules/README.md) 的 `domain/` | [analytics_average.dart](analytics_average.dart) 根据已发生的周期数计算平均值。迁移时保留[零值周期和空序列等测试](../../test/utils/analytics_average_test.dart) |
| 为编辑或复制交易准备数据，再打开编辑器 | 交互和导航在页面，复用的操作归用例，查询由 Provider 绑定仓储 | [transaction_edit_utils.dart](transaction_edit_utils.dart) 中的标签与共享引用读取交给仓储，页面负责跳转 |
| 录音、读文件、通知权限 | 外部能力归[服务](../services/README.md)，提示和取消留在调用入口 | [语音入口](voice_billing_helper.dart)按 P1-45 迁移。[通知接口](notification_util.dart)及平台实现按调用范围一起核对 |
| 一处使用的纯转换、解析或计算 | 先放在调用方文件内作为私有函数。确有多个消费者时，由共同业务、对应的服务或已有公共包维护 | 纯函数也可能定义业务规则。先看它决定的是显示格式、业务结果还是外部协议 |

## 渐进迁移

1. 查[操作清单](../../docs/architecture/p1-migrations.md)，找出要改的符号、原消费者和行为测试。只改样式或修复原算法时不要求搬完整个文件。
2. 先看有无现成公开入口。没有时按所需符号迁到负责它的位置，保留一份实现，切换相关调用者和测试。能转发到合法公开入口时可保留旧路径。若新方向会反向依赖页面、服务或存储，在同次变更迁完该符号的调用者，旧文件的其他功能照旧。
3. 清理无调用者的旧声明，运行 `dart tool/architecture/check.dart origin/main`。按职责验证结果、取消和失败行为。涉及财务写入时按[财务回归说明](../../tool/financial/README.md)验证。

[架构 CI](../../tool/architecture/README.md) 已用 PATH 阻止新增 Dart 文件。R14 检查新增的旧工具导入和转发，也限制旧工具继续依赖页面、状态、服务、数据、云端及已识别的 I/O。保留原文件、路径和导入范围的旧引用按基线比较。使用原有 import 多调用一次、在旧文件内追加独立逻辑，静态检查未必能发现。
