import Cocoa
import CoreAudio
import IOBluetooth
import IOKit.ps
import ServiceManagement

// MARK: - Localization (Automatic EN / ZH-Hans)

enum L10n {
    static let isChinese: Bool = {
        if let override = ProcessInfo.processInfo.environment["BUDBAR_LANG"]?.lowercased() {
            return override.hasPrefix("zh")
        }
        guard let preferred = Locale.preferredLanguages.first?.lowercased() else {
            return false
        }
        return preferred.hasPrefix("zh")
    }()

    static func t(_ en: String, _ zh: String) -> String {
        isChinese ? zh : en
    }

    // Status bar compact text
    static var connecting: String { t("Connecting…", "连接中…") }
    static var btConnected: String { t("BT", "已连") }
    static var wired: String { t("Wired", "有线") }
    static var muted: String { t("Muted", "静音") }
    static var speaker: String { t("Speaker", "外放") }
    static var noOutput: String { t("No Output", "无输出") }

    // Transport labels
    static var transportWiredHeadphones: String { t("Wired", "有线耳机") }
    static var transportBluetooth: String { t("Bluetooth", "蓝牙") }
    static var transportBuiltIn: String { t("Built-in", "内置") }
    static var transportUSB: String { "USB" }
    static var transportDisplay: String { t("Display", "显示器") }
    static var transportAirPlay: String { t("AirPlay", "隔空播放") }
    static var transportVirtual: String { t("Virtual", "虚拟设备") }
    static var transportExternal: String { t("External", "外接") }
    static var shortSpeakers: String { t("Speakers", "扬声器") }

    // Battery detail
    static func batteryMain(_ val: String) -> String { t("Battery \(val)", "电量 \(val)") }
    static func batteryLeft(_ val: String) -> String { t("L \(val)", "左 \(val)") }
    static func batteryRight(_ val: String) -> String { t("R \(val)", "右 \(val)") }
    static func batteryCase(_ val: String) -> String { t("Case \(val)", "盒 \(val)") }

    // Tooltips
    static func tooltipConnecting(_ name: String) -> String { t("Connecting: \(name)", "正在连接：\(name)") }
    static func tooltipBTConnected(_ name: String, battery: String?) -> String {
        if let bat = battery {
            return t("Bluetooth Connected: \(name) (\(bat))", "蓝牙已连接：\(name)（\(bat)）")
        }
        return t("Bluetooth Connected: \(name)", "蓝牙已连接：\(name)")
    }
    static func tooltipWired(_ name: String, muted: Bool) -> String {
        if muted {
            return t("Wired Headphones: \(name) (Muted)", "当前为有线耳机：\(name)（已静音）")
        }
        return t("Wired Headphones: \(name)", "当前为有线耳机：\(name)")
    }
    static var tooltipAutoMuted: String { t("Auto-Muted (Bluetooth Disconnected)", "已自动静音（蓝牙断开保护）") }
    static func tooltipSpeakerMuted(_ name: String) -> String { t("Speakers Muted: \(name)", "当前为外放且已静音：\(name)") }
    static func tooltipSpeakerLive(_ name: String) -> String { t("Speakers Live (Unmuted): \(name)", "当前外放（未静音）：\(name)") }
    static func tooltipBTConnectedNotDefault(_ names: String) -> String {
        t("Bluetooth Connected (Not Default): \(names)", "已连蓝牙耳机（未设为默认）：\(names)")
    }
    static func tooltipOtherOutput(_ name: String, label: String) -> String {
        t("Output: \(name) (\(label))", "当前输出：\(name)（\(label)）")
    }
    static var tooltipNoOutput: String { t("No audio output device detected", "未检测到音频输出设备") }
    static func tooltipMic(_ name: String) -> String { t("Microphone: \(name)", "麦克风：\(name)") }

    // Menu summary & actions
    static func menuSpeakerMuted(_ name: String) -> String { t("\(name) · Muted", "\(name) · 已静音") }
    static func menuSpeakerLive(_ name: String) -> String { t("Speakers Live: \(name)", "当前外放：\(name)") }
    static func menuMic(_ name: String, inMeeting: Bool, isBluetooth: Bool) -> String {
        var text = t("Mic: \(name)", "麦克风：\(name)")
        if inMeeting {
            text += t(" (In Meeting)", "（会议中）")
        } else if isBluetooth {
            text += t(" (Call Quality)", "（通话音质）")
        }
        return text
    }
    static var menuUnmute: String { t("Unmute", "恢复声音") }
    static var menuMute: String { t("Mute", "一键静音") }

    static var sectionQuickConnect: String { t("Quick Connect", "快捷连接") }
    static func menuConnect(_ name: String) -> String { t("Connect \(name)", "连接 \(name)") }
    static var menuBTOff: String { t("System Bluetooth is Off", "系统蓝牙已关闭") }

    static var sectionOutputDevices: String { t("Output Devices", "输出设备") }
    static var menuNoDevices: String { t("No Devices Available", "无可用设备") }

    static var sectionProtection: String { t("Protection", "保护") }
    static var menuAutoMute: String { t("Auto-Mute on Disconnect", "断连自动静音") }
    static var menuLockBuiltInMic: String { t("Keep Built-in Mic (Prevent HFP)", "锁定内置麦克风（防变糊）") }
    static var menuLockBuiltInMicUnavailable: String {
        t("Keep Built-in Mic (No Built-in Mic)", "锁定内置麦克风（未检测到内置麦）")
    }
    static func menuMeetingAutoVolume(normal: Float?, meeting: Float?) -> String {
        if let n = normal, let m = meeting {
            let np = Int(round(n * 100))
            let mp = Int(round(m * 100))
            return t("Auto Meeting Volume (\(np)% ↔ \(mp)%)", "会议自动调音量（\(np)% ↔ \(mp)%）")
        } else if let n = normal {
            let np = Int(round(n * 100))
            return t("Auto Meeting Volume (Media \(np)%)", "会议自动调音量（平时 \(np)%）")
        } else if let m = meeting {
            let mp = Int(round(m * 100))
            return t("Auto Meeting Volume (Meeting \(mp)%)", "会议自动调音量（会议 \(mp)%）")
        }
        return t("Auto Meeting Volume", "会议自动调音量")
    }

    static var menuSettings: String { t("Settings", "设置") }
    static var sectionMenuBarDisplay: String { t("Menu Bar Display", "状态栏显示") }
    static var modeIconAndStatus: String { t("Icon + Status", "图标 + 状态") }
    static var modeIconAndName: String { t("Icon + Device Name", "图标 + 设备名") }
    static var modeIconOnly: String { t("Icon Only", "仅图标") }
    static var menuShowBattery: String { t("Show Battery Percentage", "显示耳机电量") }
    static var menuResetLearnedVolumes: String { t("Reset Learned Volumes", "重置已记忆音量") }

    static var sectionBluetoothDevices: String { t("Bluetooth Devices", "蓝牙设备") }
    static func menuDisconnect(_ name: String) -> String { t("Disconnect \(name)", "断开 \(name)") }

    static var menuLaunchAtLogin: String { t("Launch at Login", "开机自动启动") }
    static var menuOpenBTSettings: String { t("Open Bluetooth Settings…", "打开系统蓝牙设置…") }
    static func menuVersion(_ ver: String) -> String { "BudBar v\(ver)" }
    static var menuQuit: String { t("Quit BudBar", "退出") }
}

// MARK: - Display Mode

enum DisplayMode: String {
    case iconAndStatus = "iconAndStatus"
    case iconAndName = "iconAndName"
    case iconOnly = "iconOnly"
}

// MARK: - Audio Device Model

struct AudioDeviceInfo: Equatable {
    let id: AudioDeviceID
    let uid: String
    let name: String
    let transportType: UInt32
    let dataSource: UInt32 // FourCC e.g. 'ispk' or 'hdpn'

    private static let fourCCInternalSpeaker: UInt32 = 0x6973706B // 'ispk'
    private static let fourCCHeadphones: UInt32 = 0x6864706E      // 'hdpn'

    var isBluetooth: Bool {
        transportType == kAudioDeviceTransportTypeBluetooth ||
        transportType == kAudioDeviceTransportTypeBluetoothLE
    }

    var isBuiltIn: Bool {
        transportType == kAudioDeviceTransportTypeBuiltIn
    }

    var isBuiltInWiredHeadphones: Bool {
        guard isBuiltIn else { return false }
        if dataSource == Self.fourCCHeadphones { return true }
        if dataSource == Self.fourCCInternalSpeaker { return false }
        let lower = name.lowercased()
        return lower.contains("headphone") || lower.contains("耳机")
    }

    var isBuiltInSpeaker: Bool {
        isBuiltIn && !isBuiltInWiredHeadphones
    }

    var transportLabel: String {
        if isBuiltInWiredHeadphones { return L10n.transportWiredHeadphones }
        switch transportType {
        case kAudioDeviceTransportTypeBluetooth, kAudioDeviceTransportTypeBluetoothLE:
            return L10n.transportBluetooth
        case kAudioDeviceTransportTypeBuiltIn:
            return L10n.transportBuiltIn
        case kAudioDeviceTransportTypeUSB:
            return L10n.transportUSB
        case kAudioDeviceTransportTypeHDMI, kAudioDeviceTransportTypeDisplayPort:
            return L10n.transportDisplay
        case kAudioDeviceTransportTypeAirPlay:
            return L10n.transportAirPlay
        case kAudioDeviceTransportTypeVirtual, kAudioDeviceTransportTypeAggregate:
            return L10n.transportVirtual
        default:
            return L10n.transportExternal
        }
    }

    var shortName: String {
        if isBuiltInSpeaker { return L10n.shortSpeakers }
        if isBuiltInWiredHeadphones { return L10n.transportWiredHeadphones }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count <= 14 { return trimmed }
        let idx = trimmed.index(trimmed.startIndex, offsetBy: 13)
        return String(trimmed[..<idx]) + "…"
    }
}

// MARK: - Bluetooth Device Model

struct BluetoothDeviceSnapshot: Equatable {
    let name: String
    let address: String
    let isConnected: Bool
    let minorType: String?
    let batteryMain: String?
    let batteryLeft: String?
    let batteryRight: String?
    let batteryCase: String?

    var isAudioType: Bool {
        guard let t = minorType?.lowercased() else { return false }
        return t.contains("headphone") || t.contains("headset") ||
               t.contains("speaker") || t.contains("audio") || t.contains("earbud")
    }

    var batteryShortText: String? {
        if let main = batteryMain, !main.isEmpty {
            return main
        }
        let lVal = Self.parsePercent(batteryLeft)
        let rVal = Self.parsePercent(batteryRight)
        if let l = lVal, let r = rVal {
            return "\(min(l, r))%"
        }
        if let l = lVal { return "\(l)%" }
        if let r = rVal { return "\(r)%" }
        return nil
    }

    var batteryDetailText: String? {
        if let main = batteryMain, !main.isEmpty {
            return L10n.batteryMain(main)
        }
        var parts: [String] = []
        if let l = batteryLeft, !l.isEmpty { parts.append(L10n.batteryLeft(l)) }
        if let r = batteryRight, !r.isEmpty { parts.append(L10n.batteryRight(r)) }
        if let c = batteryCase, !c.isEmpty { parts.append(L10n.batteryCase(c)) }
        return parts.isEmpty ? nil : parts.joined(separator: " / ")
    }

    var isLowBattery: Bool {
        if let v = Self.parsePercent(batteryShortText) {
            return v <= 20
        }
        return false
    }

    private static func parsePercent(_ text: String?) -> Int? {
        guard let text = text else { return nil }
        let digits = text.filter { $0.isNumber }
        return Int(digits)
    }
}

struct BluetoothSnapshot {
    let isControllerOn: Bool
    let devices: [BluetoothDeviceSnapshot]
}

// MARK: - Bluetooth Info Provider

final class BluetoothManager {
    private let bgQueue = DispatchQueue(label: "com.budbar.app.bt", qos: .utility)
    private let knownAudioKey = "KnownBluetoothAudioDevices"
    private var isFetching = false

    // Session-scoped battery cache per device address (cleared immediately on disconnect)
    private struct CachedBattery {
        let main: String?
        let left: String?
        let right: String?
        let caseLevel: String?
    }
    private var sessionBatteryCache: [String: CachedBattery] = [:]

    func knownAudioAddresses() -> [String: String] {
        UserDefaults.standard.dictionary(forKey: knownAudioKey) as? [String: String] ?? [:]
    }

    func rememberAudioDevice(address: String, name: String) {
        guard !address.isEmpty else { return }
        var map = knownAudioAddresses()
        if map[address] != name {
            map[address] = name
            UserDefaults.standard.set(map, forKey: knownAudioKey)
        }
    }

    func fetchSnapshot(completion: @escaping (BluetoothSnapshot) -> Void) {
        bgQueue.async { [weak self] in
            guard let self = self else { return }
            if self.isFetching { return }
            self.isFetching = true
            defer { self.isFetching = false }

            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/sbin/system_profiler")
            process.arguments = ["SPBluetoothDataType", "-json"]

            let outPipe = Pipe()
            process.standardOutput = outPipe
            process.standardError = Pipe()

            do {
                try process.run()
                let data = outPipe.fileHandleForReading.readDataToEndOfFile()
                process.waitUntilExit()
                let powerSourceBatteries = Self.readIOPSBatteryLevels()
                var snapshot = Self.parseJSON(data)
                snapshot = self.enrichAndCacheBattery(snapshot: snapshot, iopsBatteries: powerSourceBatteries)
                for dev in snapshot.devices where dev.isAudioType {
                    self.rememberAudioDevice(address: dev.address, name: dev.name)
                }
                DispatchQueue.main.async {
                    completion(snapshot)
                }
            } catch {
                // Keep previous snapshot silently
            }
        }
    }

    private static func parseJSON(_ data: Data) -> BluetoothSnapshot {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let list = root["SPBluetoothDataType"] as? [[String: Any]],
              let first = list.first else {
            return BluetoothSnapshot(isControllerOn: true, devices: [])
        }

        var isOn = true
        if let ctrl = first["controller_properties"] as? [String: Any],
           let state = ctrl["controller_state"] as? String {
            isOn = (state == "attrib_on")
        }

        var result: [BluetoothDeviceSnapshot] = []

        func appendDevices(from key: String, connected: Bool) {
            guard let arr = first[key] as? [[String: Any]] else { return }
            for entry in arr {
                for (name, rawVal) in entry {
                    guard let info = rawVal as? [String: Any] else { continue }
                    let address = (info["device_address"] as? String) ?? ""
                    let minorType = info["device_minorType"] as? String
                    let bMain = info["device_batteryLevelMain"] as? String
                    let bLeft = info["device_batteryLevelLeft"] as? String
                    let bRight = info["device_batteryLevelRight"] as? String
                    let bCase = info["device_batteryLevelCase"] as? String
                    result.append(BluetoothDeviceSnapshot(
                        name: name,
                        address: address,
                        isConnected: connected,
                        minorType: minorType,
                        batteryMain: bMain,
                        batteryLeft: bLeft,
                        batteryRight: bRight,
                        batteryCase: bCase
                    ))
                }
            }
        }

        appendDevices(from: "device_connected", connected: true)
        appendDevices(from: "device_not_connected", connected: false)

        return BluetoothSnapshot(isControllerOn: isOn, devices: result)
    }

    /// Secondary zero-permission battery source via IOKit Power Sources (covers Bluetooth accessories/AirPods)
    private static func readIOPSBatteryLevels() -> [String: String] {
        guard let blob = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let list = IOPSCopyPowerSourcesList(blob)?.takeRetainedValue() as? [CFTypeRef] else {
            return [:]
        }
        var map: [String: String] = [:]
        for item in list {
            guard let desc = IOPSGetPowerSourceDescription(blob, item)?.takeUnretainedValue() as? [String: Any],
                  let name = desc[kIOPSNameKey as String] as? String,
                  let capacity = desc[kIOPSCurrentCapacityKey as String] as? Int else {
                continue
            }
            if let type = desc[kIOPSTypeKey as String] as? String,
               type == kIOPSInternalBatteryType as String {
                continue
            }
            map[name.lowercased()] = "\(capacity)%"
        }
        return map
    }

    /// Merge IOKit Power Source battery + preserve last known battery during an active connection
    /// so transient empty fields from system_profiler never wipe out the battery readout.
    private func enrichAndCacheBattery(
        snapshot: BluetoothSnapshot,
        iopsBatteries: [String: String]
    ) -> BluetoothSnapshot {
        var enriched: [BluetoothDeviceSnapshot] = []
        let connectedAddresses = Set(snapshot.devices.filter { $0.isConnected }.map { $0.address })

        // Clear cached battery for devices that are no longer connected
        sessionBatteryCache = sessionBatteryCache.filter { connectedAddresses.contains($0.key) }

        for dev in snapshot.devices {
            guard dev.isConnected else {
                enriched.append(dev)
                continue
            }

            var bMain = dev.batteryMain
            var bLeft = dev.batteryLeft
            var bRight = dev.batteryRight
            var bCase = dev.batteryCase

            // Fallback 1: check IOKit Power Sources by device name
            if bMain == nil && bLeft == nil && bRight == nil {
                let lowerName = dev.name.lowercased()
                if let exact = iopsBatteries[lowerName] {
                    bMain = exact
                } else if let partial = iopsBatteries.first(where: { $0.key.contains(lowerName) || lowerName.contains($0.key) })?.value {
                    bMain = partial
                }
            }

            // Update or reuse active-connection cache
            if bMain != nil || bLeft != nil || bRight != nil || bCase != nil {
                sessionBatteryCache[dev.address] = CachedBattery(main: bMain, left: bLeft, right: bRight, caseLevel: bCase)
            } else if let cached = sessionBatteryCache[dev.address] {
                bMain = cached.main
                bLeft = cached.left
                bRight = cached.right
                bCase = cached.caseLevel
            }

            enriched.append(BluetoothDeviceSnapshot(
                name: dev.name,
                address: dev.address,
                isConnected: dev.isConnected,
                minorType: dev.minorType,
                batteryMain: bMain,
                batteryLeft: bLeft,
                batteryRight: bRight,
                batteryCase: bCase
            ))
        }

        return BluetoothSnapshot(isControllerOn: snapshot.isControllerOn, devices: enriched)
    }

    /// Connect or disconnect a single paired Bluetooth device via IOBluetooth.
    /// NEVER toggles system Bluetooth master power.
    func setDeviceConnection(address: String, connect: Bool, completion: @escaping (Bool) -> Void) {
        bgQueue.async {
            let normalized = address.replacingOccurrences(of: ":", with: "-")
            guard let device = IOBluetoothDevice(addressString: normalized) ??
                               IOBluetoothDevice(addressString: address) else {
                DispatchQueue.main.async { completion(false) }
                return
            }

            let status: IOReturn = connect ? device.openConnection() : device.closeConnection()
            DispatchQueue.main.async {
                completion(status == kIOReturnSuccess)
            }
        }
    }
}

// MARK: - CoreAudio Monitor

final class AudioMonitor {
    private var onAudioChange: () -> Void
    private var onInputChange: () -> Void
    private var onMuteChange: () -> Void
    private var onVolumeChange: () -> Void
    private var onMicRunningChange: () -> Void
    private let queue = DispatchQueue.main

    private var defaultOutListener: AudioObjectPropertyListenerBlock?
    private var defaultInListener: AudioObjectPropertyListenerBlock?
    private var devicesListener: AudioObjectPropertyListenerBlock?
    private var processListListener: AudioObjectPropertyListenerBlock?

    private var watchedOutputDeviceID: AudioDeviceID = kAudioObjectUnknown
    private var dataSourceListener: AudioObjectPropertyListenerBlock?
    private var muteListener: AudioObjectPropertyListenerBlock?
    private var outputRunningListener: AudioObjectPropertyListenerBlock?
    private var volumeListener: AudioObjectPropertyListenerBlock?
    private var volumeListenerElement: UInt32 = kAudioObjectPropertyElementMain

    private var watchedInputRunningListeners: [(AudioDeviceID, AudioObjectPropertyListenerBlock)] = []

    init(
        onAudioChange: @escaping () -> Void,
        onInputChange: @escaping () -> Void,
        onMuteChange: @escaping () -> Void,
        onVolumeChange: @escaping () -> Void,
        onMicRunningChange: @escaping () -> Void
    ) {
        self.onAudioChange = onAudioChange
        self.onInputChange = onInputChange
        self.onMuteChange = onMuteChange
        self.onVolumeChange = onVolumeChange
        self.onMicRunningChange = onMicRunningChange
        startListening()
        attachOutputDeviceListeners(to: getDefaultOutputDeviceID())
        attachInputRunningListeners()
    }

    deinit {
        stopListening()
    }

    func getDefaultOutputDeviceID() -> AudioDeviceID? {
        getSystemDeviceID(selector: kAudioHardwarePropertyDefaultOutputDevice)
    }

    func getDefaultInputDeviceID() -> AudioDeviceID? {
        getSystemDeviceID(selector: kAudioHardwarePropertyDefaultInputDevice)
    }

    private func getSystemDeviceID(selector: AudioObjectPropertySelector) -> AudioDeviceID? {
        var deviceID = AudioDeviceID(0)
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        var address = AudioObjectPropertyAddress(
            mSelector: selector,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        let status = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &address,
            0,
            nil,
            &size,
            &deviceID
        )
        guard status == noErr, deviceID != kAudioObjectUnknown else { return nil }
        return deviceID
    }

    @discardableResult
    func setDefaultOutputDevice(id: AudioDeviceID) -> Bool {
        var deviceID = id
        let size = UInt32(MemoryLayout<AudioDeviceID>.size)

        var outAddr = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        let status = AudioObjectSetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &outAddr,
            0,
            nil,
            size,
            &deviceID
        )

        var sysAddr = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultSystemOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        _ = AudioObjectSetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &sysAddr,
            0,
            nil,
            size,
            &deviceID
        )

        return status == noErr
    }

    @discardableResult
    func setDefaultInputDevice(id: AudioDeviceID) -> Bool {
        var deviceID = id
        let size = UInt32(MemoryLayout<AudioDeviceID>.size)
        var inAddr = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultInputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        return AudioObjectSetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &inAddr,
            0,
            nil,
            size,
            &deviceID
        ) == noErr
    }

    func isDeviceMuted(id: AudioDeviceID) -> Bool {
        for elem: UInt32 in [kAudioObjectPropertyElementMain, 1] {
            var addr = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyMute,
                mScope: kAudioDevicePropertyScopeOutput,
                mElement: elem
            )
            guard AudioObjectHasProperty(id, &addr) else { continue }
            var muted: UInt32 = 0
            var size = UInt32(MemoryLayout<UInt32>.size)
            if AudioObjectGetPropertyData(id, &addr, 0, nil, &size, &muted) == noErr {
                return muted != 0
            }
        }
        return false
    }

    @discardableResult
    func setDeviceMuted(id: AudioDeviceID, muted: Bool) -> Bool {
        var value: UInt32 = muted ? 1 : 0
        let size = UInt32(MemoryLayout<UInt32>.size)
        var success = false

        var mainAddr = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyMute,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        if AudioObjectHasProperty(id, &mainAddr) {
            var settable: DarwinBoolean = false
            AudioObjectIsPropertySettable(id, &mainAddr, &settable)
            if settable.boolValue && AudioObjectSetPropertyData(id, &mainAddr, 0, nil, size, &value) == noErr {
                success = true
            }
        }

        if !success {
            for ch: UInt32 in [1, 2] {
                var chAddr = AudioObjectPropertyAddress(
                    mSelector: kAudioDevicePropertyMute,
                    mScope: kAudioDevicePropertyScopeOutput,
                    mElement: ch
                )
                guard AudioObjectHasProperty(id, &chAddr) else { continue }
                var settable: DarwinBoolean = false
                AudioObjectIsPropertySettable(id, &chAddr, &settable)
                if settable.boolValue && AudioObjectSetPropertyData(id, &chAddr, 0, nil, size, &value) == noErr {
                    success = true
                }
            }
        }

        return success
    }

    // MARK: Volume Control & Mic Running Detection

    func getDeviceVolume(id: AudioDeviceID) -> Float? {
        var mainAddr = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        if AudioObjectHasProperty(id, &mainAddr) {
            var val: Float32 = 0
            var size = UInt32(MemoryLayout<Float32>.size)
            if AudioObjectGetPropertyData(id, &mainAddr, 0, nil, &size, &val) == noErr {
                return val
            }
        }

        var channelVals: [Float] = []
        for ch: UInt32 in [1, 2] {
            var chAddr = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyVolumeScalar,
                mScope: kAudioDevicePropertyScopeOutput,
                mElement: ch
            )
            guard AudioObjectHasProperty(id, &chAddr) else { continue }
            var val: Float32 = 0
            var size = UInt32(MemoryLayout<Float32>.size)
            if AudioObjectGetPropertyData(id, &chAddr, 0, nil, &size, &val) == noErr {
                channelVals.append(val)
            }
        }
        guard !channelVals.isEmpty else { return nil }
        return channelVals.reduce(0, +) / Float(channelVals.count)
    }

    @discardableResult
    func setDeviceVolume(id: AudioDeviceID, scalar: Float) -> Bool {
        var clamped = Float32(max(0.0, min(1.0, scalar)))
        let size = UInt32(MemoryLayout<Float32>.size)
        var success = false

        var mainAddr = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        if AudioObjectHasProperty(id, &mainAddr) {
            var settable: DarwinBoolean = false
            AudioObjectIsPropertySettable(id, &mainAddr, &settable)
            if settable.boolValue && AudioObjectSetPropertyData(id, &mainAddr, 0, nil, size, &clamped) == noErr {
                success = true
            }
        }

        if !success {
            for ch: UInt32 in [1, 2] {
                var chAddr = AudioObjectPropertyAddress(
                    mSelector: kAudioDevicePropertyVolumeScalar,
                    mScope: kAudioDevicePropertyScopeOutput,
                    mElement: ch
                )
                guard AudioObjectHasProperty(id, &chAddr) else { continue }
                var settable: DarwinBoolean = false
                AudioObjectIsPropertySettable(id, &chAddr, &settable)
                if settable.boolValue && AudioObjectSetPropertyData(id, &chAddr, 0, nil, size, &clamped) == noErr {
                    success = true
                }
            }
        }
        return success
    }

    /// Detects a genuine two-way voice/video meeting rather than voice dictation:
    /// checks CoreAudio's per-process audio list for any single app (grouped by root bundle ID)
    /// that simultaneously runs BOTH audio input AND audio output.
    func isBidirectionalMeetingActive() -> Bool {
        guard #available(macOS 14.2, *) else {
            return isAnyInputDeviceRunning()
        }

        var addr = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyProcessObjectList,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(
            AudioObjectID(kAudioObjectSystemObject),
            &addr,
            0,
            nil,
            &size
        ) == noErr, size > 0 else {
            return false
        }

        let count = Int(size) / MemoryLayout<AudioObjectID>.size
        var processIDs = [AudioObjectID](repeating: 0, count: count)
        guard AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &addr,
            0,
            nil,
            &size,
            &processIDs
        ) == noErr else {
            return false
        }

        // Group active input/output flags by root app bundle ID (handles Electron/Chrome helper processes)
        var appStates: [String: (hasInput: Bool, hasOutput: Bool)] = [:]

        for procObj in processIDs {
            let isIn = getUInt32Property(
                deviceID: procObj,
                selector: kAudioProcessPropertyIsRunningInput,
                scope: kAudioObjectPropertyScopeGlobal
            ) != 0
            let isOut = getUInt32Property(
                deviceID: procObj,
                selector: kAudioProcessPropertyIsRunningOutput,
                scope: kAudioObjectPropertyScopeGlobal
            ) != 0

            guard isIn || isOut else { continue }

            let rawBundle = getStringProperty(deviceID: procObj, selector: kAudioProcessPropertyBundleID) ?? ""
            let key: String
            if !rawBundle.isEmpty {
                key = Self.normalizeRootBundleID(rawBundle)
            } else {
                var pid: pid_t = 0
                var pidSize = UInt32(MemoryLayout<pid_t>.size)
                var pidAddr = AudioObjectPropertyAddress(
                    mSelector: kAudioProcessPropertyPID,
                    mScope: kAudioObjectPropertyScopeGlobal,
                    mElement: kAudioObjectPropertyElementMain
                )
                AudioObjectGetPropertyData(procObj, &pidAddr, 0, nil, &pidSize, &pid)
                key = "pid:\(pid)"
            }

            // Exclude pure system dictation / input-method processes even if they emit a brief chime
            let lowerKey = key.lowercased()
            if lowerKey.contains("dictation") ||
               lowerKey.contains("textinput") ||
               lowerKey.contains("inputmethod") ||
               lowerKey.contains("siri") {
                continue
            }

            var state = appStates[key] ?? (false, false)
            if isIn { state.hasInput = true }
            if isOut { state.hasOutput = true }
            appStates[key] = state
        }

        return appStates.values.contains(where: { $0.hasInput && $0.hasOutput })
    }

    private static func normalizeRootBundleID(_ bundleID: String) -> String {
        let lower = bundleID.lowercased()
        for marker in [".helper", ".renderer", ".gpu", ".utility", ".xpc", ".audio"] {
            if let range = lower.range(of: marker) {
                return String(bundleID[..<range.lowerBound])
            }
        }
        return bundleID
    }

    func isAnyInputDeviceRunning() -> Bool {
        for input in getAllInputDevices() {
            var running: UInt32 = 0
            var size = UInt32(MemoryLayout<UInt32>.size)
            var addr = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyDeviceIsRunningSomewhere,
                mScope: kAudioObjectPropertyScopeGlobal,
                mElement: kAudioObjectPropertyElementMain
            )
            if AudioObjectHasProperty(input.id, &addr),
               AudioObjectGetPropertyData(input.id, &addr, 0, nil, &size, &running) == noErr,
               running != 0 {
                return true
            }
        }
        return false
    }

    func getAllOutputDevices() -> [AudioDeviceInfo] {
        enumerateDevices(scope: kAudioDevicePropertyScopeOutput)
    }

    func getAllInputDevices() -> [AudioDeviceInfo] {
        enumerateDevices(scope: kAudioDevicePropertyScopeInput)
    }

    private func enumerateDevices(scope: AudioObjectPropertyScope) -> [AudioDeviceInfo] {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var dataSize: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(
            AudioObjectID(kAudioObjectSystemObject),
            &address,
            0,
            nil,
            &dataSize
        ) == noErr, dataSize > 0 else {
            return []
        }

        let count = Int(dataSize) / MemoryLayout<AudioDeviceID>.size
        var deviceIDs = [AudioDeviceID](repeating: 0, count: count)
        guard AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &address,
            0,
            nil,
            &dataSize,
            &deviceIDs
        ) == noErr else {
            return []
        }

        return deviceIDs.compactMap { id -> AudioDeviceInfo? in
            guard hasStreams(deviceID: id, scope: scope) else { return nil }
            guard let name = getStringProperty(deviceID: id, selector: kAudioObjectPropertyName) else {
                return nil
            }
            let uid = getStringProperty(deviceID: id, selector: kAudioDevicePropertyDeviceUID) ?? "\(id)"
            let transport = getUInt32Property(
                deviceID: id,
                selector: kAudioDevicePropertyTransportType,
                scope: kAudioObjectPropertyScopeGlobal
            )
            let dataSource = getUInt32Property(
                deviceID: id,
                selector: kAudioDevicePropertyDataSource,
                scope: scope
            )
            return AudioDeviceInfo(
                id: id,
                uid: uid,
                name: name,
                transportType: transport,
                dataSource: dataSource
            )
        }
    }

    private func hasStreams(deviceID: AudioDeviceID, scope: AudioObjectPropertyScope) -> Bool {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyStreamConfiguration,
            mScope: scope,
            mElement: kAudioObjectPropertyElementMain
        )
        var dataSize: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(deviceID, &address, 0, nil, &dataSize) == noErr,
              dataSize > 0 else {
            return false
        }

        let rawPtr = UnsafeMutableRawPointer.allocate(
            byteCount: Int(dataSize),
            alignment: MemoryLayout<AudioBufferList>.alignment
        )
        defer { rawPtr.deallocate() }

        guard AudioObjectGetPropertyData(deviceID, &address, 0, nil, &dataSize, rawPtr) == noErr else {
            return false
        }

        let bufferList = UnsafeMutableAudioBufferListPointer(rawPtr.assumingMemoryBound(to: AudioBufferList.self))
        var channels: UInt32 = 0
        for buf in bufferList {
            channels += buf.mNumberChannels
        }
        return channels > 0
    }

    private func getStringProperty(deviceID: AudioDeviceID, selector: AudioObjectPropertySelector) -> String? {
        var address = AudioObjectPropertyAddress(
            mSelector: selector,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var unmanagedString: Unmanaged<CFString>?
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        let status = AudioObjectGetPropertyData(deviceID, &address, 0, nil, &size, &unmanagedString)
        guard status == noErr, let cfStr = unmanagedString?.takeRetainedValue() else {
            return nil
        }
        return cfStr as String
    }

    private func getUInt32Property(
        deviceID: AudioDeviceID,
        selector: AudioObjectPropertySelector,
        scope: AudioObjectPropertyScope
    ) -> UInt32 {
        var value: UInt32 = 0
        var size = UInt32(MemoryLayout<UInt32>.size)
        var address = AudioObjectPropertyAddress(
            mSelector: selector,
            mScope: scope,
            mElement: kAudioObjectPropertyElementMain
        )
        let status = AudioObjectGetPropertyData(deviceID, &address, 0, nil, &size, &value)
        return status == noErr ? value : 0
    }

    private func attachOutputDeviceListeners(to deviceID: AudioDeviceID?) {
        detachOutputDeviceListeners()
        guard let deviceID = deviceID, deviceID != kAudioObjectUnknown else { return }
        watchedOutputDeviceID = deviceID

        var dsAddr = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyDataSource,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        if AudioObjectHasProperty(deviceID, &dsAddr) {
            let block: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
                self?.onAudioChange()
            }
            if AudioObjectAddPropertyListenerBlock(deviceID, &dsAddr, queue, block) == noErr {
                dataSourceListener = block
            }
        }

        var muteAddr = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyMute,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        if AudioObjectHasProperty(deviceID, &muteAddr) {
            let block: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
                self?.onMuteChange()
            }
            if AudioObjectAddPropertyListenerBlock(deviceID, &muteAddr, queue, block) == noErr {
                muteListener = block
            }
        }

        var outRunAddr = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyDeviceIsRunningSomewhere,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        if AudioObjectHasProperty(deviceID, &outRunAddr) {
            let block: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
                self?.onMicRunningChange()
            }
            if AudioObjectAddPropertyListenerBlock(deviceID, &outRunAddr, queue, block) == noErr {
                outputRunningListener = block
            }
        }

        // Watch volume on master element 0 if present, otherwise channel 1 (e.g. Bluetooth A2DP headphones)
        for elem: UInt32 in [kAudioObjectPropertyElementMain, 1] {
            var volAddr = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyVolumeScalar,
                mScope: kAudioDevicePropertyScopeOutput,
                mElement: elem
            )
            if AudioObjectHasProperty(deviceID, &volAddr) {
                let block: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
                    self?.onVolumeChange()
                }
                if AudioObjectAddPropertyListenerBlock(deviceID, &volAddr, queue, block) == noErr {
                    volumeListener = block
                    volumeListenerElement = elem
                    break
                }
            }
        }
    }

    private func detachOutputDeviceListeners() {
        guard watchedOutputDeviceID != kAudioObjectUnknown else { return }
        if let block = dataSourceListener {
            var addr = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyDataSource,
                mScope: kAudioDevicePropertyScopeOutput,
                mElement: kAudioObjectPropertyElementMain
            )
            AudioObjectRemovePropertyListenerBlock(watchedOutputDeviceID, &addr, queue, block)
            dataSourceListener = nil
        }
        if let block = muteListener {
            var addr = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyMute,
                mScope: kAudioDevicePropertyScopeOutput,
                mElement: kAudioObjectPropertyElementMain
            )
            AudioObjectRemovePropertyListenerBlock(watchedOutputDeviceID, &addr, queue, block)
            muteListener = nil
        }
        if let block = outputRunningListener {
            var addr = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyDeviceIsRunningSomewhere,
                mScope: kAudioObjectPropertyScopeGlobal,
                mElement: kAudioObjectPropertyElementMain
            )
            AudioObjectRemovePropertyListenerBlock(watchedOutputDeviceID, &addr, queue, block)
            outputRunningListener = nil
        }
        if let block = volumeListener {
            var addr = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyVolumeScalar,
                mScope: kAudioDevicePropertyScopeOutput,
                mElement: volumeListenerElement
            )
            AudioObjectRemovePropertyListenerBlock(watchedOutputDeviceID, &addr, queue, block)
            volumeListener = nil
        }
        watchedOutputDeviceID = kAudioObjectUnknown
    }

    private func attachInputRunningListeners() {
        detachInputRunningListeners()
        for input in getAllInputDevices() {
            var addr = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyDeviceIsRunningSomewhere,
                mScope: kAudioObjectPropertyScopeGlobal,
                mElement: kAudioObjectPropertyElementMain
            )
            guard AudioObjectHasProperty(input.id, &addr) else { continue }
            let block: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
                self?.onMicRunningChange()
            }
            if AudioObjectAddPropertyListenerBlock(input.id, &addr, queue, block) == noErr {
                watchedInputRunningListeners.append((input.id, block))
            }
        }
    }

    private func detachInputRunningListeners() {
        for (devID, block) in watchedInputRunningListeners {
            var addr = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyDeviceIsRunningSomewhere,
                mScope: kAudioObjectPropertyScopeGlobal,
                mElement: kAudioObjectPropertyElementMain
            )
            AudioObjectRemovePropertyListenerBlock(devID, &addr, queue, block)
        }
        watchedInputRunningListeners.removeAll()
    }

    private func startListening() {
        var defaultOutAddr = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        let outBlock: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
            guard let self = self else { return }
            self.attachOutputDeviceListeners(to: self.getDefaultOutputDeviceID())
            self.onAudioChange()
        }
        defaultOutListener = outBlock
        AudioObjectAddPropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &defaultOutAddr, queue, outBlock)

        var defaultInAddr = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultInputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        let inBlock: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
            self?.onInputChange()
        }
        defaultInListener = inBlock
        AudioObjectAddPropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &defaultInAddr, queue, inBlock)

        var devicesAddr = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        let devBlock: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
            guard let self = self else { return }
            self.attachOutputDeviceListeners(to: self.getDefaultOutputDeviceID())
            self.attachInputRunningListeners()
            self.onAudioChange()
            self.onInputChange()
            self.onMicRunningChange()
        }
        devicesListener = devBlock
        AudioObjectAddPropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &devicesAddr, queue, devBlock)

        if #available(macOS 14.2, *) {
            var procAddr = AudioObjectPropertyAddress(
                mSelector: kAudioHardwarePropertyProcessObjectList,
                mScope: kAudioObjectPropertyScopeGlobal,
                mElement: kAudioObjectPropertyElementMain
            )
            let procBlock: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
                self?.onMicRunningChange()
            }
            processListListener = procBlock
            AudioObjectAddPropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &procAddr, queue, procBlock)
        }
    }

    private func stopListening() {
        detachOutputDeviceListeners()
        detachInputRunningListeners()
        if #available(macOS 14.2, *), let block = processListListener {
            var addr = AudioObjectPropertyAddress(
                mSelector: kAudioHardwarePropertyProcessObjectList,
                mScope: kAudioObjectPropertyScopeGlobal,
                mElement: kAudioObjectPropertyElementMain
            )
            AudioObjectRemovePropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &addr, queue, block)
        }
        if let block = defaultOutListener {
            var addr = AudioObjectPropertyAddress(
                mSelector: kAudioHardwarePropertyDefaultOutputDevice,
                mScope: kAudioObjectPropertyScopeGlobal,
                mElement: kAudioObjectPropertyElementMain
            )
            AudioObjectRemovePropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &addr, queue, block)
        }
        if let block = defaultInListener {
            var addr = AudioObjectPropertyAddress(
                mSelector: kAudioHardwarePropertyDefaultInputDevice,
                mScope: kAudioObjectPropertyScopeGlobal,
                mElement: kAudioObjectPropertyElementMain
            )
            AudioObjectRemovePropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &addr, queue, block)
        }
        if let block = devicesListener {
            var addr = AudioObjectPropertyAddress(
                mSelector: kAudioHardwarePropertyDevices,
                mScope: kAudioObjectPropertyScopeGlobal,
                mElement: kAudioObjectPropertyElementMain
            )
            AudioObjectRemovePropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &addr, queue, block)
        }
    }
}

// MARK: - App Delegate

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private var audioMonitor: AudioMonitor!
    private let btManager = BluetoothManager()

    private var audioSafetyTimer: Timer?
    private var btBatteryTimer: Timer?
    private var btDebounceWorkItem: DispatchWorkItem?

    // UserDefaults Keys
    private let displayModeKey = "DisplayMode"
    private let showBatteryKey = "ShowBatteryInBar"
    private let autoMuteKey = "AutoMuteOnBTDisconnect"
    private let lockBuiltInMicKey = "LockBuiltInMic"
    private let meetingAutoVolumeKey = "MeetingAutoVolume"
    private let normalBTVolumeKey = "LearnedNormalBTVolume"
    private let meetingBTVolumeKey = "LearnedMeetingBTVolume"

    // Live State
    private var hasInitializedOutput = false
    private var currentOutput: AudioDeviceInfo?
    private var currentInput: AudioDeviceInfo?
    private var allOutputs: [AudioDeviceInfo] = []
    private var allInputs: [AudioDeviceInfo] = []
    private var isCurrentOutputMuted: Bool = false
    private var wasAutoMutedByDisconnect: Bool = false
    private var btSnapshot = BluetoothSnapshot(isControllerOn: true, devices: [])

    // Meeting Auto-Volume State Machine
    private var isInMeeting: Bool = false
    private var meetingDebounceWorkItem: DispatchWorkItem?
    private var volumeRampTimer: Timer?
    private var ignoreVolumeCallbacksUntil: Date = .distantPast
    private let maxAutoVolume: Float = 0.90

    // Guards
    private var suppressAutoMuteUntil: Date?
    private var lastMicLockTime: Date = .distantPast
    private var connectingDeviceName: String?

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
    }

    // MARK: Preferences

    private var displayMode: DisplayMode {
        get {
            if let raw = UserDefaults.standard.string(forKey: displayModeKey),
               let mode = DisplayMode(rawValue: raw) {
                return mode
            }
            return .iconAndStatus
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: displayModeKey)
            updateStatusBar()
        }
    }

    private var showBatteryInBar: Bool {
        get {
            if UserDefaults.standard.object(forKey: showBatteryKey) == nil { return true }
            return UserDefaults.standard.bool(forKey: showBatteryKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: showBatteryKey)
            updateStatusBar()
        }
    }

    private var autoMuteOnDisconnect: Bool {
        get {
            if UserDefaults.standard.object(forKey: autoMuteKey) == nil { return true }
            return UserDefaults.standard.bool(forKey: autoMuteKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: autoMuteKey)
        }
    }

    private var lockBuiltInMic: Bool {
        get {
            if UserDefaults.standard.object(forKey: lockBuiltInMicKey) == nil { return true }
            return UserDefaults.standard.bool(forKey: lockBuiltInMicKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: lockBuiltInMicKey)
            if newValue {
                enforceMicLockIfNeeded()
            } else {
                restoreBluetoothMicIfAvailable()
            }
            updateStatusBar()
        }
    }

    private var meetingAutoVolume: Bool {
        get {
            if UserDefaults.standard.object(forKey: meetingAutoVolumeKey) == nil {
                // Default on only for macOS 14.2+ where bidirectional process audio detection avoids dictation false triggers
                if #available(macOS 14.2, *) {
                    return true
                }
                return false
            }
            return UserDefaults.standard.bool(forKey: meetingAutoVolumeKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: meetingAutoVolumeKey)
        }
    }

    private var learnedNormalBTVolume: Float? {
        get {
            guard UserDefaults.standard.object(forKey: normalBTVolumeKey) != nil else { return nil }
            let val = UserDefaults.standard.float(forKey: normalBTVolumeKey)
            return (val >= 0.01 && val <= 1.0) ? val : nil
        }
        set {
            if let v = newValue {
                UserDefaults.standard.set(max(0.01, min(1.0, v)), forKey: normalBTVolumeKey)
            } else {
                UserDefaults.standard.removeObject(forKey: normalBTVolumeKey)
            }
        }
    }

    private var learnedMeetingBTVolume: Float? {
        get {
            guard UserDefaults.standard.object(forKey: meetingBTVolumeKey) != nil else { return nil }
            let val = UserDefaults.standard.float(forKey: meetingBTVolumeKey)
            return (val >= 0.01 && val <= 1.0) ? val : nil
        }
        set {
            if let v = newValue {
                UserDefaults.standard.set(max(0.01, min(1.0, v)), forKey: meetingBTVolumeKey)
            } else {
                UserDefaults.standard.removeObject(forKey: meetingBTVolumeKey)
            }
        }
    }

    // MARK: Lifecycle

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let bundleID = Bundle.main.bundleIdentifier {
            let others = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
                .filter { $0.processIdentifier != ProcessInfo.processInfo.processIdentifier }
            if !others.isEmpty {
                NSApp.terminate(nil)
                return
            }
        }

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.autosaveName = "com.budbar.app.statusItem"

        // Use monospaced digits at native menu bar size to prevent jitter when battery % changes
        if let button = statusItem.button {
            let menuBarSize = NSFont.menuBarFont(ofSize: 0).pointSize
            button.font = NSFont.monospacedDigitSystemFont(ofSize: menuBarSize, weight: .regular)
        }

        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        audioMonitor = AudioMonitor(
            onAudioChange: { [weak self] in
                self?.refreshAudioState(allowAutoMute: true)
                self?.scheduleBluetoothSnapshotRefresh(delay: 0.8)
            },
            onInputChange: { [weak self] in
                self?.refreshInputState()
                self?.enforceMicLockIfNeeded()
            },
            onMuteChange: { [weak self] in
                self?.refreshMuteState()
            },
            onVolumeChange: { [weak self] in
                self?.handleOutputVolumeChanged()
            },
            onMicRunningChange: { [weak self] in
                self?.handleMicRunningStateChanged()
            }
        )

        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(handleWake),
            name: NSWorkspace.didWakeNotification,
            object: nil
        )

        audioSafetyTimer = Timer.scheduledTimer(withTimeInterval: 15.0, repeats: true) { [weak self] _ in
            self?.refreshAudioState(allowAutoMute: false)
            self?.refreshInputState()
            self?.handleMicRunningStateChanged()
        }

        // Only poll battery via system_profiler while a Bluetooth audio output is active
        btBatteryTimer = Timer.scheduledTimer(withTimeInterval: 60.0, repeats: true) { [weak self] _ in
            guard let self = self, self.currentOutput?.isBluetooth == true else { return }
            self.refreshBluetoothSnapshotNow()
        }

        refreshAudioState(allowAutoMute: false)
        hasInitializedOutput = true
        refreshInputState()
        enforceMicLockIfNeeded()
        initializeMeetingVolumeState()
        refreshBluetoothSnapshotNow()
    }

    @objc private func handleWake() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { [weak self] in
            self?.refreshAudioState(allowAutoMute: false)
            self?.refreshInputState()
            self?.enforceMicLockIfNeeded()
            if let self = self {
                self.isInMeeting = self.audioMonitor.isBidirectionalMeetingActive()
            }
            self?.refreshBluetoothSnapshotNow()
        }
    }

    // MARK: State Refresh

    private func refreshAudioState(allowAutoMute: Bool) {
        let previousOutput = currentOutput
        let outputs = audioMonitor.getAllOutputDevices()
        let defaultID = audioMonitor.getDefaultOutputDeviceID()
        let newOutput = outputs.first(where: { $0.id == defaultID })

        allOutputs = outputs
        currentOutput = newOutput

        if allowAutoMute && hasInitializedOutput && autoMuteOnDisconnect {
            let isSuppressed = (suppressAutoMuteUntil.map { Date() < $0 }) ?? false
            if !isSuppressed,
               let prev = previousOutput, prev.isBluetooth,
               let curr = newOutput, curr.isBuiltInSpeaker {
                if audioMonitor.setDeviceMuted(id: curr.id, muted: true) {
                    wasAutoMutedByDisconnect = true
                }
            }
        }

        if let curr = newOutput {
            isCurrentOutputMuted = audioMonitor.isDeviceMuted(id: curr.id)
            if !curr.isBuiltInSpeaker || !isCurrentOutputMuted {
                wasAutoMutedByDisconnect = false
            }
        } else {
            isCurrentOutputMuted = false
            wasAutoMutedByDisconnect = false
        }

        updateStatusBar()
    }

    private func refreshMuteState() {
        if let curr = currentOutput {
            isCurrentOutputMuted = audioMonitor.isDeviceMuted(id: curr.id)
            if !isCurrentOutputMuted {
                wasAutoMutedByDisconnect = false
            }
        } else {
            isCurrentOutputMuted = false
            wasAutoMutedByDisconnect = false
        }
        updateStatusBar()
    }

    private func refreshInputState() {
        let inputs = audioMonitor.getAllInputDevices()
        let defaultInID = audioMonitor.getDefaultInputDeviceID()
        allInputs = inputs
        currentInput = inputs.first(where: { $0.id == defaultInID })
    }

    private func enforceMicLockIfNeeded() {
        guard lockBuiltInMic else { return }
        refreshInputState()
        guard let currIn = currentInput, currIn.isBluetooth else { return }

        let now = Date()
        if now.timeIntervalSince(lastMicLockTime) < 0.25 { return }

        if let builtInMic = allInputs.first(where: { $0.isBuiltIn }) {
            lastMicLockTime = now
            if audioMonitor.setDefaultInputDevice(id: builtInMic.id) {
                currentInput = builtInMic
            }
        }
    }

    private func restoreBluetoothMicIfAvailable() {
        refreshInputState()
        guard let currIn = currentInput, currIn.isBuiltIn else { return }

        if let currOut = currentOutput, currOut.isBluetooth,
           let matchedBTIn = allInputs.first(where: { $0.isBluetooth && $0.name == currOut.name }) {
            if audioMonitor.setDefaultInputDevice(id: matchedBTIn.id) {
                currentInput = matchedBTIn
            }
            return
        }

        if let anyBTIn = allInputs.first(where: { $0.isBluetooth }) {
            if audioMonitor.setDefaultInputDevice(id: anyBTIn.id) {
                currentInput = anyBTIn
            }
        }
    }

    // MARK: Meeting Auto-Volume Learning & Smooth Transition

    private func initializeMeetingVolumeState() {
        let activeNow = audioMonitor.isBidirectionalMeetingActive()
        isInMeeting = activeNow

        // Silently seed initial volume baseline on first launch without jumping audio
        if let out = currentOutput, out.isBluetooth,
           !isCurrentOutputMuted,
           let vol = audioMonitor.getDeviceVolume(id: out.id), vol >= 0.05 {
            if activeNow {
                if learnedMeetingBTVolume == nil {
                    learnedMeetingBTVolume = vol
                }
            } else {
                if learnedNormalBTVolume == nil {
                    learnedNormalBTVolume = vol
                }
            }
        }
    }

    private func handleOutputVolumeChanged() {
        guard Date() >= ignoreVolumeCallbacksUntil else { return }
        guard let out = currentOutput, out.isBluetooth else { return }
        guard !isCurrentOutputMuted else { return }
        guard let vol = audioMonitor.getDeviceVolume(id: out.id), vol >= 0.02 else { return }

        if isInMeeting {
            learnedMeetingBTVolume = vol
        } else {
            learnedNormalBTVolume = vol
        }
    }

    private func handleMicRunningStateChanged() {
        let activeNow = audioMonitor.isBidirectionalMeetingActive()
        meetingDebounceWorkItem?.cancel()

        if activeNow == isInMeeting {
            return
        }

        // 3.0s debounce on both enter & exit: filters brief notification chimes and brief call reconnects
        let delay: TimeInterval = 3.0
        let work = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            let stillSame = (self.audioMonitor.isBidirectionalMeetingActive() == activeNow)
            guard stillSame, self.isInMeeting != activeNow else { return }
            self.transitionMeetingState(enteringMeeting: activeNow)
        }
        meetingDebounceWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    private func transitionMeetingState(enteringMeeting: Bool) {
        isInMeeting = enteringMeeting
        updateStatusBar()

        guard meetingAutoVolume else { return }
        guard let out = currentOutput, out.isBluetooth else { return }
        guard !isCurrentOutputMuted else { return }
        guard let currentVol = audioMonitor.getDeviceVolume(id: out.id) else { return }

        if enteringMeeting {
            // Snapshot current media volume right before boosting for the meeting
            if currentVol >= 0.02 {
                learnedNormalBTVolume = currentVol
            }
            let targetVol: Float
            if let learned = learnedMeetingBTVolume {
                targetVol = min(learned, maxAutoVolume)
            } else {
                targetVol = min(currentVol + 0.18, 0.85)
            }
            if abs(targetVol - currentVol) >= 0.02 {
                rampBluetoothVolume(deviceID: out.id, from: currentVol, to: targetVol)
            }
        } else {
            // Restore remembered normal media volume after meeting ends
            guard let learnedNormal = learnedNormalBTVolume else { return }
            let targetVol = min(learnedNormal, maxAutoVolume)
            if abs(targetVol - currentVol) >= 0.02 {
                rampBluetoothVolume(deviceID: out.id, from: currentVol, to: targetVol)
            }
        }
    }

    private func rampBluetoothVolume(deviceID: AudioDeviceID, from startVol: Float, to targetVol: Float) {
        volumeRampTimer?.invalidate()
        let totalSteps = 6
        var step = 0
        ignoreVolumeCallbacksUntil = Date().addingTimeInterval(0.9)

        volumeRampTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            // Abort if output switched away from this Bluetooth device or got muted
            guard self.currentOutput?.id == deviceID,
                  self.currentOutput?.isBluetooth == true,
                  !self.isCurrentOutputMuted else {
                timer.invalidate()
                self.volumeRampTimer = nil
                return
            }

            step += 1
            let progress = Float(step) / Float(totalSteps)
            let nextVol = startVol + (targetVol - startVol) * progress
            self.ignoreVolumeCallbacksUntil = Date().addingTimeInterval(0.55)
            self.audioMonitor.setDeviceVolume(id: deviceID, scalar: nextVol)

            if step >= totalSteps {
                timer.invalidate()
                self.volumeRampTimer = nil
            }
        }
    }

    private func scheduleBluetoothSnapshotRefresh(delay: TimeInterval) {
        btDebounceWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in
            self?.refreshBluetoothSnapshotNow(retryIfMissingBattery: true)
        }
        btDebounceWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
    }

    private func refreshBluetoothSnapshotNow(retryIfMissingBattery: Bool = false) {
        btManager.fetchSnapshot { [weak self] snapshot in
            guard let self = self else { return }
            self.btSnapshot = snapshot
            self.updateStatusBar()

            // If a Bluetooth audio device just connected and battery hasn't arrived yet, do one gentle follow-up check
            if retryIfMissingBattery,
               let out = self.currentOutput, out.isBluetooth,
               self.matchedBluetoothSnapshot(for: out)?.batteryShortText == nil {
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) { [weak self] in
                    self?.refreshBluetoothSnapshotNow(retryIfMissingBattery: false)
                }
            }
        }
    }

    private func matchedBluetoothSnapshot(for device: AudioDeviceInfo?) -> BluetoothDeviceSnapshot? {
        guard let device = device, device.isBluetooth else { return nil }
        if let exact = btSnapshot.devices.first(where: { $0.isConnected && $0.name == device.name }) {
            return exact
        }
        return btSnapshot.devices.first(where: {
            $0.isConnected && ($0.name.localizedCaseInsensitiveContains(device.name) ||
                               device.name.localizedCaseInsensitiveContains($0.name))
        })
    }

    // MARK: Status Bar Rendering (Clear 3-Color Semantics)

    private func updateStatusBar() {
        guard let button = statusItem.button else { return }

        let output = currentOutput
        let btInfo = matchedBluetoothSnapshot(for: output)
        let batteryShort = showBatteryInBar ? btInfo?.batteryShortText : nil

        let dotColor: NSColor
        let symbolName: String
        let statusText: String
        var tooltipLines: [String] = []

        if let connecting = connectingDeviceName {
            dotColor = .systemBlue
            symbolName = "headphones"
            statusText = L10n.connecting
            tooltipLines.append(L10n.tooltipConnecting(connecting))
        } else if let output = output {
            if output.isBluetooth {
                // Green = safe (yellow only when low battery <= 20%)
                dotColor = (btInfo?.isLowBattery == true) ? .systemYellow : .systemGreen
                symbolName = "headphones"
                statusText = batteryShort.map { "\(L10n.btConnected) \($0)" } ?? L10n.btConnected
                tooltipLines.append(L10n.tooltipBTConnected(output.name, battery: btInfo?.batteryDetailText))
            } else if output.isBuiltInWiredHeadphones {
                dotColor = isCurrentOutputMuted ? .secondaryLabelColor : .systemBlue
                symbolName = isCurrentOutputMuted ? "speaker.slash.fill" : "headphones"
                statusText = isCurrentOutputMuted ? L10n.muted : L10n.wired
                tooltipLines.append(L10n.tooltipWired(output.name, muted: isCurrentOutputMuted))
            } else if output.isBuiltInSpeaker {
                if isCurrentOutputMuted {
                    // Calm neutral gray = safe & silent
                    dotColor = .secondaryLabelColor
                    symbolName = "speaker.slash.fill"
                    statusText = L10n.muted
                    if wasAutoMutedByDisconnect {
                        tooltipLines.append(L10n.tooltipAutoMuted)
                    } else {
                        tooltipLines.append(L10n.tooltipSpeakerMuted(output.name))
                    }
                } else {
                    // Alert red = unmuted speakers!
                    dotColor = .systemRed
                    symbolName = "speaker.wave.2.fill"
                    statusText = L10n.speaker
                    tooltipLines.append(L10n.tooltipSpeakerLive(output.name))
                }
                let connectedBT = allOutputs.filter { $0.isBluetooth }.map { $0.name }
                if !connectedBT.isEmpty {
                    tooltipLines.append(L10n.tooltipBTConnectedNotDefault(connectedBT.joined(separator: ", ")))
                }
            } else {
                dotColor = isCurrentOutputMuted ? .secondaryLabelColor : .systemBlue
                symbolName = isCurrentOutputMuted ? "speaker.slash.fill" : "hifispeaker.fill"
                statusText = isCurrentOutputMuted ? L10n.muted : output.transportLabel
                tooltipLines.append(L10n.tooltipOtherOutput(output.name, label: output.transportLabel))
            }
        } else {
            dotColor = .secondaryLabelColor
            symbolName = "speaker.slash.fill"
            statusText = L10n.noOutput
            tooltipLines.append(L10n.tooltipNoOutput)
        }

        if let input = currentInput {
            tooltipLines.append(L10n.tooltipMic(input.name))
        }

        button.toolTip = tooltipLines.joined(separator: "\n")
        button.image = makeStatusIcon(dotColor: dotColor, symbolName: symbolName)
        button.imagePosition = .imageLeft

        switch displayMode {
        case .iconAndStatus:
            button.title = statusText
        case .iconAndName:
            if connectingDeviceName != nil {
                button.title = L10n.connecting
            } else if let output = output {
                if output.isBluetooth, let bat = batteryShort {
                    button.title = "\(output.shortName) \(bat)"
                } else if output.isBuiltInSpeaker && isCurrentOutputMuted {
                    button.title = L10n.muted
                } else {
                    button.title = output.shortName
                }
            } else {
                button.title = L10n.noOutput
            }
        case .iconOnly:
            button.title = ""
        }
    }

    private func makeStatusIcon(dotColor: NSColor, symbolName: String) -> NSImage {
        let sizeConfig = NSImage.SymbolConfiguration(pointSize: 13.5, weight: .medium)
        let measureSymbol = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil)?
            .withSymbolConfiguration(sizeConfig)
        let symSize = measureSymbol?.size ?? NSSize(width: 16, height: 14)

        let dotSize: CGFloat = 7.0
        let leftPad: CGFloat = 1.0
        let gap: CGFloat = 4.0
        let rightPad: CGFloat = 2.5
        let totalWidth = ceil(leftPad + dotSize + gap + symSize.width + rightPad)
        let size = NSSize(width: totalWidth, height: 18)

        let image = NSImage(size: size, flipped: false) { rect in
            let dotRect = NSRect(
                x: leftPad,
                y: (rect.height - dotSize) / 2.0,
                width: dotSize,
                height: dotSize
            )
            dotColor.setFill()
            NSBezierPath(ovalIn: dotRect).fill()

            let drawConfig = NSImage.SymbolConfiguration(pointSize: 13.5, weight: .medium)
                .applying(.init(paletteColors: [.labelColor]))
            if let symbol = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil)?
                .withSymbolConfiguration(drawConfig) {
                let actualSize = symbol.size
                let symX = leftPad + dotSize + gap
                let symY = (rect.height - actualSize.height) / 2.0
                symbol.draw(
                    in: NSRect(x: symX, y: symY, width: actualSize.width, height: actualSize.height),
                    from: .zero,
                    operation: .sourceOver,
                    fraction: 1.0
                )
            }
            return true
        }
        image.isTemplate = false
        return image
    }

    private func menuIcon(named symbolName: String) -> NSImage? {
        let config = NSImage.SymbolConfiguration(pointSize: 13, weight: .regular)
        let img = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil)?
            .withSymbolConfiguration(config)
        img?.isTemplate = true
        return img
    }

    private func makeSectionHeader(_ title: String) -> NSMenuItem {
        if #available(macOS 14.0, *) {
            return NSMenuItem.sectionHeader(title: title)
        } else {
            let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            item.isEnabled = false
            return item
        }
    }

    // MARK: Streamlined Native Menu Construction

    func menuWillOpen(_ menu: NSMenu) {
        refreshBluetoothSnapshotNow()
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        refreshAudioState(allowAutoMute: false)
        refreshInputState()
        menu.removeAllItems()

        // 1. Concise Status Summary (no repeated info)
        if let output = currentOutput {
            let btInfo = matchedBluetoothSnapshot(for: output)
            let primaryLine: String
            if output.isBluetooth {
                let batSuffix = btInfo?.batteryDetailText.map { " · \($0)" } ?? ""
                primaryLine = "\(output.name)\(batSuffix)"
            } else if output.isBuiltInSpeaker {
                if wasAutoMutedByDisconnect && isCurrentOutputMuted {
                    primaryLine = L10n.tooltipAutoMuted
                } else if isCurrentOutputMuted {
                    primaryLine = L10n.menuSpeakerMuted(output.name)
                } else {
                    primaryLine = L10n.menuSpeakerLive(output.name)
                }
            } else {
                primaryLine = "\(output.name) · \(output.transportLabel)"
            }

            let statusItemHeader = NSMenuItem(title: primaryLine, action: nil, keyEquivalent: "")
            statusItemHeader.isEnabled = false
            menu.addItem(statusItemHeader)

            if let input = currentInput {
                let micText = L10n.menuMic(input.name, inMeeting: isInMeeting, isBluetooth: input.isBluetooth)
                let micItem = NSMenuItem(title: micText, action: nil, keyEquivalent: "")
                micItem.isEnabled = false
                menu.addItem(micItem)
            }
        } else {
            let emptyHeader = NSMenuItem(title: L10n.tooltipNoOutput, action: nil, keyEquivalent: "")
            emptyHeader.isEnabled = false
            menu.addItem(emptyHeader)
        }

        // Contextual quick mute / unmute when on non-Bluetooth output
        if let output = currentOutput, !output.isBluetooth {
            let muteTitle = isCurrentOutputMuted ? L10n.menuUnmute : L10n.menuMute
            let muteItem = NSMenuItem(title: muteTitle, action: #selector(toggleCurrentOutputMute), keyEquivalent: "")
            muteItem.target = self
            muteItem.image = menuIcon(named: isCurrentOutputMuted ? "speaker.wave.2" : "speaker.slash")
            menu.addItem(muteItem)
        }

        // 2. One-click Reconnect ONLY for disconnected known Bluetooth headphones (safe, zero misclick disconnect!)
        let knownAudioMap = btManager.knownAudioAddresses()
        let audioBTDevices = btSnapshot.devices.filter { dev in
            dev.isAudioType || knownAudioMap[dev.address] != nil
        }
        let disconnectedBT = audioBTDevices.filter { !$0.isConnected }
        let connectedBT = audioBTDevices.filter { $0.isConnected }

        if !disconnectedBT.isEmpty {
            menu.addItem(.separator())
            menu.addItem(makeSectionHeader(L10n.sectionQuickConnect))
            for dev in disconnectedBT {
                let item = NSMenuItem(
                    title: L10n.menuConnect(dev.name),
                    action: #selector(toggleSingleBluetoothDevice(_:)),
                    keyEquivalent: ""
                )
                item.target = self
                item.representedObject = dev
                item.image = menuIcon(named: "headphones")
                menu.addItem(item)
            }
        } else if !btSnapshot.isControllerOn {
            menu.addItem(.separator())
            let offNotice = NSMenuItem(title: L10n.menuBTOff, action: nil, keyEquivalent: "")
            offNotice.isEnabled = false
            menu.addItem(offNotice)
        }

        // 3. Output Device Switcher (clean names without redundant battery repetition)
        menu.addItem(.separator())
        menu.addItem(makeSectionHeader(L10n.sectionOutputDevices))

        if allOutputs.isEmpty {
            let empty = NSMenuItem(title: L10n.menuNoDevices, action: nil, keyEquivalent: "")
            empty.isEnabled = false
            menu.addItem(empty)
        } else {
            let sorted = allOutputs.sorted { lhs, rhs in
                if lhs.isBluetooth != rhs.isBluetooth { return lhs.isBluetooth }
                return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
            for dev in sorted {
                let item = NSMenuItem(title: dev.name, action: #selector(selectOutputDevice(_:)), keyEquivalent: "")
                item.target = self
                item.representedObject = dev.id
                item.state = (dev.id == currentOutput?.id) ? .on : .off
                if dev.isBluetooth || dev.isBuiltInWiredHeadphones {
                    item.image = menuIcon(named: "headphones")
                } else if dev.isBuiltInSpeaker {
                    item.image = menuIcon(named: "speaker.wave.2")
                } else {
                    item.image = menuIcon(named: "hifispeaker")
                }
                menu.addItem(item)
            }
        }

        // 4. Protection Toggles (clean, concise copy)
        menu.addItem(.separator())
        menu.addItem(makeSectionHeader(L10n.sectionProtection))

        let autoMuteItem = NSMenuItem(
            title: L10n.menuAutoMute,
            action: #selector(toggleAutoMute),
            keyEquivalent: ""
        )
        autoMuteItem.target = self
        autoMuteItem.state = autoMuteOnDisconnect ? .on : .off
        menu.addItem(autoMuteItem)

        let hasBuiltInMic = allInputs.contains(where: { $0.isBuiltIn })
        let micLockItem = NSMenuItem(
            title: hasBuiltInMic ? L10n.menuLockBuiltInMic : L10n.menuLockBuiltInMicUnavailable,
            action: #selector(toggleMicLock),
            keyEquivalent: ""
        )
        micLockItem.target = self
        micLockItem.state = lockBuiltInMic ? .on : .off
        micLockItem.isEnabled = hasBuiltInMic
        menu.addItem(micLockItem)

        let autoVolItem = NSMenuItem(
            title: L10n.menuMeetingAutoVolume(normal: learnedNormalBTVolume, meeting: learnedMeetingBTVolume),
            action: #selector(toggleMeetingAutoVolume),
            keyEquivalent: ""
        )
        autoVolItem.target = self
        autoVolItem.state = meetingAutoVolume ? .on : .off
        menu.addItem(autoVolItem)

        // 5. Settings Submenu (low-frequency preferences + destructive single-device disconnect safely tucked away)
        menu.addItem(.separator())
        let settingsItem = NSMenuItem(title: L10n.menuSettings, action: nil, keyEquivalent: "")
        settingsItem.image = menuIcon(named: "gearshape")
        let settingsMenu = NSMenu()

        // Display Style group inside Settings
        settingsMenu.addItem(makeSectionHeader(L10n.sectionMenuBarDisplay))

        let optStatus = NSMenuItem(title: L10n.modeIconAndStatus, action: #selector(setDisplayModeAction(_:)), keyEquivalent: "")
        optStatus.target = self
        optStatus.representedObject = DisplayMode.iconAndStatus.rawValue
        optStatus.state = (displayMode == .iconAndStatus) ? .on : .off
        settingsMenu.addItem(optStatus)

        let optName = NSMenuItem(title: L10n.modeIconAndName, action: #selector(setDisplayModeAction(_:)), keyEquivalent: "")
        optName.target = self
        optName.representedObject = DisplayMode.iconAndName.rawValue
        optName.state = (displayMode == .iconAndName) ? .on : .off
        settingsMenu.addItem(optName)

        let optIcon = NSMenuItem(title: L10n.modeIconOnly, action: #selector(setDisplayModeAction(_:)), keyEquivalent: "")
        optIcon.target = self
        optIcon.representedObject = DisplayMode.iconOnly.rawValue
        optIcon.state = (displayMode == .iconOnly) ? .on : .off
        settingsMenu.addItem(optIcon)

        let optBattery = NSMenuItem(title: L10n.menuShowBattery, action: #selector(toggleShowBattery), keyEquivalent: "")
        optBattery.target = self
        optBattery.state = showBatteryInBar ? .on : .off
        settingsMenu.addItem(optBattery)

        if learnedNormalBTVolume != nil || learnedMeetingBTVolume != nil {
            let resetVolItem = NSMenuItem(
                title: L10n.menuResetLearnedVolumes,
                action: #selector(resetLearnedVolumes),
                keyEquivalent: ""
            )
            resetVolItem.target = self
            settingsMenu.addItem(resetVolItem)
        }

        // Safe single-device disconnect tucked inside Settings to prevent accidental taps
        if !connectedBT.isEmpty {
            settingsMenu.addItem(.separator())
            settingsMenu.addItem(makeSectionHeader(L10n.sectionBluetoothDevices))
            for dev in connectedBT {
                let discItem = NSMenuItem(
                    title: L10n.menuDisconnect(dev.name),
                    action: #selector(toggleSingleBluetoothDevice(_:)),
                    keyEquivalent: ""
                )
                discItem.target = self
                discItem.representedObject = dev
                discItem.image = menuIcon(named: "bolt.slash")
                settingsMenu.addItem(discItem)
            }
        }

        settingsMenu.addItem(.separator())

        let autostart = NSMenuItem(title: L10n.menuLaunchAtLogin, action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        autostart.target = self
        autostart.state = isLaunchAtLoginEnabled() ? .on : .off
        settingsMenu.addItem(autostart)

        let btSettings = NSMenuItem(title: L10n.menuOpenBTSettings, action: #selector(openBluetoothSettings), keyEquivalent: "")
        btSettings.target = self
        settingsMenu.addItem(btSettings)

        settingsMenu.addItem(.separator())
        let versionItem = NSMenuItem(title: L10n.menuVersion(appVersion), action: nil, keyEquivalent: "")
        versionItem.isEnabled = false
        settingsMenu.addItem(versionItem)

        settingsItem.submenu = settingsMenu
        menu.addItem(settingsItem)

        // 6. Quit
        let quitItem = NSMenuItem(title: L10n.menuQuit, action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
    }

    // MARK: Actions

    @objc private func selectOutputDevice(_ sender: NSMenuItem) {
        guard let deviceID = sender.representedObject as? AudioDeviceID else { return }
        if let target = allOutputs.first(where: { $0.id == deviceID }), !target.isBluetooth {
            suppressAutoMuteUntil = Date().addingTimeInterval(3.0)
        }
        audioMonitor.setDefaultOutputDevice(id: deviceID)
        refreshAudioState(allowAutoMute: false)
    }

    @objc private func toggleCurrentOutputMute() {
        guard let output = currentOutput else { return }
        let nextMuted = !isCurrentOutputMuted
        audioMonitor.setDeviceMuted(id: output.id, muted: nextMuted)
        if !nextMuted {
            wasAutoMutedByDisconnect = false
        }
        refreshMuteState()
    }

    @objc private func toggleSingleBluetoothDevice(_ sender: NSMenuItem) {
        guard let dev = sender.representedObject as? BluetoothDeviceSnapshot else { return }
        let shouldConnect = !dev.isConnected
        if shouldConnect {
            connectingDeviceName = dev.name
            updateStatusBar()
        }
        btManager.setDeviceConnection(address: dev.address, connect: shouldConnect) { [weak self] _ in
            guard let self = self else { return }
            self.connectingDeviceName = nil
            self.refreshAudioState(allowAutoMute: !shouldConnect)
            self.scheduleBluetoothSnapshotRefresh(delay: 1.0)
        }
    }

    @objc private func toggleAutoMute() {
        autoMuteOnDisconnect.toggle()
    }

    @objc private func toggleMicLock() {
        lockBuiltInMic.toggle()
    }

    @objc private func toggleMeetingAutoVolume() {
        meetingAutoVolume.toggle()
    }

    @objc private func toggleShowBattery() {
        showBatteryInBar.toggle()
    }

    @objc private func resetLearnedVolumes() {
        learnedNormalBTVolume = nil
        learnedMeetingBTVolume = nil
    }

    @objc private func setDisplayModeAction(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let mode = DisplayMode(rawValue: raw) else { return }
        displayMode = mode
    }

    @objc private func openBluetoothSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.BluetoothSettings") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func toggleLaunchAtLogin() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled {
                try service.unregister()
            } else {
                try service.register()
                if service.status == .requiresApproval {
                    SMAppService.openSystemSettingsLoginItems()
                }
            }
        } catch {
            // If registration needs user confirmation in System Settings, open Login Items directly
            SMAppService.openSystemSettingsLoginItems()
        }
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }

    // MARK: Launch at Login (macOS 13+ SMAppService)

    private func isLaunchAtLoginEnabled() -> Bool {
        SMAppService.mainApp.status == .enabled
    }
}

// MARK: - Main Entry

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
