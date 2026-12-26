<p align="center">
  <img src="docs/app_icon_preview.png" width="96" height="96" alt="BudBar App Icon" />
</p>

<h1 align="center">BudBar</h1>

<p align="center">
  <strong>A tiny native macOS menu bar guard for Bluetooth headphones — stop accidental speaker blasts, keep Hi-Fi audio in meetings, and auto-adjust meeting volume.</strong>
</p>

<p align="center">
  English | <a href="README_ZH.md">简体中文</a>
</p>

<p align="center">
  <img src="docs/states_preview_en.png" width="680" alt="BudBar menu bar states in Light and Dark mode" />
</p>

---

## Why BudBar?

If you use Bluetooth earbuds or headphones with your MacBook (works great with AirPods, and especially helpful for **Sony, Bose, Huawei, Shokz, and other non-Apple earbuds**), you've probably hit these exact annoyances:

1. **Speaker-blast anxiety in quiet offices** — macOS hides Bluetooth audio status inside Control Center. If your earbuds disconnect or run out of battery, audio silently falls back to built-in speakers.
2. **Accidental Bluetooth shutoff** — clicking into Control Center just to check connection status makes it way too easy to accidentally toggle off system Bluetooth.
3. **"Telephone quality" audio in calls** — joining a video call forces Bluetooth headphones into 16 kHz mono HFP mode, turning crisp audio into muffled AM radio.
4. **Constant volume juggling** — meetings are quiet (~75% volume) while music/videos are loud (~45% volume), so you mash the volume keys before and after every single call.

**BudBar** fixes all four in a single native Swift menu bar app: **0% idle CPU, zero third-party dependencies, no Electron, no telemetry.**

---

## Features

- **3-Color Glanceable Status Bar**
  - 🟢 **Green (`BT 85%`)** — Audio is safely routed to Bluetooth headphones (dot turns yellow at `≤ 20%` battery, with monospaced digits to prevent menu bar jitter).
  - 🔴 **Red (`Speaker`)** — Built-in speakers are live and unmuted.
  - ⚪ **Gray (`Muted`)** — Built-in speakers are muted and safe.
  - 🔵 **Blue (`Wired` / `USB` / `Display`)** — Accurately detects 3.5mm wired headphones (via CoreAudio `hdpn` vs `ispk`) and external audio without false speaker alerts.
- **Auto-Mute on Bluetooth Disconnect**
  - Automatically mutes built-in speakers the moment audio drops from Bluetooth to internal speakers — while ignoring intentional manual switches.
- **Keep Built-in Mic (Prevent HFP Quality Drop)**
  - Automatically keeps your Mac's built-in microphone active so your Bluetooth headphones stay in high-quality A2DP stereo (never touches external USB mics). Unchecking immediately switches back to your Bluetooth mic.
- **Auto Meeting Volume (macOS 14.2+)**
  - Passively learns your preferred media volume vs. meeting volume and smoothly ramps between them over 0.3s.
  - Uses CoreAudio per-process bidirectional audio detection (`input && output` from the same root app for ≥ 3s), so **voice dictation and short voice messages never trigger false volume jumps**.
- **Misclick-Proof Controls**
  - **No system Bluetooth master toggle anywhere.**
  - Quick Connect appears at top level only when your headphones are disconnected; Disconnect is tucked safely inside **Settings → Bluetooth Devices**.
- **Bilingual Native UI** — Automatically follows macOS language (English & Simplified Chinese), supports Light/Dark mode, and remembers `⌘ + drag` menu bar placement.

---

## Install

### Option 1: One-Line Install / Upgrade (Recommended, Universal: Apple Silicon & Intel)

No Homebrew or Xcode needed — downloads the latest Universal release, installs to `/Applications`, and launches cleanly without Gatekeeper prompts:

```bash
curl -fsSL https://raw.githubusercontent.com/by-luca/BudBar/main/install.sh | zsh
```

*(You can inspect the ~30-line script in [`install.sh`](install.sh) before running. Run the same command anytime to upgrade.)*

### Option 2: Direct Download (`.zip`)

1. Download `BudBar-universal.zip` from **[Releases](../../releases)** and unzip it.
2. Drag `BudBar.app` into `/Applications`.
3. Because this open-source build is not yet notarized with a paid Apple Developer ID, run one command in Terminal before first launch:
   ```bash
   xattr -cr /Applications/BudBar.app
   ```
4. Launch **BudBar** from Applications (you can enable **Launch at Login** inside `Settings`).

### Option 3: Build from Source (1 Command, Zero Dependencies)

Requires macOS 13.0+ and Apple Command Line Tools (`xcode-select --install`):

```bash
git clone https://github.com/by-luca/BudBar.git
cd BudBar
./build_and_install.sh
```

To build a Universal Binary release zip (`arm64` + `x86_64`):

```bash
./build_release.sh
```

---

## Privacy & Permissions

- **100% local, zero network requests, zero analytics.**
- **Zero permissions required** for core monitoring, battery readout, auto-mute on disconnect, mic lock, and meeting volume detection.
- **Lazy Bluetooth permission**: macOS only prompts for Bluetooth access if you explicitly click **Connect** or **Disconnect** on a headphone inside BudBar.

---

## Under the Hood (For Curious Devs)

- **Single-file pure Swift** linking only `Cocoa`, `CoreAudio`, `IOBluetooth`, `IOKit`, and `ServiceManagement`.
- **Reliable Bluetooth battery readout**: merges `system_profiler SPBluetoothDataType -json` with IOKit Power Sources (`IOPSCopyPowerSourcesInfo`) plus active-session caching, and pauses background polling whenever Bluetooth audio isn't active.
- **Bluetooth A2DP volume compatibility**: reads/writes master element `0` with automatic fallback to channels `1 & 2` (needed for earbuds like Huawei FreeClip that don't expose a master scalar channel).
- **Zero-permission meeting detection (macOS 14.2+)**: inspects `kAudioHardwarePropertyProcessObjectList` and groups helper processes by root bundle ID to detect true two-way meetings (`isRunningInput && isRunningOutput`) while excluding dictation/Siri.

---

## License

[MIT](LICENSE)
