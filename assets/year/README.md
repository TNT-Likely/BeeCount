# 年度账单播放器

当前固定到 [BeeCount-Year f901678](https://github.com/TNT-Likely/BeeCount-Year/tree/f901678f3c0d837bfba16d08038b706628fcfebd)。从该仓执行 python3 bundle.py 后，复制 dist/player.html，按 SHA256SUMS 更新 annual_story_test.dart。不要放入个人报告或演示文件。

Flutter 将播放器模板和跨年邀请封面 orbit.jpg 加入资源清单。模板使用内置图片、配乐和脚本，脚本由 CSP 哈希锁定。宿主按当前账本和所选年份读取本地 SQLite，在内存中替换固定来源、年份和 Base64 编码的汇总。系统 WebView 不需要线上地址、登录令牌或外部数据访问权限。播放器使用当前界面语言，其他语言回退英文。

跨年邀请仅在账本结账后的 31 个自然日内触发。邀请入口传入 `invited: true` 直达第一笔，手动入口从片头开始。宿主在收到播放器就绪信号后才将完整年度记为已读。账户级提醒只同步年份、展示时间和偏好，未绑定 Cloud 时使用本地偏好。

播放器模板 SHA-256 为 a529116c051da86317bdffc0921588162964d7d321dc8d5e2357c71743b38bb1。手动与邀请入口都在首帧完成后开始播放内置配乐，切到后台或关闭时暂停。本次观看中主动静音后，回到前台继续保持静音。Android 仅对该离线 WebView 启用免手势播放，WebKit 仅放开音频。
