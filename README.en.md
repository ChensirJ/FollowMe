# FollowMe

[简体中文](README.md) · **English**

**[v2.1.0 · Download signed ZIP](https://github.com/ChensirJ/FollowMe/releases/download/v2.1.0/FollowMe-2.1.0-build24-arm64.zip)** · [SHA-256](https://github.com/ChensirJ/FollowMe/releases/tag/v2.1.0)

Development signature, not notarized. Permission retention was verified only for an in-place upgrade from build 23 on the original Mac. New installs require authorization.



Type or speak a task into a floating macOS panel. Try “打开计算器，然后打开词典” (open Calculator, then Dictionary). Say “停止” to stop or “改成打开日历” to redirect. Stopping does not undo completed actions. Commands are primarily tested in Chinese.

![FollowMe](Preview.png)

## 2.1.0 · Build 24

Try 目标：我想管理电脑里的字体 to propose an installed application based on purpose. Review it before 执行计划. 学习应用：Font Book reads the roles/counts of visible interactive controls. 能力地图 shows totals; 清除经验 clears learned hints. Profiles are scoped by app version and do not store screenshots or entered text. Offline web tasks can wait for disabled controls to become available without replaying actions.

## 2.0

### From a plan to a reusable routine
1. Try 规划：先打开 System Information，然后打开 Audio MIDI Setup. The planner can propose only installed apps mentioned in the request. For short plans it prefers an installed qwen3.5:2b, otherwise qwen3.5:4b.
2. Review the order and type 执行计划. Each foreground app and path is checked.
3. Use 记为技能晨间, 运行技能晨间, 技能列表 and 删除技能晨间. Up to 32 routines store verified app names and paths in local preferences, not typed content.
4. 返回原应用 restores focus, not data. 继续任务 resumes a web wait in the same session and URL without replaying earlier clicks. Closing the session, clearing history or starting another task can invalidate it.
5. Double Option requests the panel; external mouse clicks during a task request cancellation. System event permissions may be required.


- **Wait for evidence** with 等待出现“通过” before continuing a web task. A missing result stops the chain after about five seconds. The panel displays route and phase progress.
- **External search off by default**. Right-click to allow per-query prompts. Enter 严格离线 to disable again. This does not restrict other applications.
- **Local checks**: use the context menu or 本机检查 to inspect local models, Chrome, MCP and desktop permissions without opening the microphone. 清除本次记录 clears session history.
- Adaptive voice detection, low-frequency filtering and bounded gain. Periodic partial transcripts are previews, not native streaming decoding. Only final transcripts drive actions.
- Local Ollama tool calls, macOS Accessibility, Metal and Vision OCR. Verified control hints can be cleared with “清除经验”.
- The Swift MCP client controls local HTML in an isolated Chrome session, checks focus and reads back values. It does not use your signed-in profile or blindly click another window on failure.

## Setup

1. Apple Silicon, macOS 27.3+. Quit older builds, unzip and move FollowMe.app into Applications. This experimental build is signed with Apple Development and not notarized. If blocked, review and build the source.
2. Run [Ollama](https://ollama.com/) at 127.0.0.1:11434. Models are not bundled; the initial downloads require a connection.

```sh
ollama pull qwen3.5:4b
ollama pull frozenlab/qwen3-asr:0.6b
```

3. In System Settings → Privacy & Security, grant Accessibility and Screen & System Audio Recording. Voice also requires Microphone. Reauthorize and restart after changing builds if needed.
4. Install Google Chrome for web tasks. Node.js 22.23.5 and Chrome DevTools MCP 1.17.0 are bundled. Save the [fixture](Tests/chrome.html) locally, enter this command and select the file. Expect “通过” on the page.

> 打开离线网页，点击开始测试，然后点击测试内容输入框，输入“FollowMe 030”，然后点击检查结果，然后等待出现“通过”

Use “关闭离线网页” to close the session. Use only trusted pages. Inference is local by default. The browser restricts network requests and disables usage statistics and CrUX, not an OS-level network sandbox. Optional external queries require per-query approval. Other apps may still connect. Supervise execution; avoid credentials, payments, deletions and sensitive messages.

## Historical replay (0.5.0 Fix 2, not a 2.1 test)

Five synthesized clips, one trial each. Both gates scored 5/5 at normal volume. At 1/16 amplitude the previous gate scored 0/5 and the new gate 5/5, counting missed triggers as failures. Median onset at normal volume: 150 → 100 ms; full processing and transcription: 108 → 116 ms. These are not live microphone results. Far-field speech, real noise and live interruptions need further testing.

## Build from source

Use Xcode command line tools and the official Node.js 22.23.5 arm64 distribution including LICENSE. Initial dependency setup requires internet. Release users can skip this.

```sh
./prepare-runtime.sh
# Local builds use ad hoc signing unless FOLLOWME_SIGN_ID is set to your certificate fingerprint.
./build.sh
zsh Tests/Comparison/check.sh
zsh Tests/prepare.sh
zsh Tests/voicebench.sh
```

Replay requires Tingting and Samantha system voices. Optional `zsh Tests/live.sh` opens isolated Chrome and switches real apps. Save your work first.
