# FollowMe 3.0.0 · Build 27 · Advanced commands / 高级指令

Commands work independently of the interface language. Use names as shown in the target app, not translations of button labels. 输入语言独立于界面语言，应用名用本机可识别的名字，按钮和字段必须保留网页实际标签。

| English | 简体中文 |
|---|---|
| Goal: basic arithmetic | 目标：基础算术 |
| Auto: basic arithmetic; Read only: app name | 自主：基础算术；只读应用名称 |
| Auto: system logs; Window title | 自主：系统日志；只读窗口标题 |
| Read only: What is visible? | 只读当前可见内容是什么？ |
| Plan: open in order: Clock, Chess, Calculator | 规划：依次打开 时钟、国际象棋、计算器 |
| Show plan / Run plan | 查看计划 / 执行计划 |
| Learn app: Clock / Capability map | 学习应用：时钟 / 能力地图 |
| Save skill: Desk / Run skill: Desk / Delete skill: Desk | 记为技能Desk / 运行技能Desk / 删除技能Desk |
| List skills / Task history | 技能列表 / 任务记录 |
| Recent apps / Previous app / Last app / Repeat | 刚才的应用 / 上一个应用 / 刚才那个 / 再来一次 |
| Remember choice / Return to app | 记住选择 / 返回原应用 |
| Observe changes / Scroll down / Scroll up | 观察变化 / 向下滚动 / 向上滚动 |
| Open offline page / Close offline page | 打开离线网页 / 关闭离线网页 |
| Web: Achieve: Ready; Code=Delta; Allow: Verify, Expand | 网页：达成：Ready；Code=Delta；允许：Verify、Expand |
| Web: click Start then click Code then type "A then B" then click Verify then wait for Ready | 网页：点击Start，然后点击Code，然后输入“A then B”，然后点击Verify，然后等待出现“Ready” |
| Resume task / Stop | 继续任务 / 停止 |
| Page search: Mac keyboard shortcuts; Button: 百度一下 | 页面搜索：苹果电脑截图快捷键；按钮：百度一下 |
| Local search: Clock / Research: Clock | 本地搜索 Clock / 查资料 Clock |
| Online search: topic / Auto search: topic | 联网搜索 topic / 自主搜索 topic |
| Offline only / Check setup | 严格离线 / 本机检查 |
| Clear session / Clear experience | 清除本次记录 / 清除经验 |

**Page search** uses the active browser page. The button label anchors a nearby empty search field. After checking the input and focus, FollowMe presses Return once and checks the new title and matching links. This sends the query to the website. Use only trusted search pages. The separate built-in online search remains opt-in. Offline Achieve uses one named field and an unordered list of allowed buttons. Try Tests/flex27.html for English or Tests/flex30.html for Chinese.

**页面搜索**在当前浏览器标签页运行，按钮名称用于定位邻近的空搜索框。确认焦点与输入内容后按一次回车，并检查新标题和相关链接。搜索词会传给网站，请仅用于可信搜索页。内置联网搜索仍默认关闭。离线网页达成模式只处理一个字段，允许列表不代表点击顺序。英文样例见 Tests/flex27.html，中文样例见 Tests/flex30.html。
