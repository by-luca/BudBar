<p align="center">
  <img src="docs/app_icon_preview.png" width="96" height="96" alt="BudBar 图标" />
</p>

<h1 align="center">BudBar</h1>

<p align="center">
  <strong>Mac 蓝牙耳机防社死 & 音质状态栏助手 —— 一眼看清是否外放、断连自动静音、防开会变糊、会议自动调音量。</strong>
</p>

<p align="center">
  <a href="README.md">English</a> | 简体中文
</p>

<p align="center">
  <img src="docs/states_preview_zh.png" width="680" alt="BudBar 深浅色模式状态栏三色语义预览" />
</p>

---

## 为什么做 BudBar？

如果你日常在 MacBook 上用蓝牙耳机办公、看视频、开会（AirPods 通用，对 **华为 / 索尼 / BOSE / 韶音等非苹果耳机** 尤其友好），一定反复被这 4 件事折磨过：

1. **办公室外放社死焦虑**：macOS 把蓝牙藏在控制中心里，耳机没电或断连切回扬声器时毫无提示，一点播放全场安静。
2. **一查看状态就手滑关蓝牙**：点进控制中心只是想看一眼连没连上，结果手一滑把系统蓝牙总开关关了。
3. **一开会音质就变“收音机”**：加入语音/视频会议时，系统切到蓝牙耳机麦克风，蓝牙强制跌落到 16kHz 单声道 HFP 通话模式，声音瞬间发闷变糊。
4. **开会和听歌音量反复横跳**：开会人声轻（要开到 75%），散会听歌/看视频震耳朵（只需 45%），每天进会散会来回按音量键。

**BudBar** 用一个极简纯 Swift 原生状态栏小工具把这 4 个高频痛点一次解决：**待机 CPU `0.0%`、零第三方依赖、非 Electron、零联网埋点。**

---

## 核心特性

- **三色状态栏，0.1 秒辨安危**
  - 🟢 **绿点（`已连 85%`）**：音频走蓝牙，安全（电量 `≤ 20%` 自动变黄点提醒；等宽数字防状态栏抖动）。
  - 🔴 **红点（`外放`）**：内置扬声器正在外放且未静音，危险提醒。
  - ⚪ **灰点（`静音`）**：外放但已静音，安全静默。
  - 🔵 **蓝点（`有线` / `USB` / `显示器`）**：精准识别 3.5mm 有线耳机与外接音频，绝不误报外放。
- **蓝牙断开自动静音外放**
  - 仅在「蓝牙音频 → 内置扬声器」实时断开切变时自动把扬声器静音，菜单首行提示并支持一键「恢复声音」；主动手动切外放不误触。
- **锁定内置麦克风（防开会变糊）**
  - 自动把输入切回 Mac 内置麦克风，让蓝牙耳机始终停留在高清 A2DP 立体声模式；不干扰外接 USB 独立麦；取消勾选时立即恢复蓝牙麦。
- **会议自动调音量（macOS 14.2+）**
  - 平时调音量自动记住“日常音量”，开会时调音量自动记住“会议音量”，进会/散会 0.3 秒平滑渐变，上限锁死 90% 不炸耳。
  - 基于 CoreAudio 进程级双向音频检测（同一 App 同时占用输入与输出且持续 ≥ 3 秒），**语音输入、发语音消息说多久都不会误触发**。
- **防误触设计闭环**
  - **界面里彻底没有系统蓝牙总开关**；
  - 耳机未连时顶部提供一键「快捷连接」；已连时把「断开耳机」藏进二级菜单 `设置 ▸ 蓝牙设备`，杜绝手滑断连。
- **原生体验细节**：自动跟随系统切换中/英文界面、完美适配深浅色模式、支持 `⌘ + 拖动` 记忆状态栏位置、采用 macOS 13+ 原生 `SMAppService` 开机自启。

---

## 安装方式

### 方式一：一行命令安装 / 升级（推荐，支持 Apple Silicon & Intel）

无需 Homebrew 或 Xcode，自动下载最新双架构 Release、装入 `/Applications` 并绕开浏览器隔离弹窗，后续发新版也可执行同一行原地升级：

```bash
curl -fsSL https://raw.githubusercontent.com/by-luca/BudBar/main/install.sh | zsh
```

*（脚本极简透明，可先直接查看 [`install.sh`](install.sh) 全文再执行。）*

### 方式二：直接下载压缩包（适合不习惯终端的用户）

1. 前往 **[Releases](../../releases)** 下载 `BudBar-universal.zip` 并解压；
2. 将 `BudBar.app` 拖入 `应用程序（/Applications）` 文件夹；
3. 由于个人开源阶段暂未购买苹果开发者公证，首次打开前在终端执行一行放行命令即可：
   ```bash
   xattr -cr /Applications/BudBar.app
   ```
4. 打开 **BudBar**，如需开机自启可在菜单 `设置 ▸ 开机自动启动` 中开启。

### 方式三：源码一键编译安装（零第三方依赖）

环境要求：macOS 13.0+，已安装 Xcode Command Line Tools（`xcode-select --install`）：

```bash
git clone https://github.com/by-luca/BudBar.git
cd BudBar
./build_and_install.sh
```

打包 Universal 双架构分发包（`arm64` + `x86_64`）：

```bash
./build_release.sh
```

---

## 隐私与权限说明

- **100% 本地运行，零联网请求，零数据收集。**
- **核心能力零权限弹窗**：状态栏监控、电量读取、断连自动静音、锁定内置麦、会议音量记忆均无需申请任何敏感隐私权限。
- **按需懒申请蓝牙权限**：只有当你主动在菜单里点击「连接 / 断开」某台蓝牙耳机时，系统才会弹出一次蓝牙权限确认。

---

## 底层实现小巧思（给感兴趣的开发者）

- **纯 Swift 单文件架构**：仅链接 `Cocoa` / `CoreAudio` / `IOBluetooth` / `IOKit` / `ServiceManagement`。
- **蓝牙电量防闪烁**：结合 `system_profiler SPBluetoothDataType -json` 与 `IOKit` 电源接口（`IOPSCopyPowerSourcesInfo`）双源兜底 + 连接期缓存；未连接蓝牙音频时自动停止后台周期轮询。
- **非苹果耳机音量兼容**：优先读写 CoreAudio 主通道 `elem 0`，遇仅暴露左右声道的蓝牙耳机（如华为 FreeClip）自动无缝回退到 `elem 1 & 2`。
- **零权限区分“开会”与“语音输入”（macOS 14.2+）**：读取 `kAudioHardwarePropertyProcessObjectList`，按根 Bundle ID 聚合 Electron / 浏览器子进程，仅在单应用同时双向收发音频时判定为会议中。

---

## 开源协议

[MIT](LICENSE)
