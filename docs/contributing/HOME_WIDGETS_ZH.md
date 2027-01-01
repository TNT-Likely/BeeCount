# 桌面小组件开发规范

本文约定 BeeCount 新增和维护 iOS WidgetKit、Android App Widget 时必须遵循的结构、预览、测试与验收流程。目标是让两端展示一致，并避免“单测通过但桌面空白”“添加页没有预览”等回归。

## 1. 架构与数据流

BeeCount 的桌面小组件采用统一图片方案：

1. App 在启动完成、切换账本及外观偏好变化时预热全部 14 种规格。记账、恢复前台时优先更新已安装的组件。每批共用一份账本查询结果。
2. `WidgetManager` 按 App 的语言和明暗偏好生成 PNG。跟随系统时支持英文、简中、繁中、韩语、俄语和两种明暗外观；指定语言或明暗时只补需要的组合。账本数据、配色和卡片版式版本相同的已有图片会复用。独立修改版式时，在 `widget_render_content.dart` 递增版式版本，以便已放置的组件在首次同步时换图。
3. 每种规格在共享存储用 `<imageKey>.appearance.v1` 保存偏好、语言和明暗对应的文件路径，以及同一批数据的后备图。新数据写到另一组文件再发布清单，旧 `imageKey`（含 `widgetImage`）继续指向当前后备图。
4. WidgetKit 根据 SwiftUI 的 `locale` 和 `colorScheme` 选图。Android 在系统语言广播后更新 RemoteViews：固定主题时仅展示主位图视图；跟随系统主题时，Android 12 起由桌面在应用或重用 RemoteViews 时按当前主题切换两张位图的可见性，早期版本通过夜间资源在桌面重新加载布局时选图。系统切换无需启动 Flutter。添加页使用内置示例。
5. 验收时同时检查生成的 PNG 和已放置的桌面组件。将 App 语言和主题设为跟随系统，准备真实数据后退出 App，分别切换系统语言与明暗，核对桌面文案、金额和图片哈希。固定 App 偏好后再重复切换，验证固定项优先。

## 2. 新增组件的必改清单

### Flutter

- 在 `lib/widget/widget_spec.dart` 登记类型、尺寸、图片 key、iOS kind 和 Android provider。
- 在 `lib/widget/widget_data_service.dart` 增加可复用的数据模型与查询；一次更新批次内应复用查询结果。
- 在 `lib/widget/views/` 创建纯展示 View，不直接访问数据库、Provider、网络或插件。
- 在 `lib/widget/widget_render_content.dart` 登记绘制所需的数据和指纹，在 `widget_card_builder.dart` 接入真实 View。桌面、App 组件库和两端添加页都使用这个构造入口。
- 补齐 ARB 文案，并通过项目现有本地化生成流程更新生成文件。
- 在 `lib/pages/settings/widgets/bindings/maintenance_widgets.dart`（挂载于 `lib/pages/settings/widget_management_page.dart`）补充组件分组、规格、点击热区与网格说明。

### iOS

- 在 `ios/BeeCountWidget/` 添加或扩展 `Widget`、`TimelineProvider` 和 EntryView。
- 在 `BeeCountWidgetBundle.swift` 注册新 kind。
- `placeholder` 和 `context.isPreview` 的 snapshot 必须使用 `WidgetPreviewAssets` 中的 bundle 静态图片；不要依赖 App Group 运行时图片。
- 在 `WidgetPreviewAssets.swift` 登记 image key 到预览资源名的映射。
- 确认 URL Scheme、App Group、supportedFamilies 和 Flutter spec 完全一致。

### Android

- 添加 `AppWidgetProvider`、Manifest receiver、RemoteViews layout 和 `appwidget-provider` XML。
- XML 必须声明 `initialLayout`、`previewImage`、`resizeMode`、`widgetCategory`、`description` 和正确的最小尺寸。
- 最小高度统一引用 `@dimen/widget_{small,medium,large}_min_height`（手机 110/110/250dp，`sw600dp` 平板保留 155/169/382dp）；小号与中号不声明 `targetCell` 以兼容 5 列桌面，大号通过 `@integer/widget_large_target_cell_{width,height}` 声明手机 4×4、平板回退 dp。
- 添加页预览提供简中、繁中和英文资源，各有亮色和暗色两套。
- Provider 读取的共享存储 key 必须与 `WidgetSpec.imageKey` 完全一致。

## 3. 离屏渲染约束

`HomeWidget.renderFlutterWidget` 使用独立的渲染树，结构近似：

```text
RenderView
└── Directionality
    └── Column(mainAxisAlignment: center)
        └── 业务 View
```

它和 App 页面中的常规布局不同，必须遵守以下规则：

- View 根节点必须有明确的 `width` 和 `height`。
- `CustomPaint` 没有 child 时必须用 `SizedBox.expand`、明确 `size` 或等价方式同时约束宽高。
- 无 child 的 `DecoratedBox`、`ColoredBox` 等必须拿到宽高约束；放在 `Row` 中时通常需要 `crossAxisAlignment: CrossAxisAlignment.stretch` 或 `SizedBox.expand`。
- 不要使用依赖 `View.of(context)` 的 `Scrollable`；内容溢出使用 `WidgetOverflowClip` 等离屏安全方案。
- 不依赖动画下一帧、异步加载、网络图片或平台通道完成首帧绘制。
- 文字之外的画布、图表、进度条必须有尺寸断言，不能只断言 Widget 或文案存在。

## 4. 添加页预览图

预览图必须由真实 View 和示例数据生成，禁止单独手绘一套容易漂移的 UI。

在 `lib/widget/widget_preview.dart` 补充固定样例，在 `test/widget/widget_preview_generator_test.dart` 登记与 Android drawable 和 iOS `WidgetPreviewAssets` 对应的资源名。生成器按简中、繁中、英文和深浅色渲染全部公开尺寸。中号收支速览在 iOS 使用 364×169 的画布，在 Android 使用 364×182 的画布。

在 macOS 运行：

```bash
GEN_WIDGET_PREVIEWS=1 flutter test \
  test/widget/widget_preview_generator_test.dart
```

生成器会写入 Android 对应语言和夜间限定的 drawable 目录，以及 `ios/BeeCountWidget/Previews/`。目前每个平台各有 84 张预览图。提交前应人工打开新 PNG，确认文字、图形、圆角和尺寸完整。

如果小组件外观或规格有变化，同步刷新 README 中英全家福拼图：

```bash
swift demo/widgets/generate_showcase.swift
```

该脚本会直接排版 `ios/BeeCountWidget/Previews/` 中的最新 PNG，更新 `demo/widgets/widgets-showcase-zh.png` 与 `demo/widgets/widgets-showcase-en.png`（由 `README.md` 与 `README_EN.md` 引用）。

## 5. 自动化测试

每个新 View 至少覆盖：

- 有数据和空数据。
- 亮色和暗色。
- 支持的每个尺寸。
- 文案不会抛出布局异常。
- 使用与 `renderFlutterWidget` 相同的 `Directionality > Column(center)` harness，断言所有关键 `RenderBox` 宽高大于 0。

建议命令：

```bash
flutter test test/widget --no-pub
flutter analyze <本次改动的 Dart 文件>
flutter build ios --simulator --debug --no-pub
flutter build apk --debug --flavor dev --target-platform android-arm64 --no-pub
```

## 6. 模拟器/真机验收

iOS 和 Android 必须分别完成：

1. 打开系统小组件添加页，确认名称、描述和静态预览正确。
2. 把所有新增尺寸添加到桌面。
3. 打开 BeeCount 触发重新渲染，再回桌面确认内容刷新。
4. 分别检查有数据、空数据、亮色、暗色以及简中、繁中、英文。
5. 检查标题、核心图形、数字、底部文案和圆角，无空白、裁切、红屏或拉伸。
6. 点击组件，确认深链进入预期页面。
7. 修改一笔交易后确认组件能再次刷新，而不是只显示安装时快照。

PR 描述应附两端添加页预览和桌面实际展示截图。任何一端缺少预览、核心内容为空或依赖手动重装才能刷新，都不满足合并条件。

## 7. 提交前自检

- [ ] Flutter spec、iOS kind、Android provider、图片 key 一致。
- [ ] 两端原生入口均已注册。
- [ ] 简中、繁中和英文的深浅色预览图已生成并纳入资源；若外观或规格有变化，已通过 `swift demo/widgets/generate_showcase.swift` 同步更新 README 展示图。
- [ ] iOS preview 使用 bundle 资产，不读取 App Group。
- [ ] Android XML 配置了 `previewImage`。
- [ ] 离屏 harness 中所有关键绘制区域宽高大于 0。
- [ ] Widget 单测、iOS 构建、Android 构建通过。
- [ ] 两端桌面已实际添加并验证刷新与深链。
