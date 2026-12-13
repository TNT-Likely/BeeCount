---
name: beecount-ui-design
description: 为 BeeCount 新页面、布局重组、入口移动及重要交互变化先制作可操作的 HTML 设计稿。也支持独立出稿或修改已有稿。
---

# BeeCount HTML 设计

1. 从当前任务的目标 checkout 读取对应页面、路由和已有组件。App 参考 `lib/styles/tokens.dart`、`lib/dev/component_gallery` 和真实页面。Cloud / Website 使用各自的主题与组件。记录实际基线 SHA、真实页面截图和变更范围。
2. 把主要入口、操作路径和关键状态做成独立 HTML，使用合成数据及现有 UI 术语。按改动需要呈现小屏、深色、加载、完成和错误状态。对照真实页面核对主题色、文字层级、行高、间距、圆角、图标、按钮与选中态。保留原有布局和组件外观，标出有意改变的细节。
3. 将 HTML 放在项目的忽略目录中，例如 `.docs/design/<feature>.html`。通过 T3 的 HTML 预览和渲染交付，或在其他客户端交付可打开的本地文件。并排给出对应的基线画面和设计稿，附上实现验收点。
4. 等用户确认所交付的设计版本后再实现涉及的界面。用 `pr_lifecycle.py approve-design` 保存确认回复的引用和对应稿件 SHA256，再运行 `check-design`。已有确认设计时登记给定稿，用户明确跳过审稿时用 `approve-design --waive` 记录回复。涉及布局或关键交互的改稿再次交付确认。实现和 QA 引用同一稿和基线。
