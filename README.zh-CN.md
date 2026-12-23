<p align="center"><img src="docs/icon.png" width="100" alt="FollowMe 应用图标"></p>
<h1 align="center">FollowMe</h1>
<p align="center">在一个悬浮窗里，用语音或文字控制 Mac。</p>
<p align="center"><a href="README.md">English</a> · <strong>简体中文</strong></p>
<p align="center"><a href="https://github.com/ChensirJ/FollowMe/releases/download/v3.0.0-build27/FollowMe-3.0.0-build27-arm64.zip"><strong>下载 v3.0.0 · Build 27 · Apple Silicon</strong></a> · <a href="https://github.com/ChensirJ/FollowMe/releases/tag/v3.0.0-build27">更新说明与 SHA-256</a></p>

<p align="center"><img src="docs/zh-Hans.png" width="422" alt="FollowMe 中文悬浮窗"></p>

FollowMe 是原生 Swift 编写的 macOS 助手。它通过本机 Ollama 推理，可以切换应用、识别前台窗口并检查操作结果。双击 **Option** 唤醒，按 **Esc** 停止。停止不会撤销已完成的操作。

## 从这几条指令开始

| 输入 | 效果 |
| --- | --- |
| 打开计算器，然后打开词典 | 按顺序切换应用，逐步检查前台身份。 |
| 目标：查看系统日志 | 只推荐工具。检查后输入「执行计划」。 |
| 自主：查看系统日志 | 直接选择并打开应用。「记住选择」可复用已核实的单应用选择。 |
| 上一个应用、刚才那个、再来一次 | 只恢复已核实的应用切换，不重放输入或提交。 |
| 观察变化 | 观察当前窗口五秒，报告全图和局部 OCR 次数。 |

启动时跟随 macOS 的语言偏好，中文环境显示简体中文，其他语言默认英文。常用指令可以中英文混用，如 `Open Calculator, then open Dictionary`。应用名称与控件标签应以本机实际显示为准。[查看完整中英文指令对照表](Advanced-Commands.md)。

## Build 27 · 双语高级指令

| 任务 | 示例 |
| --- | --- |
| 预览跨应用顺序 | `规划：依次打开 时钟、国际象棋、计算器` |
| 按用途选应用并回读名称 | `自主：基础算术；只读应用名称` |
| 保存和复用已核实的切换顺序 | `记为技能Morning`，再输入 `运行技能Morning` |
| 在当前网页搜索 | `页面搜索：苹果电脑截图快捷键；按钮：百度一下` |

**页面搜索**使用当前浏览器标签页，按钮名按网页原文填写。FollowMe 核对搜索框、焦点和输入内容后按一次回车，再检查新标题和相关链接。搜索词会发送给网站，此功能与离线表单、内置联网搜索工具相互独立。

## 架构图

```mermaid
flowchart TD
  UI["悬浮窗 · 文字或语音"] --> Command["双语指令解析"]
  UI --> ASR["本机语音识别"] --> Command
  Command --> Plan["任务规划与会话上下文"]
  Plan <-->|按需推理| LLM["本机 Ollama"]
  Plan --> Route{"选择执行路径"}
  Route -->|桌面与日常浏览器| AX["macOS 辅助功能"]
  Route -->|隔离的本地 HTML| MCP["Swift MCP 客户端 · Chrome DevTools"]
  Route -->|画面证据| Vision["ScreenCaptureKit → Metal → Vision OCR"]
  Vision -->|定位与复核| AX
  AX --> Verify{"结果是否核实？"}
  MCP --> Verify
  Verify -->|是| Next["下一步或完成"]
  Next --> Memory["本地控件经验与应用偏好"]
  Memory --> Plan
  Verify -->|定位过期| Plan
  Verify -->|歧义或风险| Stop["暂停并提示用户"]
```

3.0 合并多帧变化区域，减少重复识别。遇到动态网页时，按当前可见控件和明确授权决定下一步。输入「打开离线网页」，选择下载到本地的[示例表单](Tests/flex30.html)，再输入：

> 网页：达成：就绪；代号=Delta；允许：核对、展开

允许列表不是点击顺序。这个模式目前限单个指定字段，不能自动处理任意网站。

## 安装

1. **Apple Silicon，macOS 27.3 或更新版本**。退出旧版，解压 Release 的 ZIP。首次安装移入「应用程序」，升级建议原位替换。此包使用 **Apple Development 开发签名，未经公证**。其他 Mac 可能阻止启动，可审阅源码后自行构建。
2. 在本机运行 [Ollama](https://ollama.com/)，地址为 `127.0.0.1:11434`。安装包不含模型，首次下载需联网：

   ```sh
   ollama pull qwen3.5:4b
   ollama pull frozenlab/qwen3-asr:0.6b  # 语音可选
   ```

3. 在「系统设置 → 隐私与安全性」开启辅助功能和屏幕与系统音频录制，按提示重启应用。只有语音才需要麦克风权限。输入「本机检查」核对依赖。
4. 网页任务需要 Google Chrome。安装包已含 Node.js 22.23.5 和 Chrome DevTools MCP 1.17.0。

## 隐私与边界

- 模型推理留在本机。内置联网搜索默认关闭，开启后逐次确认。这不是系统防火墙。
- 日常浏览器使用辅助功能和视觉核验，真实网站会收到搜索词。离线网页改用独立 Chrome 配置和网络限制，只打开可信文件。
- 「清除本次记录」清空会话；「清除经验」移除学习提示。保存的技能单独管理。密码、支付、删除和敏感信息请手动处理。
- [实测说明](docs/verification.md)区分真实网站、离线表单和合成帧测试。

## 源码构建

安装 Xcode 命令行工具和官方 arm64 Node.js 22.23.5（含 LICENSE）。首次准备依赖需要联网。请在独立源码目录执行：

```sh
./prepare-runtime.sh
./build.sh
testdir=$(mktemp -d)
for suite in Language30 Language27; do
  swiftc Sources/Language.swift Sources/Advanced.swift "Tests/$suite.swift" -o "$testdir/$suite"
  "$testdir/$suite" -AppleLanguages '(en)'
  "$testdir/$suite" -AppleLanguages '(zh-Hans)'
done
```

源码构建默认临时签名；可设置 `FOLLOWME_SIGN_ID` 使用自己的签名身份。签名变化可能触发重新授权。仓库中的 app 目录是构建模板，请从 Release 获取签名包。
