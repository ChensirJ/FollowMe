<p align="center"><img src="docs/icon.png" width="100" alt="FollowMe app icon"></p>
<h1 align="center">FollowMe</h1>
<p align="center">Control your Mac by voice or text from one floating panel.</p>
<p align="center"><strong>English</strong> · <a href="README.zh-CN.md">简体中文</a></p>
<p align="center"><a href="https://github.com/ChensirJ/FollowMe/releases/download/v3.0.0-build28/FollowMe-3.0.0-build28-arm64.zip"><strong>Download v3.0.0 · Build 28 for Apple Silicon</strong></a> · <a href="https://github.com/ChensirJ/FollowMe/releases/tag/v3.0.0-build28">Release notes &amp; SHA-256</a></p>

<p align="center"><img src="docs/en.png" width="422" alt="FollowMe floating panel in English"></p>

FollowMe is a native Swift assistant for macOS. It runs models locally through Ollama, switches between apps, reads the active window and checks the results of actions. Double-press **Option** to focus the panel. Press **Esc** to stop a task. Stopping does not undo completed actions.

## Try it

| Type this | What happens |
| --- | --- |
| `Open Calculator, then open Dictionary` | Opens both installed apps in order and checks which app is active. |
| `Goal: inspect system logs` | Suggests an app without launching it. Review the choice, then type `Run plan`. |
| `Auto: inspect system logs` | Chooses and opens an app directly. Use `Remember choice` to reuse a verified selection. |
| `Previous app` · `Recent apps` · `Repeat` | Recalls verified app switches, not keystrokes or form submissions. |
| `Observe changes` | Samples the active window for five seconds and reports full and partial OCR passes. |

The interface follows the macOS language at launch: Simplified Chinese for Chinese preferences, English otherwise. Common commands work in either language. Use exact installed app names and visible control labels. [See the full bilingual command guide](Advanced-Commands.md).

## Build 28 · Freshness guards & advanced commands

Build 28 adds stricter pre-action and post-action verification across both native Accessibility and Chrome DevTools MCP: FollowMe pins the active window and page URL, pauses while pages are still loading, stops immediately if a dialog or modal appears, re-confirms control identity and position before clicking or typing, and verifies scrollbar/text movement after scrolling.

| Task | Example |
| --- | --- |
| Preview a sequence | `Plan: open in order: Clock, Chess, Calculator` |
| Choose an app and read its name | `Auto: basic arithmetic; Read only: app name` |
| Reuse a verified sequence | `Save skill: Morning`, then `Run skill: Morning` |
| Search an open website | `Page search: Mac keyboard shortcuts; Button: 百度一下` |

**Page search** uses the active browser tab. Keep the button label in the site's language. FollowMe checks the search field and focus, presses Return once, then checks the title and related links. This sends the query to the site. It is separate from offline forms and the optional external search tool.

## Architecture

```mermaid
flowchart TD
  UI["Floating panel · text or voice"] --> Command["Bilingual command parser"]
  UI --> ASR["Local speech recognition"] --> Command
  Command --> Plan["Task planner and session context"]
  Plan <-->|"When needed"| LLM["Ollama · localhost"]
  Plan --> Route{"Choose a path"}
  Route -->|Desktop and regular browser| AX["macOS Accessibility"]
  Route -->|Isolated local HTML| MCP["Swift MCP client · Chrome DevTools"]
  Route -->|Visual evidence| Vision["ScreenCaptureKit → Metal → Vision OCR"]
  Vision -->|Locate and recheck| AX
  AX --> Verify{"Result verified?"}
  MCP --> Verify
  Verify -->|Yes| Next["Next step or finish"]
  Next --> Memory["Local control hints and app choices"]
  Memory --> Plan
  Verify -->|Stale target| Plan
  Verify -->|Ambiguous or unsafe| Stop["Stop and ask the user"]
```

**What changed in 3.0:** FollowMe combines changes across frames before running OCR, checks app identity before reusing a selection, and can wait for a local form to reveal its next control. For a constrained goal, open [the example form](Tests/flex27.html) locally with `Open offline page`, then enter `Web: Achieve: Ready; Code=Delta; Allow: Verify, Expand`. The button list grants permission, not a click order. This mode supports one named field, not arbitrary websites.

## Install

1. **Apple Silicon · macOS 27.3 or newer.** Quit FollowMe, unzip the release asset and move the app to Applications. For upgrades, replace the previous app at the same path. This is an **Apple Development** build, not notarized. Gatekeeper may block it on other Macs. You can review the source and build locally.
2. Start [Ollama](https://ollama.com/) on `127.0.0.1:11434`. Models are not bundled. Download them once while online:

   ```sh
   ollama pull qwen3.5:4b
   ollama pull frozenlab/qwen3-asr:0.6b  # optional for voice
   ```

3. In **System Settings → Privacy & Security**, enable Accessibility and Screen & System Audio Recording. Microphone access is only needed for voice. Restart if requested. Type `Check setup` to check dependencies.
4. For local web tasks, install Google Chrome. The ZIP includes Node.js 22.23.5 and Chrome DevTools MCP 1.17.0.

## Privacy and limits

- Model inference stays local. The external search tool defaults to off and asks before each permitted query. This is **not** a system firewall.
- A normal browser window uses Accessibility and visual checks. Searching a live website sends your query to that site. Local HTML tasks use a separate Chrome profile with network restrictions. Open only trusted files.
- `Clear session` resets task context. `Clear experience` removes learned hints. Saved skills are separate. Keep control of payments, credentials, destructive actions and sensitive messages.
- [Test notes](docs/verification.md) separate real-site checks, offline fixtures and synthetic frame benchmarks.

## Build from source

Install Xcode Command Line Tools and the official arm64 Node.js 22.23.5 distribution with its LICENSE. Dependency setup requires a connection. Use a separate checkout, not your installed app.

```sh
./prepare-runtime.sh
./build.sh
./test.sh
```

Local builds use ad hoc signing unless you set `FOLLOWME_SIGN_ID` to your own signing identity. Changing signatures can require reauthorization. The repository app directory is a build template, not the signed download.

## License scope

MITNC-1.1 applies only to original project material that the project copyright holder has authority to relicense. Third-party material, dependencies, and assets remain subject to their respective licenses. See [LICENSE](LICENSE).
