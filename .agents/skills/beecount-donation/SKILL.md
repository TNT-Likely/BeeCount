---
name: beecount-donation
description: 处理 donation_info.yml 捐赠登记 issue 的完整流程——核验截图、同步三处数据触点、开 PR;合并、致谢、关 issue 由维护者完成。
---

# BeeCount 捐赠登记处理

适用:标题以 `[Donation]` 开头、按 `.github/ISSUE_TEMPLATE/donation_info.yml` 提交的 issue(捐赠截图 + 头像 + 主页 + 可选显示名 + 同意勾选)。合规完整的登记不打 needs-info、不发机器人评论。

## 数据触点(同一 PR 同步更新,一处不漏)

| 文件 | 用途 | 改动 |
| --- | --- | --- |
| `README.md`「### 感谢支持者」 | 中文 README;**App 离线兜底会解析此区** | 插一行 `<table>`,与相邻行格式一致 |
| `README_EN.md` 同区 | 英文 README | 同样一行 |
| `docs/donate/supporters.json` | **App 社区页现役数据源**(`lib/services/github/github_community_service.dart`:优先拉 main 分支此文件,失败解析 README,再兜底随包副本) | `supporters[]` 插入 `{github, name, amountCny}`,并把顶部 `updatedAt` 改为当日(`version`/`tiers` 不动) |

排序一律金额降序、同额并列插入(按 ¥ 折算)。

注意:
- `assets/avatars/donors.json` 已废弃(无代码引用,2026-10 起被 supporters.json 取代),**不要更新、不要照抄旧流程**;删除另经维护者确认。
- 无 GitHub 信息的匿名捐赠者只进 README(本地 svg 头像,资产文件由维护者提供),不进 supporters.json(现有数据即此惯例)。
- README 支持者区格式被 App 解析依赖,改格式须同步 `github_community_service.dart` 解析逻辑。
- 数据变更可能影响 `test/github_community_test.dart` 的断言(该测试直接解析真实 supporters.json),提交前跑一遍并按需更新。

## 处理步骤

1. **核验**:下载 issue 内捐赠截图,核对金额、支付时间、收款方(应为维护者收款账号);有疑问先问维护者,不臆断。
2. **提取**:GitHub id(头像 `https://github.com/<id>.png`、主页)、显示名称(中文名需另给 `name` 用原名)、金额(¥,CNY)。
3. **同步**上表三处;JSON 用 `jq` / `python -m json.tool` 校验。
4. **开一个 PR**(一个捐赠一个 PR,含全部触点):标题按仓库惯例 `feat(community): 新增捐赠支持者 <显示名>(¥<金额>)`;正文按 PR 模板,关联 Issue 用**普通引用不用 Closes**(issue 由维护者手动关闭);自测注明渲染核对、JSON 校验与测试结果。
5. **收尾(维护者本人)**:review、合并、亲自致谢并关闭 issue;机器人不代发致谢。

## 红线

- 不用 Closes;不在 issue 上发机器人评论;不合并。
- 金额拿不准(多笔、外币、拆分)先问维护者。
