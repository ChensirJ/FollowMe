# FollowMe

[简体中文](README.md) · **English** · [Download for Apple Silicon](https://github.com/ChensirJ/FollowMe/releases/download/v0.5.0-fix2/FollowMe-v0.5.0-fix2-arm64.zip) · [SHA-256](https://github.com/ChensirJ/FollowMe/releases/download/v0.5.0-fix2/SHA256SUMS)

Type or speak a task into a floating macOS panel. Try “打开计算器，然后打开词典” (open Calculator, then Dictionary). Say “停止” to stop or “改成打开日历” to redirect. Stopping does not undo completed actions. Commands are primarily tested in Chinese.

![FollowMe](Preview.png)

## v0.5.0 Fix 2 · Build 11

- Adaptive voice detection, low-frequency filtering and bounded gain. Periodic partial transcripts are previews, not native streaming decoding. Only final transcripts drive actions.
- Local Ollama tool calls, macOS Accessibility, Metal and Vision OCR. Verified control hints can be cleared with “清除经验”.
- The Swift MCP client controls local HTML in an isolated Chrome session, checks focus and reads back values. It does not use your signed-in profile or blindly click another window on failure.

## Setup

1. Apple Silicon, macOS 27.3+. Quit older builds, unzip and move FollowMe.app into Applications. This experimental build is ad hoc signed and not notarized. If blocked, review and build the source.
2. Run [Ollama](https://ollama.com/) at 127.0.0.1:11434. Models are not bundled; the initial downloads require a connection.

```sh
ollama pull qwen3.5:4b
ollama pull frozenlab/qwen3-asr:0.6b
```

3. In System Settings → Privacy & Security, grant Accessibility and Screen & System Audio Recording. Voice also requires Microphone. Reauthorize and restart after changing builds if needed.
4. Install Google Chrome for web tasks. Node.js 22.23.5 and Chrome DevTools MCP 1.17.0 are bundled. Save the [fixture](Tests/chrome.html) locally, enter this command and select the file. Expect “通过” on the page.

> 打开离线网页，点击开始测试，然后点击测试内容输入框，输入“FollowMe 030”，然后点击检查结果

Use “关闭离线网页” to close the session. Use only trusted pages. Inference is local by default. The browser restricts network requests and disables usage statistics and CrUX, not an OS-level network sandbox. Optional external queries require per-query approval. Other apps may still connect. Supervise execution; avoid credentials, payments, deletions and sensitive messages.

## Replay tests

Five synthesized clips, one trial each. Both gates scored 5/5 at normal volume. At 1/16 amplitude the previous gate scored 0/5 and the new gate 5/5, counting missed triggers as failures. Median onset at normal volume: 150 → 100 ms; full processing and transcription: 108 → 116 ms. These are not live microphone results. Far-field speech, real noise and live interruptions need further testing.

## Build from source

Use Xcode command line tools and the official Node.js 22.23.5 arm64 distribution including LICENSE. Initial dependency setup requires internet. Release users can skip this.

```sh
./prepare-runtime.sh
./build.sh
zsh Tests/Comparison/check.sh
zsh Tests/prepare.sh
zsh Tests/voicebench.sh
```

Replay requires Tingting and Samantha system voices. Optional `zsh Tests/live.sh` opens isolated Chrome and switches real apps. Save your work first.
