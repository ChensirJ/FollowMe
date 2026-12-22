# FollowMe

**简体中文** · [English](README.en.md) · [下载 v0.2.0](https://github.com/ChensirJ/FollowMe/releases/tag/v0.2.0)

一个悬浮在 Mac 桌面上的胶囊。打字或说出任务，FollowMe 读取目标窗口，结合画面、文字和控件状态，逐步决定下一步操作。模型通过本机 Ollama 运行。

## v0.2.0 · 仅使用 Ollama

语音识别和画面理解都由本机 Ollama 处理。应用不再内置原生 MLX 引擎，无需另装推理框架或保留应用旁的 Models 目录。Ollama 仍可自行使用 GPU 加速。升级时请退出旧版，保留 Ollama 中已下载的两个模型。

[下载 Apple Silicon 安装包](https://github.com/ChensirJ/FollowMe/releases/download/v0.2.0/FollowMe-v0.2.0-arm64.zip) · [校验文件](https://github.com/ChensirJ/FollowMe/releases/download/v0.2.0/SHA256SUMS)

![FollowMe 的屏幕录制授权提示](Preview.png)

> **使用提醒。** 可能识别错误或点错控件，操作不一定逐次确认。请在非敏感窗口中监督使用，不要用于付款、删除、发送消息或输入凭据。

## 安装

- 下载包为 **Apple Silicon（arm64），最低 macOS 27.3**。测试设备：Apple M5、16 GB。应用使用本地临时签名，未公证，系统可能阻止打开。也可以审阅源码后自行构建。
- 安装并启动 [Ollama](https://ollama.com/)，确保服务监听本机 `127.0.0.1:11434`。首次下载需要联网；模型不包含在安装包中。

```sh
ollama pull qwen3.5:4b
ollama pull frozenlab/qwen3-asr:0.6b
ollama list
```

从发布页下载 ZIP 和 SHA256SUMS，在下载目录执行 `shasum -a 256 -c SHA256SUMS`。解压后将 FollowMe.app 放入「应用程序」，再打开。请勿同时运行多个版本。

## 第一次使用

1. 点胶囊中的「去设置」，在「隐私与安全性」为 FollowMe 开启 **辅助功能**（点击、输入）和 **屏幕与系统音频录制**（识别窗口）。列表中没有应用时，点文件夹图标找到当前版本并添加。按系统提示重启应用。
2. 切换到要操作的窗口。先试只读问题，例如在时钟中输入「只观察，顶部有哪些标签？」并回车。再试「点击秒表标签」。
3. 点麦克风并授权即可连续语音输入。监听期间说「停止」，或说「改成打开词典」。说话声可能打断当前任务，已完成的操作不会撤销。
4. 点停止按钮，或在胶囊获得焦点时按 Esc。拖动左侧波形移动；右键退出。

## 工作方式与限制

- ScreenCaptureKit 捕获目标窗口，Metal 与 Core Image 检测画面变化。Vision OCR 与辅助功能控件读取并行，视觉模型按步骤推理，不是每帧都调用大模型。
- 应用通过本机目录动态发现。执行受控件可访问性、窗口状态和模型判断限制。当前界面及指令主要面向中文，自动输入限于指令中的原文。
- 下载模型后可在本机推理。语音使用临时 WAV 文件；截图和指令交给本机 Ollama。被操作的第三方应用仍可能联网。
- 加速版保留 750 毫秒停顿窗口，尝试提前转写，续说时丢弃提前结果。基准使用合成音频和固定画面，不代表真人语音或跨应用任务的端到端速度。更新签名后可能需要重新授权。

## 从源码构建

需要包含 Swift 和 macOS SDK 的 Xcode 命令行工具。在仓库根目录运行：

```sh
./build.sh
open FollowMe.app
```

入口和核心逻辑在 [FollowMe.swift](Sources/FollowMe.swift)。构建脚本使用 Swift 优化编译并在本机签名。仓库中的 app 目录仅包含构建资源，不是可直接运行的安装包。


## 本地基准测试（可选）

构建完成后，使用 macOS 的 Tingting 和 Samantha 语音生成测试样本。确保这两种语音已安装。测试使用四段合成语音、一张固定图片和应用内测试按钮，不会点击外部应用。每项运行四轮，汇总时排除首轮。Python 3 仅用于汇总。

```sh
./Tests/prepare.sh
./benchmark.sh
python3 summarize.py
```
