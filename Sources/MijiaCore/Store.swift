import Foundation
import Security

public enum Paths {
    public static var support: URL {
        let u = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/MijiaBar")
        try? FileManager.default.createDirectory(at: u, withIntermediateDirectories: true)
        return u
    }
    public static var specs: URL {
        let u = support.appendingPathComponent("specs")
        try? FileManager.default.createDirectory(at: u, withIntermediateDirectories: true)
        return u
    }
}

func loadJSON<T: Decodable>(_ t: T.Type, _ name: String) -> T? {
    guard let d = try? Data(contentsOf: Paths.support.appendingPathComponent(name)) else { return nil }
    let dec = JSONDecoder(); dec.dateDecodingStrategy = .iso8601
    return try? dec.decode(T.self, from: d)
}
func saveJSON<T: Encodable>(_ v: T, _ name: String) {
    let enc = JSONEncoder(); enc.dateEncodingStrategy = .iso8601; enc.outputFormatting = [.prettyPrinted, .sortedKeys]
    guard let d = try? enc.encode(v) else { return }
    writePrivate(d, to: Paths.support.appendingPathComponent(name))
}
/// 原子写入，文件从创建起就是 0600：先写同目录下的临时文件（创建时即 0600）再改名。
/// Data.write(.atomic) 的临时文件按 umask 创建，改名后再 chmod 之间有一小段时间不是 0600（devices.json 里有局域网 token）。
@discardableResult
func writePrivate(_ data: Data, to url: URL) -> Bool {
    let tmp = url.deletingLastPathComponent().appendingPathComponent(".\(url.lastPathComponent).\(UUID().uuidString).tmp")
    let fd = open(tmp.path, O_WRONLY | O_CREAT | O_EXCL, 0o600)
    guard fd >= 0 else { return false }
    let h = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
    do { try h.write(contentsOf: data); try h.close() } catch { unlink(tmp.path); return false }
    guard rename(tmp.path, url.path) == 0 else { unlink(tmp.path); return false }
    return true
}

/// 登录凭据只存在 macOS 钥匙串里
public enum Keychain {
    static let service = "com.neardws.MijiaBar"
    static func base(_ account: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: account]
    }
    public static func set(_ data: Data, account: String) {
        SecItemDelete(base(account) as CFDictionary)
        var q = base(account); q[kSecValueData as String] = data
        SecItemAdd(q as CFDictionary, nil)
    }
    public static func get(account: String) -> Data? {
        var q = base(account); q[kSecReturnData as String] = true; q[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: CFTypeRef?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess else { return nil }
        return out as? Data
    }
    public static func delete(account: String) { SecItemDelete(base(account) as CFDictionary) }
}

public struct Session: Codable, Equatable, Sendable {
    public var userId: String
    public var ssecurity: String
    public var serviceToken: String
    public var region: String
    public var cUserId: String?
    /// 扫码登录返回的长期凭据，只用于给本机 go2rtc 直播助手换取摄像头 P2P 密钥（v0.1.8 起保存）
    public var passToken: String?
    public init(userId: String, ssecurity: String, serviceToken: String, region: String, cUserId: String? = nil, passToken: String? = nil) {
        self.userId = userId; self.ssecurity = ssecurity; self.serviceToken = serviceToken; self.region = region; self.cUserId = cUserId
        self.passToken = passToken
    }
    public var canLiveStream: Bool { !(passToken ?? "").isEmpty }
    public static func load() -> Session? {
        guard let d = Keychain.get(account: "session") else { return nil }
        return try? JSONDecoder().decode(Session.self, from: d)
    }
    public func save() { if let d = try? JSONEncoder().encode(self) { Keychain.set(d, account: "session") } }
    public static func clear() { Keychain.delete(account: "session") }
}

public struct Room: Codable, Hashable, Sendable { public var id: String; public var name: String; public var dids: [String] }
public struct Home: Codable, Hashable, Identifiable, Sendable {
    public var id: String; public var name: String; public var ownerId: String; public var rooms: [Room]
    public init(id: String, name: String, ownerId: String, rooms: [Room]) { self.id = id; self.name = name; self.ownerId = ownerId; self.rooms = rooms }
}

public enum DeviceCategory: String, Codable, CaseIterable, Sendable {
    case ac, plug, light, fan, heater, dehumidifier, humidifier, vacuum, sensor, tv, camera, speaker, kitchen, hood, lock, airer, clock, gateway, printer, purifier, other
    /// 空气净化器 / 新风机（purifier 是净水器）
    case airPurifier = "air-purifier"
    /// 小屋里画在房间美术里的家电：窗帘、冰箱、洗衣机 / 干衣机、热水器
    case curtain, fridge, washer
    case waterHeater = "water-heater"
    case bathHeater = "bath-heater"
    case waterDispenser = "water-dispenser"
    case airMonitor = "air-monitor"
    case scale = "scale"
    case irRemote = "ir-remote"
    case oven = "oven"
    case wirelessSwitch = "wireless-switch"
    case microwave = "microwave"
    case petFeeder = "pet-feeder"
    case petWaterer = "pet-waterer"
    case litterBox = "litter-box"
    case hairDryer = "hair-dryer"
    case airFryer = "air-fryer"
    case steamer = "steamer"
    case coffeeMachine = "coffee-machine"
    case router
    case projector
    case toilet
    public static func guess(_ model: String) -> DeviceCategory {
        let m = model.lowercased()
        func has(_ s: String...) -> Bool { s.contains { m.contains($0) } }
        if has("printer") { return .printer }
        if has("curtain") { return .curtain }
        if has("fridge", "refrigerator") { return .fridge }
        if has("dishwasher") { return .kitchen }
        if has("hairdryer", "hair_dryer", "hair-dryer", ".hair.dryer.") { return .hairDryer }
        if has("washer", "dryer", ".wash.") && !has("hairdryer", "hair_dryer", "hair-dryer", ".hair.dryer.") { return .washer }
        if has("waterheater", "water_heater", "gasheater") { return .waterHeater }
        if has("airpurifier", ".airp.", "air_purifier", "airfresh") { return .airPurifier }
        if has(".ysj.", "water-dispenser", "water_dispenser", "waterdispenser") { return .waterDispenser }
        if has("waterpuri", "water_purifier", ".wp.") { return .purifier }
        if has("airmonitor", "air-monitor", "air_monitor", ".airm.") { return .airMonitor }
        if has(".scale.", ".scales.", ".scale_", "bodyfat", "body-fat", "body_fat") { return .scale }
        if has("acpartner", "aircondition", ".ac.", "airc") { return .ac }
        if has("vacuum", "roborock", "sweeper", ".robot.") { return .vacuum }
        if has("humidifier", "jsq") && !has("dehumid", "derh") { return .humidifier }
        if has("bhf_light", ".bhf.", "bath-heater", "bath_heater", "bathheater") { return .bathHeater }
        if has("heater") { return .heater }
        if has("derh", "dehumid") { return .dehumidifier }
        if has(".fan.") { return .fan }
        if has("plug", "switch", "outlet", "ctrl_neutral", "ctrl_ln") { return .plug }
        if has("light", "lamp", "bulb", "ceiling") && !has(".airer.") && !has(".clock.") { return .light }
        if has("sensor", "motion", "flood", "magnet", "weather", "smoke", "natgas", "sensor_gas", ".gas.") { return .sensor }
        if has(".tv.") { return .tv }
        if has("camera", "cateye") { return .camera }
        if has("speaker") { return .speaker }
        if has("hood") { return .hood }
        if has(".lock.") { return .lock }
        if has(".airer.") { return .airer }
        if has(".clock.") { return .clock }
        if has(".gateway.") { return .gateway }
        if has("cooker", "ihcooker", "juicer", "mfcp", "kettle") { return .kitchen }
        if has(".ir.", "chuangmi.remote.", "ir-remote", "ir_remote", "irremote") { return .irRemote }
        if has(".oven.") && !has("microwave") { return .oven }
        if has("lumi.remote.") { return .wirelessSwitch }
        if has("microwave") { return .microwave }
        if has(".feeder.", "petfeeder", "pet-feeder", "pet_feeder") { return .petFeeder }
        if !has("litter", "catlitter", "petlitter") && has(".pet_waterer.", ".waterer.", "pet-waterer", "petwaterer", "pet_water", "pet-water") { return .petWaterer }
        if has(".litter_box.", "litter-box", "litterbox", "litter_box", "catlitter", "petlitter", "litter") { return .litterBox }
        if has(".fryer.", "airfryer", "air_fryer", "air-fryer") { return .airFryer }
        if has("steamer") { return .steamer }   // 含 .esteamer.、electric-steamer 和 electric_steamer
        if has(".coffee.", "coffee-machine", "coffee_machine", "coffeemachine") { return .coffeeMachine }
        if has(".router.", "wifi-router", "wifi_router", "miwifi") { return .router }
        if has(".projector.", "projector-", "projector_", "fengmi.projector") { return .projector }
        if has(".toilet.", ".toiletlid.", "smart-toilet", "smart_toilet", "smarttoilet") { return .toilet }
        if has("vibration") { return .sensor }
        return .other
    }
}

public struct Device: Codable, Hashable, Identifiable, Sendable {
    public var did: String
    public var name: String
    public var model: String
    public var ip: String?
    public var token: String?
    public var isOnline: Bool
    public var homeId: String
    public var homeName: String
    public var roomName: String?
    /// 米家房间 id（小屋配置用它当 key，房间改名后不丢）
    public var roomId: String?
    public var lastOnline: Date?
    public var id: String { did }
    public var category: DeviceCategory { DeviceCategory.guess(model) }
    public var isBLE: Bool { did.hasPrefix("blt.") }
    public init(did: String, name: String, model: String, ip: String? = nil, token: String? = nil, isOnline: Bool = true,
                homeId: String = "", homeName: String = "", roomName: String? = nil, roomId: String? = nil, lastOnline: Date? = nil) {
        self.did = did; self.name = name; self.model = model; self.ip = ip; self.token = token; self.isOnline = isOnline
        self.homeId = homeId; self.homeName = homeName; self.roomName = roomName; self.roomId = roomId; self.lastOnline = lastOnline
    }
}

/// 设备列表缓存（含局域网 token，文件权限 0600，只在本机）
public struct DeviceCache: Codable, Sendable {
    public var homes: [Home]; public var devices: [Device]; public var updated: Date
    public init(homes: [Home], devices: [Device], updated: Date) { self.homes = homes; self.devices = devices; self.updated = updated }
    public static func load() -> DeviceCache? { loadJSON(DeviceCache.self, "devices.json") }
    public func save() { saveJSON(self, "devices.json") }
    public static func clear() { try? FileManager.default.removeItem(at: Paths.support.appendingPathComponent("devices.json")) }
}

public struct DevicePrefs: Codable, Hashable, Sendable {
    public var alias: String?
    public var hidden: Bool?
    public var favorite: Bool?
    public var lastUsed: Date?
    public init() {}
}

public struct Prefs: Codable, Equatable, Sendable {
    public var devices: [String: DevicePrefs] = [:]
    public var region: String = "cn"
    public var selectedHome: String?
    public var menuBarDid: String?
    /// 家庭 id → 房间 / 设备顺序（见 Order.swift）
    public var order: [String: HomeOrder]?
    /// 设备列表顶部是否显示小屋（nil = 默认显示）
    public var showHouse: Bool?
    public init() {}
    public static func load() -> Prefs { loadJSON(Prefs.self, "prefs.json") ?? Prefs() }
    public func save() { saveJSON(self, "prefs.json") }

    /// 默认隐藏规则：离线，或云端 last_online 超过 30 天；用户手动设置优先
    public static let staleInterval: TimeInterval = 30 * 86400
    public static func autoHidden(_ d: Device) -> Bool {
        if !d.isOnline { return true }
        if let t = d.lastOnline, Date().timeIntervalSince(t) > staleInterval { return true }
        return false
    }
    public func isHidden(_ d: Device) -> Bool { devices[d.did]?.hidden ?? Prefs.autoHidden(d) }
    public func name(_ d: Device) -> String { devices[d.did]?.alias ?? d.name }
}

public struct AgentPolicy: Codable, Equatable, Sendable {
    public enum Mode: String, Codable, CaseIterable, Sendable { case disabled, readOnly, allowlist, full }
    public var mode: Mode = .readOnly
    public var allowlist: [String] = []
    public var confirmWrites: Bool = true
    public init() {}
    public static func load() -> AgentPolicy { loadJSON(AgentPolicy.self, "agent.json") ?? AgentPolicy() }
    public func save() { saveJSON(self, "agent.json") }
    public var canRead: Bool { mode != .disabled }
    public func canWrite(_ did: String) -> Bool { mode == .full || (mode == .allowlist && allowlist.contains(did)) }
}
