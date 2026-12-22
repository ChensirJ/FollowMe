# FollowMe

**简体中文** · [English](README.en.md) · [下载 Apple Silicon 版](https://github.com/ChensirJ/FollowMe/releases/download/v0.5.0-fix2/FollowMe-v0.5.0-fix2-arm64.zip) · [SHA-256](https://github.com/ChensirJ/FollowMe/releases/download/v0.5.0-fix2/SHA256SUMS)

用一句话让 Mac 连续操作多个应用。在悬浮窗打字或点麦克风说话，例如「打开计算器，然后打开词典」。执行中可说「停止」或「改成打开日历」。已完成的操作不会自动撤销。

![FollowMe 悬浮窗](Preview.png)

## v0.5.0 Fix 2 · Build 11

- **离线语音**：自适应语音检测、低频过滤、限幅增益。说话时尝试分段预转写，只有最终文本参与执行，不是模型原生流式解码。
- **桌面操作**：本地 Ollama 工具调用，结合 macOS 辅助功能、Metal 画面处理与 Vision OCR。用已验证的控件经验辅助定位；输入「清除经验」可删除记录。
- **Chrome**：Swift MCP 客户端在隔离的 Chrome 会话中操作本地 HTML，回读焦点、输入值和页面变化。不接管日常浏览器登录状态，也不会在定位失败时盲点其他窗口。

## 安装

1. 安装包要求 Apple Silicon、macOS 27.3 或更高。退出旧版，解压并将 FollowMe.app 放入「应用程序」。这是临时签名、未公证的测试版；如系统阻止打开，可审阅源码后自行构建。
2. 启动 [Ollama](https://ollama.com/)，保持服务地址为本机 127.0.0.1:11434。首次下载模型需要联网，模型不在 ZIP 中。

```sh
ollama pull qwen3.5:4b
ollama pull frozenlab/qwen3-asr:0.6b
```

3. 在「系统设置 → 隐私与安全性」中为实际运行的版本开启辅助功能、屏幕与系统音频录制，语音模式另需麦克风。更换构建后可能需要重新授权并重启应用。
4. 网页模式需要本机 Google Chrome。安装包已含 Node.js 22.23.5 和 Chrome DevTools MCP 1.17.0，无需另装 Node。将 [示例页面](Tests/chrome.html) 保存为本地 HTML，输入下方指令并选择该文件，页面应显示「通过」。

> 打开离线网页，点击开始测试，然后点击测试内容输入框，输入“FollowMe 030”，然后点击检查结果

输入「关闭离线网页」结束会话。仅操作可信页面。推理默认在本机完成；隔离浏览器禁用使用统计和 CrUX，并限制网络请求，但不是系统级断网沙箱。可选联网查询需逐次确认关键词。第三方应用自身仍可能联网。请监督运行，不要用于密码、付款、删除或发送敏感内容。

## 回放结果与局限

5 条合成语音各测一次，正常音量两版均为 5/5；振幅降至 1/16 后，旧门限 0/5，新门限 5/5（未触发计失败）。正常音量触发中位数 150 → 100 ms，整段处理与转写中位数 108 → 116 ms。不是实际麦克风端到端延迟；真人远场、噪声和实时打断仍待验证。

## 从源码构建

使用 Xcode 命令行工具和官方 Node.js 22.23.5 arm64 发行版（含 LICENSE）。首次准备依赖需要联网。仅安装 Release 的用户可跳过。

```sh
./prepare-runtime.sh
./build.sh
zsh Tests/Comparison/check.sh
zsh Tests/prepare.sh
zsh Tests/voicebench.sh
```

语音回放需要 Tingting 和 Samantha 系统语音。可选的 `zsh Tests/live.sh` 会打开隔离 Chrome 并切换实际应用，请先保存工作。
