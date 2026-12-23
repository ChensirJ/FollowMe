# FollowMe 3.0 · Verification notes / 实测说明

## Build 27 · Advanced commands / 双语高级指令

- 32 parser checks passed in each language environment (8 existing + 24 advanced). Clock, Chess and Calculator passed control discovery, app identification, ordered switching and skill replay. Tests used the application core, not microphone input.
- In regular Chrome on Baidu, the final verified Chinese search took 1,891 ms and the English search 2,051 ms, excluding homepage load. These are individual successes after earlier verification failures, not averages or a site-wide success rate. The offline English and Chinese form tests used isolated Chrome.
- Build 26 → 27 retained Accessibility and Screen Recording on the original Mac. No live microphone test.

两个语言环境各通过 32 项解析检查。时钟、国际象棋、计算器均完成控件学习、身份回读、顺序切换和技能复用。日常 Chrome 百度搜索最终成功样本为中文 1,891 毫秒、英文 2,051 毫秒，不含加载首页。调试中出现过核验失败，不能据此推算成功率。离线双语表单使用隔离 Chrome。原机升级保留辅助功能和屏幕录制权限，未测试麦克风。

## Build 26 · Interface / 界面

**Build 26** is the bilingual release. Both localized panel previews were exported from the signed archive. Eight command parser cases passed under each language preference. macOS reported Accessibility and Screen Recording as granted before and after the in-place upgrade on the original Mac. This is not a guarantee for other Macs. No live microphone test.

**Build 26** 为双语发行包。中英文悬浮窗均由签名包导出；两个语言环境各通过八条解析测试。原机原位升级前后辅助功能和屏幕录制均为已授权，不代表其他设备。未实测麦克风。

## Core tests / 核心测试

The following small-sample measurements used the Build 25 core before localization. They are not a fresh Build 26 performance run. Timings in ms. 以下为本地化前 Build 25 核心测试，不是 Build 26 重测。单位毫秒。

| Test / 项目 | 2.1 | 3.0 |
| --- | ---: | ---: |
| Chrome cold connection / 冷连接 | 1369 | 1751 |
| Offline form / 离线表单 | 4/4 · 995 | 4/4 · 991 |
| New one-field goal / 新增动态目标 | 0/3 | 3/3 · 1246 |
| Delayed control / 延迟控件 | 3/3 · 1841 | 3/3 · 1704 |
| App activation / 应用切换 | 12/12 · 13 | 12/12 · 16 |
| Chrome → three apps / 跨应用 | 1/1 · 1381 | 1/1 · 1175 |

Form and activation times are warm medians. Cold connection and chain were single trials. ColorSync Utility opened, but its controls were not verified. 表单及切换为热运行中位数；冷连接和跨应用各一次。ColorSync Utility 可打开，但未核实控件。

- **Regular Chrome / 日常 Chrome**: a live Baidu query took 2216 ms after homepage load. The app checked the page title and related links. 百度实测不含加载首页，结果由标题与链接核实。
- **Screen changes / 画面变化**: 14 revisions over five seconds on a local animated page, 3 full scans and 11 region scans. 局部识别次数不等于识别准确率。
- **Synthetic / 合成帧**: 60 changing frames with 6 snapshots per run, warm median 125 → 30 ms. This is not model inference latency. 非大模型推理耗时。

Save work before desktop tests. Tests/compare30.sh opens isolated Chrome and switches real apps. Tests/online30.sh is opt-in: BAIDU_TEST=1 uses regular Chrome and sends a public query to Baidu. 测试会切换真实应用；在线测试使用日常 Chrome 并向百度发送搜索词。
