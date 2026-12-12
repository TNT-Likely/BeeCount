# 蜜蜂记账(BeeCount) &nbsp; [English](README_EN.md)

<div align="center">

![GitHub stars](https://img.shields.io/github/stars/TNT-Likely/BeeCount?style=social)
![License](https://img.shields.io/badge/license-Business%20Source%20License-orange.svg)
![Release](https://img.shields.io/github/v/release/TNT-Likely/BeeCount?label=latest&color=green)
![Downloads](https://img.shields.io/github/downloads/TNT-Likely/BeeCount/total?color=blue)
![Last commit](https://img.shields.io/github/last-commit/TNT-Likely/BeeCount)
![Flutter](https://img.shields.io/badge/Flutter-3.27%2B-02569B?logo=flutter)

**你的数据,你做主的开源记账应用**

支持 BeeCount Cloud 自建云端 / iCloud / Supabase / WebDAV / S3 五种同步方案

<br/>

<a href="https://apps.apple.com/app/id6754611670">
  <img src="https://img.shields.io/badge/App%20Store-000000?style=for-the-badge&logo=app-store&logoColor=white" alt="Download on App Store" height="64"/>
</a>
<a href="https://play.google.com/store/apps/details?id=com.tntlikely.beecount">
  <img src="https://img.shields.io/badge/Google%20Play-414141?style=for-the-badge&logo=google-play&logoColor=white" alt="Get it on Google Play" height="64"/>
</a>
<a href="https://github.com/TNT-Likely/BeeCount-Cloud">
  <img src="https://img.shields.io/badge/Web%20(Self--Hosted)-4A90E2?style=for-the-badge&logo=docker&logoColor=white" alt="Self-host Web" height="64"/>
</a>

<br/>
<br/>

[🌐 官网](https://count.beejz.com) · [📖 文档](https://count.beejz.com/docs/intro) · [Logo 设计共创](https://github.com/TNT-Likely/BeeCount/issues/608) · [💝 捐赠](#-捐赠支持) · [🤝 商务合作](mailto:sunxiaoyes@outlook.com?subject=BeeCount%20Business%20Inquiry) · [💬 Telegram](https://t.me/beecount) · [📦 APK](https://github.com/TNT-Likely/BeeCount/releases/latest) · [🚀 TestFlight](https://testflight.apple.com/join/Eaw2rWxa)

</div>

---

> 🤖 **新:[MCP](https://count.beejz.com/docs/mcp) 支持** — 搭配 [BeeCount Cloud](https://github.com/TNT-Likely/BeeCount-Cloud),用 LLM 直接管账本。

---

## ❤️ 赞助商

<table>
  <tr>
    <td width="240" align="center">
      <a href="https://www.aiyoyoo.com/register?aff=QEE6VZQ5X6BW"><img src="docs/sponsor/crazytoken/banner2-cn.png" width="220" alt="CrazyToken"/></a>
    </td>
    <td>
      <a href="https://www.aiyoyoo.com/register?aff=QEE6VZQ5X6BW"><b>CrazyToken</b></a> 提供 Claude、GPT、Gemini、Kimi、GLM、DeepSeek、Qwen、Grok 等主流模型 API，为 AI 对话记账、票据图片识别与收支信息整理提供模型支持。<br/>
      💰 <b>低至 0.05×</b>：最高省 99%，Token 级账单透明可查。<br/>
      ✨ <b>官方原生通道</b>：不掺水、不混模、不压缩长上下文，保持模型原生输出体验。<br/>
      ⚡ <b>稳定高速，高并发不限流</b>：让记账对话与票据识别响应更顺畅。<br/>
      🎁 <b>新用户注册赠送 $20</b>：通过<a href="https://www.aiyoyoo.com/register?aff=QEE6VZQ5X6BW">专属链接</a>注册即领体验额度，充值额外加赠；提供 <b>1 对 1 真人远程配置服务</b>，协助完成模型 API 接入。
    </td>
  </tr>
</table>

> 🤝 想在这里展示你的项目？[商务合作](mailto:sunxiaoyes@outlook.com?subject=BeeCount%20Business%20Inquiry)

---

## 💡 为什么选择蜜蜂记账

一款轻量、开源、隐私可控的**个人财务管理**和**支出追踪** App。

| 传统记账应用 | 蜜蜂记账 |
|---|---|
| ❌ 数据存第三方,无法审计 | ✅ **完全开源**,代码可审计 |
| ❌ 隐私可能被分析利用 | ✅ **离线优先** + 自建云端,开发者无法访问 |
| ❌ 服务商倒闭数据丢失 | ✅ **数据主权**,5 种同步方案任选 |
| ❌ 高级功能付费墙 | ✅ **完全免费**(包括 AI / OCR / 语音记账) |
| ❌ 广告 / 理财推荐 | ✅ **零广告 / 零追踪 / 零数据收集** |

> **平台支持**:🤖 Android 6.0+(GitHub APK)/Android 7.0+(Google Play) · 🍎 iOS 15.5+ · 🌐 Web(BeeCount Cloud 自带,见下文)
>
> ~~📱 HarmonyOS — [已停止更新](https://github.com/TNT-Likely/beecount-openharmony)~~

---

## 🌟 核心功能

<details>
<summary><b>🤖 AI 智能记账</b> — AI 对话 / OCR / 语音 / 截图自动识别</summary>

- **AI 小助手** — 自然语言对话记账,智能理解意图,基于智谱 GLM-4
- **OCR 拍照记账** — 双引擎(本地 TFLite + GLM 云端),识别支付宝/微信/云闪付截图
- **语音记账** — 按住说话,GLM 模型理解口语化表达("今天买菜花了 50 块")
- **截图自动记账** — Android 无障碍服务监听 / iOS 快捷指令双击背部触发

</details>

<details>
<summary><b>📝 基础记账</b> — 多账本 / 多账户 / 二级分类 / 预算 / 周期记账 / 标签 / 图表 / 导入导出</summary>

- **多账本** — 生活/工作/投资分开管理,每本独立币种
- **多账户** — 现金/银行卡/信用卡等独立账户,转账自动更新双方余额
- **二级分类** — 父子分类层级
- **预算管理** — 月度总预算 + 分类预算 + 超支提醒
- **周期记账** — 每日/每周/每月/每年自动记账,适合固定收支
- **标签系统** — 多标签 + 颜色标记,灵活筛选
- **图表分析** — 月度报表 / 分类排行 / 趋势分析 / 年度报告
- **数据导入导出** — CSV(支付宝/微信账单)+ YAML 配置导出

</details>

<details>
<summary><b>🎨 体验</b> — 暗黑模式 / 多语言 / 桌面小组件 / 主题装扮</summary>

- **暗黑模式** — 纯黑 + 主题色边框,OLED 友好
- **多语言** — 官方简中 / 繁中 / English,社区贡献韩语和俄语,本地化日期/数字格式
- **桌面小组件** — 8 类内容、14 种规格(收支速览/净资产/快速记账/预算/最近交易/仪表盘/消费节奏/记账连续蜂迹),暗黑/多语言/主题色全跟随,[全家福预览](#桌面小组件)
- **主题装扮** — 多主题色

</details>

---

## 📸 截图预览

v4 真实 App 界面与操作演示，使用独立模拟器和合成示例数据。这里维护一套通用素材，不按平台重复展示。

### 操作演示

手动记账、图片识别与 AI 对话，选择顺手的记录方式。以下为真实 App 操作录屏，图片识别与 AI 对话调用实际模型。

<div align="center">
  <img src="demo/videos/v4/zh/light/01-add-transaction.gif" alt="随手记一笔" width="200" />
  <img src="demo/videos/v4/zh/light/03-ai-photo-recognition.gif" alt="图片识别记账" width="200" />
  <img src="demo/videos/v4/zh/light/02-ai-chat.gif" alt="和 AI 聊聊账本" width="200" />
</div>

<details>
<summary>更多操作与暗黑模式</summary>

<div align="center">
  <img src="demo/videos/v4/zh/light/04-data-analysis.gif" alt="看懂收支变化" width="200" />
  <img src="demo/videos/v4/zh/light/05-copy-transaction.gif" alt="复制交易" width="200" />
  <img src="demo/videos/v4/zh/light/06-import-ledger.gif" alt="导入账单" width="200" />
</div>

<div align="center">
  <img src="demo/videos/v4/zh/dark/01-add-transaction.gif" alt="随手记一笔" width="200" />
  <img src="demo/videos/v4/zh/dark/03-ai-photo-recognition.gif" alt="图片识别记账" width="200" />
  <img src="demo/videos/v4/zh/dark/02-ai-chat.gif" alt="和 AI 聊聊账本" width="200" />
</div>

<div align="center">
  <img src="demo/videos/v4/zh/dark/04-data-analysis.gif" alt="看懂收支变化" width="200" />
  <img src="demo/videos/v4/zh/dark/05-copy-transaction.gif" alt="复制交易" width="200" />
  <img src="demo/videos/v4/zh/dark/06-import-ledger.gif" alt="导入账单" width="200" />
</div>


**iOS 快捷指令**：手动运行快捷指令，截屏后在后台识别并入账。

<div align="center">
  <img src="demo/videos/v4/zh/light/07-ios-shortcut.gif" alt="iOS 快捷指令自动记账，手动触发演示" width="240" />
</div>

</details>

### 界面预览

收支、记账、洞察、预算、资产与多账本，串起日常记账的完整路径。

<div align="center">
  <img src="preview/v4/zh/light/01-home.png" alt="明细" width="200" />
  <img src="preview/v4/zh/light/05-transaction.png" alt="记一笔" width="200" />
  <img src="preview/v4/zh/light/02-analytics.png" alt="洞察" width="200" />
</div>

<div align="center">
  <img src="preview/v4/zh/light/06-budgets.png" alt="预算" width="200" />
  <img src="preview/v4/zh/light/03-accounts.png" alt="资产" width="200" />
  <img src="preview/v4/zh/light/04-ledgers.png" alt="多账本" width="200" />
</div>

<details>
<summary>更多页面与暗黑模式</summary>

<div align="center">
  <img src="preview/v4/zh/light/08-tags.png" alt="彩色标签" width="200" />
  <img src="preview/v4/zh/light/10-categories.png" alt="分类管理" width="200" />
  <img src="preview/v4/zh/light/11-personalization.png" alt="主题配色" width="200" />
</div>

<div align="center">
  <img src="preview/v4/zh/light/12-search.png" alt="搜索" width="200" />
  <img src="preview/v4/zh/light/09-cloud.png" alt="云服务" width="200" />
  <img src="preview/v4/zh/light/07-mine.png" alt="我的" width="200" />
</div>

<div align="center">
  <img src="preview/v4/zh/dark/01-home.png" alt="明细" width="200" />
  <img src="preview/v4/zh/dark/05-transaction.png" alt="记一笔" width="200" />
  <img src="preview/v4/zh/dark/02-analytics.png" alt="洞察" width="200" />
</div>

<div align="center">
  <img src="preview/v4/zh/dark/06-budgets.png" alt="预算" width="200" />
  <img src="preview/v4/zh/dark/03-accounts.png" alt="资产" width="200" />
  <img src="preview/v4/zh/dark/04-ledgers.png" alt="多账本" width="200" />
</div>

</details>

### 桌面小组件

8 类内容、14 种规格,不打开 App 也能看账、一点直达记账:

<details>
<summary>查看桌面小组件全家福(8 类、14 规格)</summary>

<div align="center">
  <img src="demo/widgets/widgets-showcase-zh.png" alt="桌面小组件全家福:收支速览 / 净资产 / 快速记账 / 预算进度 / 最近交易 / 综合仪表盘 / 消费节奏 / 记账连续蜂迹" width="820" />
</div>

</details>

---

## ☁️ 云同步方案

蜜蜂记账提供 5 种同步方案,所有方案数据完全由你掌控,**详细配置教程见 [docs/cloud-setup.md](docs/cloud-setup.md)**。

| 方案 | 适用场景 | 特点 |
|---|---|---|
| **BeeCount Cloud** | 多端实时协同 + 自托管 + 多人共账 | Docker 一键、秒同步、自带 Web 端、多用户、**共享账本** |
| **iCloud** | iOS 单平台用户 | 零配置、原生集成 |
| **Supabase** | 无 NAS 的跨平台用户 | 免费额度充足、配置简单 |
| **WebDAV** | NAS 用户 | 数据本地化、群晖/绿联云/Nextcloud |
| **S3 协议** | 灵活云存储 | Cloudflare R2 / AWS S3 / MinIO,免费额度大 |

> 🔐 **为什么自建?** 隐私第一、成本可控、数据安全、开源可审计。所有同步代码开源。

---

## 🆕 BeeCount Cloud 自建云

> **多端实时秒级同步 + Web 管理端 + 多用户独立 + AES-256 加密备份** — 推荐有 NAS / VPS / Docker 环境的用户。

### 核心能力

- 📱 **多设备实时协同** — 手机 A 改一笔,手机 B 和 Web 几秒内看到(WebSocket 推送)
- 🌐 **自带 Web 管理端** — 一个 Docker 镜像 = server + web,浏览器直接打开服务器地址即用
- 👥 **多用户独立** — 一个服务器多人注册,数据互相隔离
- 🤝 **共享账本** — Owner 一键生成邀请码,家人 / 团队加入同一本,Owner / Editor 双角色,实时同步 + 每笔交易标记"谁记的 / 谁编辑的" + 成员收支统计(三端等价)
- 🔐 **AES-256 加密备份** — 多远端 fan-out(R2 / S3 / WebDAV / B2),备份用 AES zip 加密,丢失服务也能用标准解压工具自助恢复

### 部署 + 完整文档

完整 Docker Compose 部署教程、备份系统、PWA、运维细节都在 Cloud 仓库:

**[👉 BeeCount-Cloud 仓库 — 一键 Docker 部署 + 完整文档](https://github.com/TNT-Likely/BeeCount-Cloud)**

### Web 管理端预览

<div align="center">
  <img src="preview/web/zh-01-home.png" alt="Web 首页完整页面" width="800" />
  <br/>
  <sub>💰 首页：收支、资产构成、分类热力、趋势与排行榜完整展示（浅色模式）</sub>
</div>

<details>
<summary>更多 Web 截图</summary>

<div align="center">
  <img src="preview/web/zh-02-transactions.png" alt="Web 交易列表与完整分页" width="800" />
  <br/>
  <sub>📒 交易列表:关键字 / 分类 / 账户 / 日期 / 标签多维筛选</sub>
</div>

<br/>

<div align="center">
  <img src="preview/web/zh-05-assets.png" alt="Web 资产管理完整页面" width="800" />
  <br/>
  <sub>💳 账户余额、资产构成与负债总览</sub>
</div>

<div align="center">
  <img src="preview/web/zh-04-attachments.png" alt="Web 小票原图、关联流水与预览工具" width="800" />
  <br/>
  <sub>🧾 完整小票预览、关联流水、缩放与原件下载</sub>
</div>

<div align="center">
  <img src="preview/web/zh-03-devices.png" alt="Web 设备与会话管理" width="800" />
</div>

<div align="center">
  <img src="preview/web/zh-01-home-dark.png" alt="Web 首页完整页面（暗黑模式）" width="800" />
</div>

</details>

---

## 🛠️ 开发指南

<details>
<summary>技术栈 + 快速开始</summary>

### 技术栈

- **Flutter 3.27+** · 跨平台 UI 框架
- **Riverpod** · 状态管理
- **Drift (SQLite)** · 本地数据库 ORM
- **Supabase / 自建 BeeCount Cloud / WebDAV / S3** · 云端同步多方案

### 快速开始

```bash
# 安装依赖
flutter pub get

# 代码生成
dart run build_runner build --delete-conflicting-outputs

# 运行应用
flutter run --flavor dev

# 构建发布
flutter build apk --flavor prod --release
```

更多开发规范见 [docs/contributing/CONTRIBUTING_ZH.md](docs/contributing/CONTRIBUTING_ZH.md)。

</details>

---

## 🤝 参与贡献

<details>
<summary>欢迎所有形式的贡献</summary>

BeeCount 4.0 已正式上线。无论你是日常用户、开发者、设计师还是译者，都欢迎参与，让蜜蜂记账变得更好。

- 🐛 **问题反馈**：发现 Bug？请先搜索已有 [Issues](https://github.com/TNT-Likely/BeeCount/issues)，再[提交问题](https://github.com/TNT-Likely/BeeCount/issues/new)，尽量附上版本、设备信息和复现步骤。
- 💡 **功能建议**：欢迎在 [Discussions · Ideas](https://github.com/TNT-Likely/BeeCount/discussions/new?category=ideas) 交流使用场景与想法；较大的改动建议先讨论，再开始实现。
- 💻 **代码贡献**：从 [BeeCount 仓库](https://github.com/TNT-Likely/BeeCount) Fork，创建独立分支，完成修改与测试后提交 Pull Request。
- 🌍 **翻译与文档**：欢迎补充语言、完善使用文档和开发说明。
- 🎨 **设计与体验**：欢迎参与 UI/UX、组件和整体视觉体验改进；设计资源与交互原型见 [BeeCount-Design](https://github.com/TNT-Likely/BeeCount-Design)，也可以直接查看 [Figma 设计源文件](https://www.figma.com/design/s7bi4zexefEZkHf6TlHiWX/BeeCount)。同时欢迎参与 [Logo 社区共创](https://github.com/TNT-Likely/BeeCount/issues/608)，详见[设计需求与投稿规范](https://github.com/TNT-Likely/BeeCount/blob/main/docs/branding/LOGO_DESIGN_CHALLENGE.md)。

**提交 PR 前请留意：**
- 一个 PR 尽量聚焦一个问题或一项改进，并说明修改动机与影响范围。
- 根据改动补充测试；涉及界面变化时，尽量附上截图或录屏。
- 不要提交真实账单、个人财务数据、密钥、令牌或其他隐私信息。
- 提交信息与 PR 标题遵循约定式提交规范，使用中文描述。

**快速开始**：Fork → 创建 `feature/*` 或 `fix/*` 分支 → 开发与测试 → 提交 → 创建 PR。

详细流程、开发环境、代码规范和 PR 模板请查看[贡献指南](docs/contributing/CONTRIBUTING_ZH.md)。


</details>

## 💬 常见问题

<details>
<summary>查看常见问题解答</summary>

**Q: 不配置云服务能正常使用吗?**
A: 完全可以!应用默认本地存储,所有功能都能正常使用。可随时导出 CSV 备份。

**Q: 应该选哪个云方案?**
A:
- iOS 单设备 → **iCloud**(零配置)
- 跨平台 + 多端实时协同 → **BeeCount Cloud**(自托管,推荐)
- 跨平台无 NAS → **Supabase / S3**
- 有 NAS → **WebDAV**

**Q: 如何确保数据安全?**
A: 使用自己的服务器 / Storage / Bucket,WebDAV 和 S3 建议 HTTPS 加密传输。BeeCount Cloud 备份默认 AES-256 加密。

更多详情见 [docs/cloud-setup.md](docs/cloud-setup.md) 或 [Issues](https://github.com/TNT-Likely/BeeCount/issues)。

</details>

---

## 💝 捐赠支持

BeeCount 和 BeeCount Cloud 由同一作者维护。如果这些项目对你有帮助，欢迎请作者喝杯咖啡 ☕，支持持续开发。

### 捐赠方式

[![PayPal](https://img.shields.io/badge/PayPal-Donate-0070BA?logo=paypal&logoColor=white&style=for-the-badge)](https://paypal.me/sunxiaoyes)
[![Ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/sunxiao)

<details><summary>支付宝 / 微信二维码</summary>

| 支付宝 | 微信支付 |
|:---:|:---:|
| <img src="docs/donate/alipay.png" width="160" alt="支付宝"/> | <img src="docs/donate/wechat.png" width="160" alt="微信支付"/> |

</details>

<details>
<summary>USDT</summary>

**币安 Pay**（币安 App 内扫码转账）：

<img src="docs/donate/binance.png" width="220" alt="币安 Pay 收款码"/>

**链上 USDT（TRC20）**——任意 TRON 钱包扫码：

地址：`TKBV69B2AoU67p3vDhnJUbMJtZ1DxuUF5C`

<img src="docs/donate/trc20.png" width="220" alt="USDT TRC20 地址二维码"/>

</details>

### 感谢支持者

<div>
  <table align="left"><tr><td align="center"><img src="assets/avatars/rui.svg" width="44" height="44" alt="*睿" /><br/>¥720</td></tr></table>
  <table align="left"><tr><td align="center"><a href="https://github.com/fishdivinity"><img src="assets/avatars/fishdivinity.png" width="44" height="44" alt="fishdivinity" /></a><br/>¥150</td></tr></table>
  <table align="left"><tr><td align="center"><a href="https://github.com/ttxinn"><img src="https://github.com/ttxinn.png" width="44" height="44" alt="Nwalker" /></a><br/>¥100</td></tr></table>
  <table align="left"><tr><td align="center"><a href="https://github.com/HowcanoeWang"><img src="https://github.com/HowcanoeWang.png" width="44" height="44" alt="浩瀚猫" /></a><br/>¥98</td></tr></table>
  <table align="left"><tr><td align="center"><a href="https://github.com/542474846"><img src="https://github.com/542474846.png" width="44" height="44" alt="542474846" /></a><br/>¥66</td></tr></table>
  <table align="left"><tr><td align="center"><a href="https://github.com/shd1ve"><img src="https://github.com/shd1ve.png" width="44" height="44" alt="wyhhhh" /></a><br/>¥66</td></tr></table>
  <table align="left"><tr><td align="center"><img src="assets/avatars/wen.svg" width="44" height="44" alt="*文" /><br/>¥50</td></tr></table>
  <table align="left"><tr><td align="center"><a href="https://github.com/JOHN-2025"><img src="https://github.com/JOHN-2025.png" width="44" height="44" alt="JOHN-2025" /></a><br/>¥30</td></tr></table>
  <table align="left"><tr><td align="center"><a href="https://github.com/idedele"><img src="https://github.com/idedele.png" width="44" height="44" alt="刘源" /></a><br/>¥28.88</td></tr></table>
  <table align="left"><tr><td align="center"><img src="assets/avatars/shao.svg" width="44" height="44" alt="*邵" /><br/>¥15</td></tr></table>
  <table align="left"><tr><td align="center"><img src="assets/avatars/te.svg" width="44" height="44" alt="*特" /><br/>¥15</td></tr></table>
  <table align="left"><tr><td align="center"><img src="assets/avatars/qiao.svg" width="44" height="44" alt="*桥" /><br/>¥12</td></tr></table>
  <table align="left"><tr><td align="center"><a href="https://github.com/birdnofoots"><img src="https://github.com/birdnofoots.png" width="44" height="44" alt="birdnofoots" /></a><br/>¥10</td></tr></table>
  <table align="left"><tr><td align="center"><a href="https://github.com/charieswang72-pro"><img src="https://github.com/charieswang72-pro.png" width="44" height="44" alt="Charies" /></a><br/>¥10</td></tr></table>
  <table align="left"><tr><td align="center"><a href="https://github.com/SeanHuang413"><img src="https://github.com/SeanHuang413.png" width="44" height="44" alt="春风亭" /></a><br/>¥9.99</td></tr></table>
  <table align="left"><tr><td align="center"><img src="assets/avatars/ge.svg" width="44" height="44" alt="*哥" /><br/>¥6</td></tr></table>
  <table align="left"><tr><td align="center"><a href="https://github.com/zifengfanzhuo"><img src="https://github.com/zifengfanzhuo.png" width="44" height="44" alt="紫风" /></a><br/>¥5</td></tr></table>
  <br clear="all"/>
</div>

> 💡 已捐赠?[提交信息](https://github.com/TNT-Likely/BeeCount/issues/new?template=donation_info.yml) 展示在支持者列表中。

---

## 🤝 商务合作

欢迎商业授权、部署协助、定制开发与合作咨询。请邮件联系，并简要说明你的需求与使用场景。

**[📧 sunxiaoyes@outlook.com](mailto:sunxiaoyes@outlook.com?subject=BeeCount%20Business%20Inquiry)**

---

## 📄 开源协议

本项目采用 **商业源代码许可证(Business Source License,BSL)**。

| 用途 | 许可 |
|---|---|
| ✅ **个人使用 / 学习研究 / 开源贡献** | 完全免费 |
| ❌ **商业使用** | 需要付费授权 |

<details>
<summary>什么算商业使用</summary>

- 将本软件作为商业产品或服务提供给客户
- 在盈利性组织中使用本软件
- 基于本软件开发商业产品
- 提供基于本软件的付费云服务

商业授权价格与购买流程见 [COMMERCIAL_LICENSE.md](COMMERCIAL_LICENSE.md)，或邮件联系 **sunxiaoyes@outlook.com**。详见 [LICENSE](LICENSE)。

</details>

---
---

> [!Important]
> 
> ## 耻辱列表🖕


> [!CAUTION]
> 如果你有倒卖狗的`联系方式`或者`UID`，欢迎你通过群组或者社区联系我们
>
> 你的每一次反馈都将为开源社区做出杰出而又伟大的贡献
>
> ~~相反下面的狗屎，会让项目变得沮丧~~ 



|                 咸鱼昵称（可能会改名）                 |                  天地无级，万里追踪                   | 直达链接（可能会失效/当时没记录）                            |                                               证据，不会消失 |
| :----------------------------------------------------: | :---------------------------------------------------: | ------------------------------------------------------------ | -----------------------------------------------------------: |
|                        著名弹涂鱼                        |   【闲鱼】https://m.tb.cn/h.77Dv2SU?tk=Zkh9UYmpObs HU108   | 拒不下架                                                       | |



## 📦 相关项目

| 项目 | 说明 |
|---|---|
| [BeeCount-Cloud](https://github.com/TNT-Likely/BeeCount-Cloud) | 自建云同步服务端 + Web 管理端(FastAPI + React) |
| [BeeCount-Website](https://github.com/TNT-Likely/BeeCount-Website) | 官网 / 文档仓库 |
| [BeeCount-Design](https://github.com/TNT-Likely/BeeCount-Design) | 4.0 设计源：页面设计、可交互 HTML 原型、组件规范与评审看板；[Figma 设计源文件](https://www.figma.com/design/s7bi4zexefEZkHf6TlHiWX/BeeCount) |
| [beecount-openharmony](https://github.com/TNT-Likely/beecount-openharmony) | 鸿蒙版本(已停止更新) |
| [honeycomb](https://github.com/TNT-Likely/honeycomb) | Claude Code 开发脚手架插件市场(本项目开发用的 skills/agents 集合) |

---

## 🙏 致谢

感谢 [果核剥壳 - 互联网的净土](https://www.ghxi.com/)、[星之墨辰](https://mp.weixin.qq.com/s/HieVbKzpdUvnoaCa_9xjkA) 对本项目的宣传。

感谢所有为蜜蜂记账项目贡献代码、提出建议和反馈问题的朋友们!

如有问题或建议,欢迎在 [Issues](https://github.com/TNT-Likely/BeeCount/issues) 中提出,或在 [Discussions](https://github.com/TNT-Likely/BeeCount/discussions) 中参与讨论。

**蜜蜂记账 🐝 — 让记账变得简单而安全**
