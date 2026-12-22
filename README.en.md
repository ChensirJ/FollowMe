# FollowMe

[简体中文](README.md) · **English** · [Download v0.2.0](https://github.com/ChensirJ/FollowMe/releases/tag/v0.2.0)

A floating capsule for macOS. Type or speak a task. FollowMe uses the target window, visible text and accessible controls to decide what to do next. Inference runs through local Ollama.

## v0.2.0 · Ollama only

Local Ollama handles both speech recognition and visual reasoning. FollowMe no longer bundles a native MLX engine or needs a separate Models folder. Ollama can still use GPU acceleration. Quit older builds before upgrading and keep the two models installed in Ollama.

[Download for Apple Silicon](https://github.com/ChensirJ/FollowMe/releases/download/v0.2.0/FollowMe-v0.2.0-arm64.zip) · [Checksum](https://github.com/ChensirJ/FollowMe/releases/download/v0.2.0/SHA256SUMS)

![FollowMe screen recording permission guide](Preview.png)

> **Use with care.** The assistant can misread a window or click the wrong control without asking first. Supervise it in non-sensitive windows. Do not use it for payments, deletion, sending messages or credentials.

## Install

- The binary requires **Apple Silicon (arm64) and macOS 27.3 or later**. Tested on an Apple M5 with 16 GB of memory. The app is ad hoc signed and not notarized. macOS may block it. You can review the source and build locally instead.
- Install and start [Ollama](https://ollama.com/) on `127.0.0.1:11434`. The models are not bundled. Their initial download requires internet access.

```sh
ollama pull qwen3.5:4b
ollama pull frozenlab/qwen3-asr:0.6b
ollama list
```

Download the ZIP and SHA256SUMS from the release page. Run `shasum -a 256 -c SHA256SUMS` in the download directory. Unzip, move FollowMe.app to Applications and launch it. Run only one version at a time.

## First steps

1. Click **去设置** in the capsule. Under Privacy & Security, enable **Accessibility** for clicking and typing, and **Screen & System Audio Recording** for window recognition. Use the folder icon to locate the app if it is missing from the list. Relaunch when prompted.
2. Focus a window. In Clock, start with a read-only request: `只观察，顶部有哪些标签？` (identify the tabs). Press Return. Then try `点击秒表标签` (click Stopwatch).
3. Click the microphone and grant microphone access for continuous voice input. Say `停止` to stop or `改成打开词典` to switch to Dictionary. Speech can interrupt a task but does not undo completed actions.
4. Use the stop button or press Esc while the capsule has focus. Drag the waveform to move the capsule. Right-click to quit.

## Design and limits

- ScreenCaptureKit captures the target window. Metal and Core Image detect changes. Vision OCR runs alongside accessibility inspection. The model reasons per step, not on every frame.
- Apps are discovered locally. Results depend on accessible controls, window state and model accuracy. The UI and commands primarily target Chinese. Automated typing is limited to text in the instruction.
- Inference can run locally after setup. Audio uses temporary WAV files. Screenshots and instructions go to local Ollama. Apps being controlled may still access the network.
- This build keeps a 750 ms pause window and attempts early transcription, discarding preliminary results if speech resumes. Synthetic audio and fixed-image tests do not demonstrate end-to-end live performance. A new signature may require granting permissions again.

## Build from source

Install Xcode Command Line Tools with Swift and the macOS SDK. From the repository root:

```sh
./build.sh
open FollowMe.app
```

[FollowMe.swift](Sources/FollowMe.swift) contains the entry point and main logic. The script builds with optimizations and signs locally. The app directory in the source tree contains only build resources, not a runnable binary.


## Optional local benchmark

After building, generate the fixtures with the macOS Tingting and Samantha voices. Make sure both are installed. Tests use four synthesized clips, one fixed image and an in-app button, not external applications. The summary excludes the first of four rounds. Python 3 is only needed for the summary.

```sh
./Tests/prepare.sh
./benchmark.sh
python3 summarize.py
```
