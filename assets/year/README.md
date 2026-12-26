# 年度账单播放器

当前固定到 [BeeCount-Year v0.1.0](https://github.com/TNT-Likely/BeeCount-Year/tree/74824e5ef5058bc050323e1f35c2d0b2b91273f9)。从该仓执行 python3 bundle.py 后，只复制 dist/player.html，按 SHA256SUMS 更新 annual_story_test.dart。不要放入个人报告或演示文件。

Flutter 只把这一份模板加入资源清单。它使用内置图片、配乐和脚本，脚本由 CSP 哈希锁定。宿主按当前账本和所选年份读取本地 SQLite，在内存中替换固定来源、年份和 Base64 编码的汇总。系统 WebView 不需要线上地址、登录令牌或外部数据访问权限。播放器使用当前界面语言，其他语言回退英文。
