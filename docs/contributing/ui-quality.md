# UI 改动完成标准

组件、入口接通、提交数量与局部测试通过不等于整页完成。整页迁移应满足以下条件：

1. 对照原页字段、入口、默认值、权限、平台分支和错误/空态，不能因改设计静默丢功能；未决定的产品问题保留原行为并记录。
2. 基础与业务布局使用独立组件包，App 保留真实数据、资金口径、身份、权限、平台服务与生命周期；同一组件同步 Flutter 目录、HTML 设计源和覆盖契约。
3. 验证窄屏、长短屏、明暗、字体放大、长文、多标签、外币、缺率与自定义图像。普通交易行优先两行，复杂最多三行，完整字段仍可访问。
4. 运行改动所需单元/Widget 检查。使用同一个有归属的隔离环境完成真实读取、写入、取消、返回与正常重启；清楚区分本轮原生动作、历史证据和未执行项。
5. 更新 App 前备份当前数据库、偏好与附件；核验实际 APK 包名、Provider和签名。禁止将 Flutter integration test 指向用户安装包，禁止卸载/清空来解决验收失败。
6. 报告固定源码、产物、实际数据规模和独立证据。原始日志、真实库、签名、密钥和备份只保存在 `.docs` 或私有 run；公开发布说明只描述已交付行为和用户应知限制。

设计资源在 [独立设计仓](https://github.com/TNT-Likely/BeeCount-Design)，App 只保留构建与回归所需最小契约。临时进度和迁移问答在本机 `.docs/development`，长期产品行为与技术兼容约定应整理到 `docs/decisions` 和 `docs/architecture`。


## App 业务界面必须使用 Bee 组件

适用于 `lib/` 中产品代码以及 `packages/beecount_business_ui/lib/`。页面负责数据、草稿、权限和路由结果。界面的外观和交互由 Bee 组件提供。基于 [机器可读契约](../../tool/design/contracts/app-ui.json) 选型，缺少能力时在 `beecount_ui` 内完善通用组件，保留原有语义与交互测试。业务代码禁止直接使用默认 Material、Cupertino 控件，也禁止用自绘或一层转发绕过规范。

| 场景 | 约定 |
| --- | --- |
| 返回、更多、排序 | 用 `BeePageHeader.showBack` 或 `onBack`、`BeeIconButton`。提供本地化操作名、足够的点击区域、当前选择和禁用状态。 |
| 菜单与弹层 | 操作用 `showBeeSheet` 和 `BeeMenuRow`，需锚定时用 `showBeeContextMenu`。确认用 `showBeeConfirm` 或 `AppDialog`。自带 `BeeSheet` 或 `BeeDialog` 的有状态选择器使用对应的 `showBeeSheetRoute` 或 `showBeeDialogRoute`，避免嵌套两层容器。 |
| 输入、选择和操作 | 用 `BeeField`、`BeeSelectField`、`BeeChoiceChip`、`BeeTag`、`BeeButton` 等。选择字段从底部打开面板，高亮当前值，取消保留原值。行内复合操作使用 `BeeInlineAction`。编辑和预览只改草稿，关闭或返回不能隐式提交，破坏性操作须确认。 |
| 反馈 | 用 `BeeSkeleton`、`BeeProgress`、`BeeSpinner`、`BeeStatus` 和 `showBeeToast`。需要撤销时用 `showBeeUndo`。已有本地数据时保持可见，避免刷新闪屏。 |

底层组件内部可以使用 Flutter 原语。布局、文本、语义、焦点及系统权限等平台能力可以保留。业务层统一使用主题和设计令牌，检查长名称、窄屏和大字下的换行、触控区域、滚动、明暗对比及读屏提示。涉及页面布局变更先确认设计稿。

[业务控件检查](../../tool/design/README.md) 与设计覆盖检查一起执行，直接调用必须为零。语法检查无法评估实际交互，仍需核对页面状态、点击范围和视觉证据。

## 皮肤发布开关

Beta.4 的已发布包暂停皮肤；后续源码在页面材质方案通过验收后恢复皮肤，`headerSkinsEnabledProvider` 默认启用。需要紧急暂停时使用 `--dart-define=BEECOUNT_SKINS_ENABLED=false`。

页面、Header、首卡、底栏装饰和配色绑定读取 `effectiveHeaderSkinProvider`；选择入口及直接旧路由受同一开关保护。原始 `headerSkinProvider` 只负责保留和同步用户偏好，不能用将其重置为 `none` 的方式关闭功能。页面装饰统一放在 PageLayout 背景，基础包 `BeePageMaterial` 提供 40% 卡片材质，弹窗使用不透明 `overlay`；不再按文字矩形裁切图案，也不为图案增加顶部占位。新版与历史 Beta.4 视觉失败必须分别记录。
