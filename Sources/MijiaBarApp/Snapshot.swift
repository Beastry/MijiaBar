import SwiftUI
import AppKit
import CoreImage.CIFilterBuiltins
import ImageIO
import UniformTypeIdentifiers
import MijiaCore

/// 演示数据 + 离屏截图（`MijiaBar --snapshot <dir>`），README 截图由此生成，不含任何真实设备信息
extension AppModel {
    func loadMock() {
        session = Session(userId: "demo", ssecurity: "", serviceToken: "", region: "cn")
        homes = [Home(id: "h1", name: L("我的家", "My Home"), ownerId: "0", rooms: []), Home(id: "h2", name: L("父母家", "Parents"), ownerId: "0", rooms: [])]
        func dev(_ id: String, _ n: String, _ model: String, _ room: String, online: Bool = true, home: String = "h1") -> Device {
            Device(did: id, name: n, model: model, isOnline: online, homeId: home, homeName: "", roomName: room)
        }
        devices = [
            dev("d1", L("客厅空调", "Living room AC"), "lumi.acpartner.mcn02", L("客厅", "Living room")),
            dev("d2", L("卧室空调", "Bedroom AC"), "lumi.acpartner.mcn02", L("主卧", "Bedroom")),
            dev("d3", L("落地灯", "Floor lamp"), "yeelink.light.mbulb3", L("客厅", "Living room")),
            dev("d14", L("客厅电视", "Living room TV"), "xiaomi.tv.demo", L("客厅", "Living room")),
            dev("d4", L("循环扇", "Circulator fan"), "xiaomi.fan.p51", L("主卧", "Bedroom")),
            dev("d5", L("智能插座", "Smart plug"), "cuco.plug.v3", L("书房", "Study")),
            dev("d6", L("温湿度计", "Thermometer"), "miaomiaoce.sensor_ht.t2", L("书房", "Study")),
            dev("d7", L("除湿机", "Dehumidifier"), "dmaker.derh.22l", L("书房", "Study")),
            dev("d8", L("旧摄像头", "Old camera"), "chuangmi.camera.v2", L("阳台", "Balcony"), online: false),
            dev("d9", L("旧打印机", "Old printer"), "hannto.printer.honey", L("书房", "Study"), online: false),
            dev("d10", L("客厅摄像机", "Living room camera"), "chuangmi.camera.demo", L("客厅", "Living room")),
            dev("d11", L("智能门铃", "Doorbell"), "madv.cateye.demo", L("门口", "Entrance")),
            // 放在第二个家里：只用来截详情页，不改变「我的家」列表截图
            dev("d12", L("阳台门", "Balcony door"), "lumi.sensor_magnet.aq2", L("阳台", "Balcony"), home: "h2"),
            dev("d13", L("厨房水浸", "Kitchen leak sensor"), "lumi.flood.agl02", L("厨房", "Kitchen"), home: "h2"),
            dev("d15", L("加湿器", "Humidifier"), "deerma.humidifier.demo", L("主卧", "Bedroom"), home: "h2"),
            dev("d16", L("扫地机", "Vacuum"), "roborock.vacuum.demo", L("客厅", "Living room"), home: "h2"),
            dev("d17", L("冰箱", "Fridge"), "viomi.fridge.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d18", L("洗衣机", "Washer"), "xiaomi.washer.demo", L("阳台", "Balcony"), home: "h2"),
            dev("d19", L("热水器", "Water heater"), "viomi.waterheater.demo", L("浴室", "Bathroom"), home: "h2"),
            dev("d20", L("客厅窗帘", "Living room curtain"), "lumi.curtain.demo", L("客厅", "Living room"), home: "h2"),
            dev("d21", L("空气净化器", "Air purifier"), "zhimi.airpurifier.demo", L("客厅", "Living room"), home: "h2"),
            dev("d22", L("取暖器", "Heater"), "zhimi.heater.demo", L("客厅", "Living room"), home: "h2"),
            dev("d23", L("智能音箱", "Speaker"), "xiaomi.wifispeaker.demo", L("客厅", "Living room"), home: "h2"),
            dev("d24", L("电饭煲", "Rice cooker"), "chunmi.cooker.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d25", L("净水器", "Water purifier"), "yunmi.waterpuri.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d26", L("人体传感器", "Motion sensor"), "lumi.sensor_motion.demo", L("客厅", "Living room"), home: "h2"),
            dev("d27", L("打印机", "Printer"), "hannto.printer.demo", L("书房", "Study"), home: "h2"),
            dev("d28", L("电热水壶", "Electric kettle"), "yunmi.kettle.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d29", L("洗碗机", "Dishwasher"), "viomi.dishwasher.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d30", L("榨汁机", "Juicer"), "xiaomi.juicer.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d31", L("电磁炉", "Induction cooktop"), "chunmi.ihcooker.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d32", L("多功能料理锅", "Cooking pot"), "chunmi.mfcp.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d33", L("墙壁开关", "Wall switch"), "lumi.switch.demo", L("客厅", "Living room"), home: "h2"),
            dev("d34", L("油烟机", "Range hood"), "yunmi.hood.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d35", L("门锁", "Door lock"), "lumi.lock.demo", L("门口", "Entrance"), home: "h2"),
            dev("d36", L("晾衣架", "Clothes airer"), "hyd.airer.demo", L("阳台", "Balcony"), home: "h2"),
            dev("d37", L("闹钟", "Clock"), "yeelink.clock.demo", L("主卧", "Bedroom"), home: "h2"),
            dev("d38", L("烟雾传感器", "Smoke sensor"), "lumi.sensor_smoke.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d39", L("燃气传感器", "Gas sensor"), "lumi.sensor_natgas.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d40", L("网关", "Gateway"), "lumi.gateway.demo", L("客厅", "Living room"), home: "h2"),
            dev("d41", L("浴霸", "Bath heater"), "yeelink.bhf_light.demo", L("浴室", "Bathroom"), home: "h2"),
            dev("d42", L("饮水机", "Water dispenser"), "yunmi.ysj.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d43", L("空气检测仪", "Air monitor"), "cgllc.airmonitor.demo", L("客厅", "Living room"), home: "h2"),
            dev("d44", L("体重秤", "Scale"), "yunmai.scales.demo", L("浴室", "Bathroom"), home: "h2"),
            dev("d45", L("万能遥控器", "IR remote"), "chuangmi.remote.demo", L("客厅", "Living room"), home: "h2"),
            dev("d46", L("烤箱", "Oven"), "chunmi.oven.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d47", L("无线开关", "Wireless switch"), "lumi.remote.demo", L("客厅", "Living room"), home: "h2"),
            dev("d48", L("微波炉", "Microwave"), "chunmi.microwaveoven.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d49", L("宠物喂食器", "Pet feeder"), "mmgg.feeder.demo", L("客厅", "Living room"), home: "h2"),
            dev("d50", L("宠物饮水机", "Pet water fountain"), "mmgg.pet_waterer.demo", L("客厅", "Living room"), home: "h2"),
            dev("d51", L("猫砂盆", "Litter box"), "mmgg.litter_box.demo", L("客厅", "Living room"), home: "h2"),
            dev("d52", L("吹风机", "Hair dryer"), "dreame.hairdryer.demo", L("客厅", "Living room"), home: "h2"),
            dev("d53", L("空气炸锅", "Air fryer"), "xiaomi.fryer.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d54", L("电蒸锅", "Steamer"), "xiaomi.esteamer.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d55", L("咖啡机", "Coffee Machine"), "xiaomi.coffee.demo", L("厨房", "Kitchen"), home: "h2"),
            dev("d56", L("路由器", "Router"), "xiaomi.router.demo", L("客厅", "Living room"), home: "h2"),
            dev("d57", L("投影仪", "Projector"), "fengmi.projector.demo", L("客厅", "Living room"), home: "h2"),
            dev("d58", L("智能马桶", "Smart Toilet"), "xiaomi.toilet.demo", L("浴室", "Bathroom"), home: "h2"),
            dev("d59", L("动静贴", "Vibration sensor"), "lumi.vibration.demo", L("客厅", "Living room"), home: "h2"),
        ]
        prefs.devices["d1"] = { var p = DevicePrefs(); p.favorite = true; return p }()
        prefs.devices["d2"] = { var p = DevicePrefs(); p.favorite = true; return p }()
        prefs.devices["d3"] = { var p = DevicePrefs(); p.favorite = true; return p }()
        states["d1"] = DeviceState(values: ["power": .string("on"), "mode": .string("cool"), "tar_temp": .int(24), "fan_level": .string("large_fan"),
                                            "ver_swing": .string("on"), "load_power": .double(680)], spec: nil, legacy: true, source: "lan")
        states["d2"] = DeviceState(values: ["power": .string("off"), "mode": .string("heat"), "tar_temp": .int(27), "fan_level": .string("auto_fan"),
                                            "ver_swing": .string("off"), "load_power": .double(1)], spec: nil, legacy: true, source: "lan")
        func P(_ s: Int, _ i: Int, _ t: String, _ f: String, _ acc: [String] = ["read", "write"], range: [Double]? = nil, opts: [ValueOption]? = nil, unit: String? = nil) -> SpecProperty {
            SpecProperty(siid: s, iid: i, type: "urn:miot-spec-v2:property:\(t):0", description: t, format: f, access: acc, unit: unit, range: range, options: opts)
        }
        func S(_ i: Int, _ t: String, _ p: [SpecProperty]) -> SpecService { SpecService(iid: i, type: "urn:miot-spec-v2:service:\(t):0", description: t, properties: p, actions: []) }
        let light = DeviceSpec(type: "urn:miot-spec-v2:device:light:0", description: "Light", services: [
            S(2, "light", [P(2, 1, "on", "bool"), P(2, 2, "brightness", "uint8", range: [1, 100, 1], unit: "percentage"),
                           P(2, 3, "color-temperature", "uint32", range: [2700, 6500, 1], unit: "kelvin"),
                           P(2, 4, "mode", "uint8", opts: [ValueOption(value: 0, description: "Day"), ValueOption(value: 1, description: "Night")])])])
        states["d3"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(72), "2.3": .int(3800), "2.4": .int(0)], spec: light, legacy: false, source: "cloud")
        let tv = DeviceSpec(type: "", description: "", services: [S(2, "television", [P(2, 1, "on", "bool")])])
        states["d14"] = DeviceState(values: ["2.1": .bool(true)], spec: tv, legacy: false, source: "cloud")
        let fan = DeviceSpec(type: "", description: "", services: [S(2, "fan", [P(2, 1, "on", "bool"),
            P(2, 2, "fan-level", "uint8", opts: [1, 2, 3, 4].map { ValueOption(value: $0, description: "Level\($0)") }), P(2, 4, "horizontal-swing", "bool")])])
        states["d4"] = DeviceState(values: ["2.1": .bool(false), "2.2": .int(2), "2.4": .bool(true)], spec: fan, legacy: false, source: "cloud")
        let plug = DeviceSpec(type: "", description: "", services: [S(2, "switch", [P(2, 1, "on", "bool")]), S(11, "power-consumption", [P(11, 2, "electric-power", "float", ["read"], unit: "watt")])])
        Recorder.shared.seed("d5", "power", Self.demoPowerSeries())
        Recorder.shared.seed("d6", "temperature", Self.demoWave(25.6, 2.2)); Recorder.shared.seed("d6", "humidity", Self.demoWave(58, 6))
        Recorder.shared.seed("d12", "contact", Self.demoToggles()); Recorder.shared.seed("d13", "leak", Self.demoToggles(start: 0))
        Recorder.shared.seed("d38", "smoke", Self.demoToggles(start: 0))
        Recorder.shared.seed("d39", "gas", Self.demoToggles(start: 0))
        Recorder.shared.seed("d59", "vibration", Self.demoToggles(start: 0))
        Recorder.shared.seed("d26", "illumination", Self.demoWave(320, 120))
        states["d5"] = DeviceState(values: ["2.1": .bool(true), "11.2": .double(36.5)], spec: plug, legacy: false, source: "cloud")
        let wallSwitch = DeviceSpec(type: "", description: "", services: [S(2, "switch", [
            P(2, 1, "on", "bool"), P(2, 2, "physical-controls-locked", "bool")]),
            S(3, "indicator-light", [P(3, 1, "on", "bool")])])
        states["d33"] = DeviceState(values: ["2.1": .bool(true), "2.2": .bool(false), "3.1": .bool(true)], spec: wallSwitch, legacy: false, source: "cloud")
        let hood = DeviceSpec(type: "urn:miot-spec-v2:device:hood:0", description: "Range hood", services: [
            S(2, "hood", [P(2, 1, "on", "bool"), P(2, 2, "fan-level", "uint8", opts: [
                ValueOption(value: 1, description: "Low"), ValueOption(value: 2, description: "Medium"), ValueOption(value: 3, description: "High")])]),
            S(3, "light", [P(3, 1, "on", "bool")])])
        states["d34"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(2), "3.1": .bool(true)], spec: hood, legacy: false, source: "cloud")
        let lock = DeviceSpec(type: "urn:miot-spec-v2:device:lock:0", description: "Door lock", services: [
            S(2, "lock", [P(2, 1, "locked", "bool"), P(2, 2, "door-state", "uint8", ["read"], opts: [
                ValueOption(value: 0, description: "Closed"), ValueOption(value: 1, description: "Open")])]),
            S(3, "battery", [P(3, 1, "battery-level", "uint8", ["read"], range: [0, 100, 1], unit: "percentage")])])
        states["d35"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(0), "3.1": .int(80)], spec: lock, legacy: false, source: "cloud")
        let airer = DeviceSpec(type: "urn:miot-spec-v2:device:airer:0", description: "Clothes airer", services: [
            S(2, "airer", [P(2, 1, "current-position", "uint8", ["read"], range: [0, 100, 1], unit: "percentage"),
                           P(2, 2, "target-position", "uint8", range: [0, 100, 1], unit: "percentage"),
                           P(2, 3, "drying", "bool")]),
            S(3, "light", [P(3, 1, "on", "bool")])])
        states["d36"] = DeviceState(values: ["2.1": .int(100), "2.2": .int(100), "2.3": .bool(false), "3.1": .bool(true)], spec: airer, legacy: false, source: "cloud")
        let clock = DeviceSpec(type: "urn:miot-spec-v2:device:clock:0", description: "Clock", services: [
            S(2, "light", [P(2, 1, "on", "bool"), P(2, 2, "brightness", "uint8", range: [1, 100, 1], unit: "percentage")]),
            S(3, "alarm", [P(3, 1, "on", "bool")]),
            S(4, "battery", [P(4, 1, "battery-level", "uint8", ["read"], range: [0, 100, 1], unit: "percentage")])])
        states["d37"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(80), "3.1": .bool(true), "4.1": .int(90)], spec: clock, legacy: false, source: "cloud")
        let ht = DeviceSpec(type: "", description: "", services: [S(2, "temperature-humidity-sensor", [P(2, 1, "temperature", "float", ["read"], unit: "celsius"), P(2, 2, "relative-humidity", "uint8", ["read"], unit: "percentage")])])
        states["d6"] = DeviceState(values: ["2.1": .double(25.6), "2.2": .int(58)], spec: ht, legacy: false, source: "cloud")
        let derh = DeviceSpec(type: "", description: "", services: [S(2, "dehumidifier", [
            P(2, 1, "on", "bool"), P(2, 5, "target-humidity", "uint8", range: [40, 70, 5], unit: "percentage"),
            P(2, 2, "mode", "uint8", opts: [ValueOption(value: 0, description: "Auto"), ValueOption(value: 1, description: "Manual")]),
            P(2, 3, "fan-level", "uint8", opts: [ValueOption(value: 1, description: "Low"), ValueOption(value: 2, description: "Medium"), ValueOption(value: 3, description: "High")]),
            P(2, 4, "physical-controls-locked", "bool"), P(2, 6, "tank-full", "bool", ["read"])]),
            S(3, "environment", [P(3, 1, "temperature", "float", ["read"], unit: "celsius"),
                                  P(3, 2, "relative-humidity", "uint8", ["read"], unit: "percentage")])])
        states["d7"] = DeviceState(values: ["2.1": .bool(false), "2.5": .int(50), "2.2": .int(0), "2.3": .int(2), "2.4": .bool(false), "2.6": .bool(false), "3.1": .double(25.6), "3.2": .int(62)], spec: derh, legacy: false, source: "cloud")
        let cam = DeviceSpec(type: "", description: "", services: [S(2, "camera-control", [P(2, 1, "on", "bool"), P(2, 3, "night-shot", "uint8", opts: [ValueOption(value: 0, description: "Auto"), ValueOption(value: 1, description: "Off"), ValueOption(value: 2, description: "On")])])])
        states["d10"] = DeviceState(values: ["2.1": .bool(true), "2.3": .int(0)], spec: cam, legacy: false, source: "cloud")
        let bell = DeviceSpec(type: "", description: "", services: [S(2, "battery", [P(2, 1, "battery-level", "uint8", ["read"], range: [0, 100, 1], unit: "percentage")])])
        states["d11"] = DeviceState(values: ["2.1": .int(64)], spec: bell, legacy: false, source: "cloud")
        let battery = S(3, "battery", [P(3, 1, "battery-level", "uint8", ["read"], range: [0, 100, 1], unit: "percentage")])
        let magnet = DeviceSpec(type: "", description: "", services: [S(2, "magnet-sensor", [P(2, 1, "contact-state", "bool", ["read", "notify"])]), battery])
        states["d12"] = DeviceState(values: ["2.1": .bool(false), "3.1": .int(82)], spec: magnet, legacy: false, source: "cloud")
        let flood = DeviceSpec(type: "", description: "", services: [S(2, "submersion-sensor", [P(2, 1, "submersion-state", "bool", ["read", "notify"])]), battery])
        states["d13"] = DeviceState(values: ["2.1": .bool(true), "3.1": .int(91)], spec: flood, legacy: false, source: "cloud")
        let smoke = DeviceSpec(type: "urn:miot-spec-v2:device:smoke-sensor:0", description: "Smoke sensor", services: [S(2, "smoke-sensor", [P(2, 1, "smoke-detection", "bool", ["read", "notify"])]), battery])
        states["d38"] = DeviceState(values: ["2.1": .bool(false), "3.1": .int(94)], spec: smoke, legacy: false, source: "cloud")
        let gas = DeviceSpec(type: "urn:miot-spec-v2:device:gas-sensor:0", description: "Gas sensor", services: [
            S(2, "gas-sensor", [P(2, 1, "gas-leakage", "bool", ["read", "notify"]),
                              P(2, 2, "gas-concentration", "float", ["read", "notify"], range: [0, 100, 1], unit: "percentage")]), battery])
        states["d39"] = DeviceState(values: ["2.1": .bool(false), "2.2": .double(1), "3.1": .int(96)], spec: gas, legacy: false, source: "cloud")
        let vibration = DeviceSpec(type: "urn:miot-spec-v2:device:vibration-sensor:0", description: "Vibration sensor", services: [
            S(2, "vibration-sensor", [P(2, 1, "vibration-state", "bool", ["read", "notify"]),
                                      P(2, 2, "tilt-angle", "uint8", ["read", "notify"], range: [0, 180, 1], unit: "degree")]), battery])
        states["d59"] = DeviceState(values: ["2.1": .bool(false), "2.2": .int(0), "3.1": .int(92)], spec: vibration, legacy: false, source: "cloud")
        let gateway = DeviceSpec(type: "urn:miot-spec-v2:device:gateway:0", description: "Gateway", services: [
            S(2, "light", [P(2, 1, "on", "bool"), P(2, 2, "brightness", "uint8", range: [1, 100, 1], unit: "percentage")])])
        states["d40"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(80)], spec: gateway, legacy: false, source: "cloud")
        let bathHeater = DeviceSpec(type: "urn:miot-spec-v2:device:bath-heater:0", description: "Bath heater", services: [
            S(2, "light", [P(2, 1, "on", "bool"), P(2, 2, "brightness", "uint8", range: [1, 100, 1], unit: "percentage")]),
            S(3, "ptc-bath-heater", [P(3, 1, "heating", "bool"), P(3, 2, "ventilation", "bool")])])
        states["d41"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(80), "3.1": .bool(true), "3.2": .bool(false)], spec: bathHeater, legacy: false, source: "cloud")
        let waterDispenser = DeviceSpec(type: "urn:miot-spec-v2:device:water-dispenser:0", description: "Water dispenser", services: [
            S(2, "water-dispenser", [P(2, 1, "on", "bool"),
                P(2, 2, "outlet-temperature", "uint8", ["read", "notify"], range: [0, 100, 1], unit: "celsius"),
                P(2, 3, "target-temperature", "uint8", range: [25, 95, 5], unit: "celsius"),
                P(2, 4, "mode", "uint8", opts: [ValueOption(value: 0, description: "Normal"), ValueOption(value: 1, description: "Hot")]),
                P(2, 5, "physical-controls-locked", "bool"),
                P(2, 6, "water-level", "uint8", ["read", "notify"], range: [0, 100, 1], unit: "percentage")])])
        states["d42"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(45), "2.3": .int(45), "2.4": .int(0), "2.5": .bool(true), "2.6": .int(75)], spec: waterDispenser, legacy: false, source: "cloud")
        let airMonitor = DeviceSpec(type: "urn:miot-spec-v2:device:air-monitor:0", description: "Air monitor", services: [
            S(2, "air-monitor", [P(2, 1, "pm2.5-density", "float", ["read", "notify"], unit: "μg/m3"),
                P(2, 2, "temperature", "float", ["read", "notify"], unit: "celsius"),
                P(2, 3, "relative-humidity", "float", ["read", "notify"], unit: "percentage"),
                P(2, 4, "co2-density", "uint16", ["read", "notify"], unit: "ppm"),
                P(2, 5, "tvoc-density", "float", ["read", "notify"], unit: "mg/m³"),
                P(2, 6, "battery-level", "uint8", ["read", "notify"], unit: "percentage")])])
        states["d43"] = DeviceState(values: ["2.1": .int(12), "2.2": .double(24.6), "2.3": .int(48), "2.4": .int(620), "2.5": .double(0.12), "2.6": .int(86)], spec: airMonitor, legacy: false, source: "cloud")
        let scale = DeviceSpec(type: "urn:miot-spec-v2:device:scale:0", description: "Scale", services: [
            S(2, "scale", [P(2, 1, "weight", "float", ["read", "notify"], unit: "kg"),
                P(2, 2, "bmi", "float", ["read", "notify"]),
                P(2, 3, "body-fat", "float", ["read", "notify"], unit: "percentage"),
                P(2, 4, "battery-level", "uint8", ["read", "notify"], unit: "percentage"),
                P(2, 5, "unit", "uint8", ["read", "write"], opts: [ValueOption(value: 0, description: "kg"), ValueOption(value: 1, description: "lb")])])])
        states["d44"] = DeviceState(values: ["2.1": .double(62.4), "2.2": .double(21.6), "2.3": .double(19.8), "2.4": .int(92), "2.5": .int(0)], spec: scale, legacy: false, source: "cloud")
        let irRemote = DeviceSpec(type: "urn:miot-spec-v2:device:remote-control:0", description: "IR remote", services: [
            S(2, "remote-control", [P(2, 1, "battery-level", "uint8", ["read", "notify"], unit: "percentage")])])
        states["d45"] = DeviceState(values: ["2.1": .int(88)], spec: irRemote, legacy: false, source: "cloud")
        let oven = DeviceSpec(type: "urn:miot-spec-v2:device:oven:0", description: "Oven", services: [
            S(2, "oven", [P(2, 1, "on", "bool"),
                P(2, 2, "temperature", "uint16", ["read", "notify"], unit: "celsius"),
                P(2, 3, "target-temperature", "uint16", range: [40, 230, 5], unit: "celsius"),
                P(2, 4, "mode", "uint8", opts: [ValueOption(value: 0, description: "Auto"), ValueOption(value: 1, description: "Manual")]),
                P(2, 5, "left-time", "uint16", ["read", "notify"], unit: "minutes")])])
        states["d46"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(180), "2.3": .int(200), "2.4": .int(1), "2.5": .int(25)], spec: oven, legacy: false, source: "cloud")
        let wirelessSwitch = DeviceSpec(type: "urn:miot-spec-v2:device:wireless-switch:0", description: "Wireless switch", services: [
            S(2, "wireless-switch", [P(2, 1, "battery-level", "uint8", ["read", "notify"], unit: "percentage")])])
        states["d47"] = DeviceState(values: ["2.1": .int(86)], spec: wirelessSwitch, legacy: false, source: "cloud")
        let microwave = DeviceSpec(type: "urn:miot-spec-v2:device:microwave-oven:0", description: "Microwave", services: [
            S(2, "microwave-oven", [P(2, 1, "on", "bool", ["read", "notify"]),
                P(2, 2, "mode", "uint8", ["read", "notify"], opts: [ValueOption(value: 0, description: "Auto"), ValueOption(value: 1, description: "Manual")]),
                P(2, 3, "left-time", "uint16", ["read", "notify"], unit: "seconds")])])
        states["d48"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(1), "2.3": .int(90)], spec: microwave, legacy: false, source: "cloud")
        let petFeeder = DeviceSpec(type: "urn:miot-spec-v2:device:pet-feeder:0", description: "Pet feeder", services: [
            S(2, "pet-feeder", [P(2, 1, "on", "bool", ["read", "notify"]),
                P(2, 2, "food-level", "uint8", ["read", "notify"], unit: "percentage"),
                P(2, 3, "mode", "uint8", ["read", "notify"], opts: [ValueOption(value: 0, description: "Auto"), ValueOption(value: 1, description: "Manual")])])])
        states["d49"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(72), "2.3": .int(0)], spec: petFeeder, legacy: false, source: "cloud")
        let petWaterer = DeviceSpec(type: "urn:miot-spec-v2:device:pet-waterer:0", description: "Pet water fountain", services: [
            S(2, "pet-waterer", [P(2, 1, "on", "bool", ["read", "notify"]),
                P(2, 2, "water-level", "uint8", ["read", "notify"], unit: "percentage"),
                P(2, 3, "mode", "uint8", ["read", "notify"], opts: [ValueOption(value: 0, description: "Auto"), ValueOption(value: 1, description: "Manual")])]),
            S(3, "filter", [P(3, 1, "filter-life-level", "uint8", ["read", "notify"], unit: "percentage")])])
        states["d50"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(80), "2.3": .int(0), "3.1": .int(92)], spec: petWaterer, legacy: false, source: "cloud")
        let litterBox = DeviceSpec(type: "urn:miot-spec-v2:device:cat-litter:0", description: "Litter box", services: [
            S(2, "cat-litter", [P(2, 1, "on", "bool", ["read", "notify"]),
                P(2, 2, "status", "uint8", ["read", "notify"], opts: [ValueOption(value: 0, description: "Idle")]),
                P(2, 3, "cat-litter-left-level", "uint8", ["read", "notify"], unit: "percentage")])])
        states["d51"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(0), "2.3": .int(75)], spec: litterBox, legacy: false, source: "cloud")
        let hairDryer = DeviceSpec(type: "urn:miot-spec-v2:device:hair-dryer:0", description: "Hair dryer", services: [
            S(2, "hair-dryer", [P(2, 1, "on", "bool", ["read", "notify"]),
                P(2, 2, "temperature", "uint8", ["read", "notify"], unit: "celsius")])])
        states["d52"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(80)], spec: hairDryer, legacy: false, source: "cloud")
        let airFryer = DeviceSpec(type: "urn:miot-spec-v2:device:air-fryer:0", description: "Air fryer", services: [
            S(2, "air-fryer", [P(2, 1, "status", "uint8", ["read", "notify"], opts: [
                ValueOption(value: 0, description: "关机中"), ValueOption(value: 1, description: "待机中"),
                ValueOption(value: 4, description: "烹饪中"), ValueOption(value: 10, description: "保温中")]),
                P(2, 2, "target-temperature", "uint8", ["read", "notify"], unit: "celsius"),
                P(2, 3, "left-time", "uint16", ["read", "notify"], unit: "minutes")])])
        states["d53"] = DeviceState(values: ["2.1": .int(4), "2.2": .int(180), "2.3": .int(15)], spec: airFryer, legacy: false, source: "cloud")
        let steamer = DeviceSpec(type: "urn:miot-spec-v2:device:electric-steamer:0", description: "Steamer", services: [
            S(2, "electric-steamer", [P(2, 1, "status", "uint8", ["read", "notify"], opts: [
                ValueOption(value: 0, description: L("已关机", "Off")), ValueOption(value: 1, description: L("待机", "Standby")),
                ValueOption(value: 4, description: L("烹饪中", "Cooking")), ValueOption(value: 6, description: L("保温中", "Keeping warm"))]),
                P(2, 2, "target-temperature", "uint8", ["read", "notify"], unit: "celsius"),
                P(2, 3, "left-time", "uint16", ["read", "notify"], unit: "minutes")])])
        states["d54"] = DeviceState(values: ["2.1": .int(4), "2.2": .int(100), "2.3": .int(12)], spec: steamer, legacy: false, source: "cloud")
        let coffee = DeviceSpec(type: "urn:miot-spec-v2:device:coffee-machine:0", description: "Coffee Machine", services: [
            S(2, "coffee-machine", [P(2, 1, "on", "bool", ["read", "notify"]),
                P(2, 2, "status", "uint8", ["read", "notify"], opts: [
                    ValueOption(value: 1, description: L("待机", "Idle")), ValueOption(value: 2, description: L("忙碌", "Busy")),
                    ValueOption(value: 3, description: L("预热中", "Preheating"))]),
                P(2, 3, "mode", "uint8", ["read", "notify"], opts: [ValueOption(value: 0, description: "Auto")]),
                P(2, 4, "target-temperature", "uint8", ["read", "notify"], unit: "celsius")])])
        states["d55"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(2), "2.3": .int(0), "2.4": .int(92)], spec: coffee, legacy: false, source: "cloud")
        let router = DeviceSpec(type: "urn:miot-spec-v2:device:router:0", description: "Router", services: [
            S(2, "router", [P(2, 1, "on", "bool", ["read", "notify"]),
                P(2, 2, "status", "uint8", ["read", "notify"], opts: [
                    ValueOption(value: 0, description: L("离线", "Offline")), ValueOption(value: 1, description: L("在线", "Online"))]),
                P(2, 3, "connected-device-number", "uint16", ["read", "notify"]),
                P(2, 4, "download-speed", "uint32", ["read", "notify"], unit: "Mbps")])])
        states["d56"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(1), "2.3": .int(8), "2.4": .int(120)], spec: router, legacy: false, source: "cloud")
        let projector = DeviceSpec(type: "urn:miot-spec-v2:device:projector:0", description: "Projector", services: [
            S(2, "projector", [P(2, 1, "on", "bool", ["read", "write", "notify"]),
                P(2, 2, "status", "uint8", ["read", "notify"], opts: [
                    ValueOption(value: 0, description: L("待机", "Standby")), ValueOption(value: 1, description: L("播放中", "Playing"))]),
                P(2, 3, "brightness", "uint8", ["read", "write", "notify"], range: [0, 100, 1], unit: "percentage"),
                P(2, 4, "volume", "uint8", ["read", "write", "notify"], range: [0, 100, 1], unit: "percentage"),
                P(2, 5, "mode", "uint8", ["read", "write", "notify"], opts: [
                    ValueOption(value: 0, description: L("标准", "Standard")), ValueOption(value: 1, description: L("明亮", "Bright"))])])])
        states["d57"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(1), "2.3": .int(78), "2.4": .int(36), "2.5": .int(0)], spec: projector, legacy: false, source: "cloud")
        let toilet = DeviceSpec(type: "urn:miot-spec-v2:device:toilet:0", description: "Smart Toilet", services: [
            S(2, "toilet", [P(2, 1, "on", "bool", ["read", "write", "notify"]),
                P(2, 2, "status", "uint8", ["read", "notify"], opts: [
                    ValueOption(value: 0, description: L("待机", "Idle")), ValueOption(value: 1, description: L("座圈加热", "Seat heating"))]),
                P(2, 3, "mode", "uint8", ["read", "write", "notify"], opts: [
                    ValueOption(value: 0, description: L("标准", "Standard")), ValueOption(value: 1, description: L("节能", "Eco"))]),
                P(2, 4, "seat-heating", "bool", ["read", "write", "notify"]),
                P(2, 5, "seat-temperature", "uint8", ["read", "write", "notify"], range: [30, 40, 1], unit: "celsius"),
                P(2, 6, "water-temperature", "uint8", ["read", "write", "notify"], range: [32, 40, 1], unit: "celsius"),
                P(2, 7, "flush", "bool", ["read", "write", "notify"])])])
        states["d58"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(1), "2.3": .int(0), "2.4": .bool(true), "2.5": .int(36), "2.6": .int(37), "2.7": .bool(false)], spec: toilet, legacy: false, source: "cloud")
        let humidifier = DeviceSpec(type: "", description: "", services: [S(2, "humidifier", [
            P(2, 1, "on", "bool"), P(2, 2, "target-humidity", "uint8", range: [30, 80, 5], unit: "percentage"),
            P(2, 3, "mode", "uint8", opts: [ValueOption(value: 0, description: "Auto"), ValueOption(value: 1, description: "Manual")]),
            P(2, 4, "fan-level", "uint8", opts: [1, 2, 3].map { ValueOption(value: $0, description: "Level\($0)") }),
            P(2, 5, "physical-controls-locked", "bool")]),
            S(3, "environment", [P(3, 1, "relative-humidity", "uint8", ["read"], unit: "percentage")])])
        states["d15"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(55), "2.3": .int(0), "2.4": .int(2), "2.5": .bool(false), "3.1": .int(42)], spec: humidifier, legacy: false, source: "cloud")
        let vacuum = DeviceSpec.parse(["services": [
            ["iid": 2, "type": "urn:miot-spec-v2:service:vacuum:0", "properties": [
                ["iid": 1, "type": "urn:miot-spec-v2:property:status:0", "format": "uint8", "access": ["read"],
                 "value-list": [["value": 1, "description": "Cleaning"], ["value": 2, "description": "Idle"]]]
            ], "actions": [
                ["iid": 1, "type": "urn:miot-spec-v2:action:start-sweep:0", "in": []],
                ["iid": 2, "type": "urn:miot-spec-v2:action:stop-sweeping:0", "in": []],
                ["iid": 3, "type": "urn:miot-spec-v2:action:start-charge:0", "in": []]
            ]],
            ["iid": 3, "type": "urn:miot-spec-v2:service:battery:0", "properties": [
                ["iid": 1, "type": "urn:miot-spec-v2:property:battery-level:0", "format": "uint8", "access": ["read"], "unit": "percentage"]
            ]]
        ]])
        states["d16"] = DeviceState(values: ["2.1": .int(1), "3.1": .int(76)], spec: vacuum, legacy: false, source: "cloud")
        let fridge = DeviceSpec(type: "", description: "", services: [S(2, "fridge", [
            P(2, 1, "on", "bool"), P(2, 2, "target-temperature", "int8", range: [2, 8, 1], unit: "celsius"),
            P(2, 3, "mode", "uint8", opts: [ValueOption(value: 0, description: "Auto"), ValueOption(value: 1, description: "Manual")]),
            P(2, 4, "temperature", "int8", ["read"], unit: "celsius")])])
        states["d17"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(4), "2.3": .int(0), "2.4": .int(5)], spec: fridge, legacy: false, source: "cloud")
        let washer = DeviceSpec(type: "", description: "", services: [S(2, "washer", [
            P(2, 1, "on", "bool"),
            P(2, 2, "status", "uint8", ["read"], opts: [ValueOption(value: 1, description: "Busy"), ValueOption(value: 2, description: "Idle")]),
            P(2, 3, "remaining-time", "uint16", ["read"], unit: "minutes"),
            P(2, 4, "progress", "uint8", ["read"], range: [0, 100, 1], unit: "percentage")])])
        states["d18"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(1), "2.3": .int(32), "2.4": .int(45)], spec: washer, legacy: false, source: "cloud")
        let waterHeater = DeviceSpec(type: "", description: "", services: [S(2, "water-heater", [
            P(2, 1, "on", "bool"), P(2, 2, "target-temperature", "uint8", range: [35, 75, 1], unit: "celsius"),
            P(2, 3, "heating", "bool", ["read"]), P(2, 4, "temperature", "uint8", ["read"], unit: "celsius")])])
        states["d19"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(55), "2.3": .bool(true), "2.4": .int(42)], spec: waterHeater, legacy: false, source: "cloud")
        let curtain = DeviceSpec(type: "", description: "", services: [S(2, "curtain", [
            P(2, 1, "current-position", "uint8", ["read"], range: [0, 100, 1], unit: "percentage"),
            P(2, 2, "target-position", "uint8", range: [0, 100, 1], unit: "percentage"),
            P(2, 3, "motor-control", "uint8", opts: [ValueOption(value: 0, description: "Open"),
                ValueOption(value: 1, description: "Pause"), ValueOption(value: 2, description: "Close")])])])
        states["d20"] = DeviceState(values: ["2.1": .int(100), "2.2": .int(100), "2.3": .int(1)], spec: curtain, legacy: false, source: "cloud")
        let airPurifier = DeviceSpec(type: "", description: "", services: [S(2, "air-purifier", [
            P(2, 1, "on", "bool"),
            P(2, 2, "fan-level", "uint8", opts: [ValueOption(value: 1, description: "Low"), ValueOption(value: 2, description: "Medium"), ValueOption(value: 3, description: "High")]),
            P(2, 3, "mode", "uint8", opts: [ValueOption(value: 0, description: "Auto"), ValueOption(value: 1, description: "Sleep"), ValueOption(value: 2, description: "Favorite")]),
            P(2, 4, "filter-life-level", "uint8", ["read"], range: [0, 100, 1], unit: "percentage")]),
            S(3, "environment", [P(3, 1, "pm2.5-density", "uint16", ["read"], unit: "µg/m³"),
                                  P(3, 2, "relative-humidity", "uint8", ["read"], unit: "percentage")])])
        states["d21"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(2), "2.3": .int(0), "2.4": .int(78), "3.1": .int(12), "3.2": .int(42)], spec: airPurifier, legacy: false, source: "cloud")
        let heater = DeviceSpec(type: "", description: "", services: [S(2, "heater", [
            P(2, 1, "on", "bool"), P(2, 2, "target-temperature", "uint8", range: [16, 30, 1], unit: "celsius"),
            P(2, 3, "mode", "uint8", opts: [ValueOption(value: 0, description: "Auto"), ValueOption(value: 1, description: "Manual")]),
            P(2, 4, "heat-level", "uint8", opts: [ValueOption(value: 1, description: "Low"), ValueOption(value: 2, description: "Medium"), ValueOption(value: 3, description: "High")]),
            P(2, 5, "physical-controls-locked", "bool")]),
            S(3, "environment", [P(3, 1, "temperature", "float", ["read"], unit: "celsius"),
                                  P(3, 2, "relative-humidity", "uint8", ["read"], unit: "percentage")])])
        states["d22"] = DeviceState(values: ["2.1": .bool(true), "2.2": .int(24), "2.3": .int(0), "2.4": .int(2), "2.5": .bool(false), "3.1": .double(21.5), "3.2": .int(45)], spec: heater, legacy: false, source: "cloud")
        let speaker = DeviceSpec.parse(["services": [
            ["iid": 2, "type": "urn:miot-spec-v2:service:play-control:0", "properties": [
                ["iid": 1, "type": "urn:miot-spec-v2:property:playing-state:0", "format": "uint8", "access": ["read"], "value-list": [
                    ["value": 1, "description": "Playing"], ["value": 2, "description": "Idle"]]]
            ], "actions": [
                ["iid": 1, "type": "urn:miot-spec-v2:action:previous:0", "in": []],
                ["iid": 2, "type": "urn:miot-spec-v2:action:play:0", "in": []],
                ["iid": 3, "type": "urn:miot-spec-v2:action:pause:0", "in": []],
                ["iid": 4, "type": "urn:miot-spec-v2:action:next:0", "in": []]
            ]],
            ["iid": 3, "type": "urn:miot-spec-v2:service:speaker:0", "properties": [
                ["iid": 1, "type": "urn:miot-spec-v2:property:volume:0", "format": "uint8", "access": ["read", "write"], "value-range": [0, 100, 1], "unit": "percentage"],
                ["iid": 2, "type": "urn:miot-spec-v2:property:mute:0", "format": "bool", "access": ["read", "write"]]
            ]]
        ]])
        states["d23"] = DeviceState(values: ["2.1": .int(1), "3.1": .int(60), "3.2": .bool(false)], spec: speaker, legacy: false, source: "cloud")
        let cooker = DeviceSpec(type: "", description: "", services: [S(2, "cooker", [
            P(2, 1, "status", "uint8", ["read"], opts: [ValueOption(value: 1, description: "Cooking"), ValueOption(value: 2, description: "Idle")]),
            P(2, 2, "mode", "uint8", opts: [ValueOption(value: 0, description: "Rice"), ValueOption(value: 1, description: "Porridge")]),
            P(2, 3, "left-time", "uint16", ["read"], unit: "minutes"),
            P(2, 4, "temperature", "uint8", ["read"], unit: "celsius"),
            P(2, 5, "target-temperature", "uint8", range: [40, 100, 1], unit: "celsius"),
            P(2, 6, "heat-level", "uint8", range: [1, 3, 1]), P(2, 7, "alarm", "bool")])])
        states["d24"] = DeviceState(values: ["2.1": .int(1), "2.2": .int(0), "2.3": .int(25), "2.4": .int(96), "2.5": .int(100), "2.6": .int(2), "2.7": .bool(true)], spec: cooker, legacy: false, source: "cloud")
        let kettle = DeviceSpec(type: "", description: "", services: [S(2, "kettle", [
            P(2, 1, "status", "uint8", ["read"], opts: [ValueOption(value: 1, description: "Boiling"), ValueOption(value: 2, description: "Idle")]),
            P(2, 2, "temperature", "uint8", ["read"], unit: "celsius"),
            P(2, 3, "target-temperature", "uint8", range: [40, 100, 1], unit: "celsius")])])
        states["d28"] = DeviceState(values: ["2.1": .int(1), "2.2": .int(96), "2.3": .int(100)], spec: kettle, legacy: false, source: "cloud")
        let dishwasher = DeviceSpec(type: "", description: "", services: [S(2, "dishwasher", [
            P(2, 1, "status", "uint8", ["read"], opts: [ValueOption(value: 1, description: "Washing"), ValueOption(value: 2, description: "Idle")]),
            P(2, 2, "left-time", "uint16", ["read"], unit: "minutes"),
            P(2, 3, "mode", "uint8", opts: [ValueOption(value: 0, description: "Auto"), ValueOption(value: 1, description: "Intense"), ValueOption(value: 2, description: "Eco")])])])
        states["d29"] = DeviceState(values: ["2.1": .int(1), "2.2": .int(42), "2.3": .int(0)], spec: dishwasher, legacy: false, source: "cloud")
        let juicer = DeviceSpec(type: "", description: "", services: [S(2, "juicer", [
            P(2, 1, "status", "uint8", ["read"], opts: [ValueOption(value: 1, description: "Blending"), ValueOption(value: 2, description: "Idle")]),
            P(2, 2, "mode", "uint8", opts: [ValueOption(value: 0, description: "Juice"), ValueOption(value: 1, description: "Smoothie"), ValueOption(value: 2, description: "Pulse")])])])
        states["d30"] = DeviceState(values: ["2.1": .int(1), "2.2": .int(0)], spec: juicer, legacy: false, source: "cloud")
        let ihcooker = DeviceSpec(type: "", description: "", services: [S(2, "ihcooker", [
            P(2, 1, "status", "uint8", ["read"], opts: [ValueOption(value: 1, description: "Heating"), ValueOption(value: 2, description: "Idle")]),
            P(2, 2, "heat-level", "uint8", range: [1, 9, 1]),
            P(2, 3, "mode", "uint8", opts: [ValueOption(value: 0, description: "Manual"), ValueOption(value: 1, description: "Soup")])])])
        states["d31"] = DeviceState(values: ["2.1": .int(1), "2.2": .int(5), "2.3": .int(0)], spec: ihcooker, legacy: false, source: "cloud")
        let mfcp = DeviceSpec(type: "", description: "", services: [S(2, "mfcp", [
            P(2, 1, "status", "uint8", ["read"], opts: [ValueOption(value: 1, description: "Cooking"), ValueOption(value: 2, description: "Idle")]),
            P(2, 2, "mode", "uint8", opts: [ValueOption(value: 0, description: "Manual"), ValueOption(value: 1, description: "Soup")]),
            P(2, 3, "left-time", "uint16", ["read"], unit: "minutes"),
            P(2, 4, "heat-level", "uint8", range: [1, 5, 1]),
            P(2, 5, "temperature", "uint8", ["read"], unit: "celsius")])])
        states["d32"] = DeviceState(values: ["2.1": .int(1), "2.2": .int(1), "2.3": .int(18), "2.4": .int(3), "2.5": .int(96)], spec: mfcp, legacy: false, source: "cloud")
        let purifier = DeviceSpec(type: "", description: "", services: [S(2, "water-purifier", [
            P(2, 1, "tds-out", "uint16", ["read"], unit: "ppm"),
            P(2, 2, "tds-in", "uint16", ["read"], unit: "ppm"),
            P(2, 3, "filter-life-level", "uint8", ["read"], range: [0, 100, 1], unit: "percentage")])])
        states["d25"] = DeviceState(values: ["2.1": .int(8), "2.2": .int(180), "2.3": .int(72)], spec: purifier, legacy: false, source: "cloud")
        let motion = DeviceSpec(type: "", description: "", services: [S(2, "motion-sensor", [
            P(2, 1, "illumination", "uint16", ["read"], unit: "lux")]), battery])
        states["d26"] = DeviceState(values: ["2.1": .int(320), "3.1": .int(86)], spec: motion, legacy: false, source: "cloud")
        let printer = DeviceSpec(type: "", description: "", services: [S(2, "printer", [
            P(2, 1, "status", "uint8", ["read"], opts: [ValueOption(value: 1, description: "Processing"), ValueOption(value: 2, description: "Idle"), ValueOption(value: 3, description: "Error")]),
            P(2, 2, "printed-page", "uint32", ["read"]), P(2, 3, "auto-sleep-mode", "bool")])])
        states["d27"] = DeviceState(values: ["2.1": .int(1), "2.2": .int(128), "2.3": .bool(true)], spec: printer, legacy: false, source: "cloud")
        for d in devices { if let st = states[d.did], let t = Transport.from(st.source, device: d) { transports[d.did] = t } }
    }
}

/// 所有插画的开/关对照（自检用，不进 README）：没有演示设备的类型也能检查画风是否统一
struct ArtGallery: View {
    static var size: CGSize { CGSize(width: 480, height: rows.count * 138) }
    /// (名字, 开, 关)；网站的设备阵列（--art）也用这份清单
    static var rows: [(String, AnyView, AnyView)] { [
            ("fan", AnyView(FanArt(on: true, level: 0.5, swing: false, tint: .teal)), AnyView(FanArt(on: false, level: 0.5, swing: false, tint: .teal))),
            ("bulb", AnyView(BulbArt(on: true, brightness: 0.7, kelvin: 3800)), AnyView(BulbArt(on: false, brightness: 0.7, kelvin: 3800))),
            ("plug", AnyView(PlugArt(on: true, watts: 36, tint: .green)), AnyView(PlugArt(on: false, watts: 36, tint: .green))),
            ("wall-switch", AnyView(WallSwitchArt(on: true, tint: .green)), AnyView(WallSwitchArt(on: false, tint: .green))),
            ("hood", AnyView(HoodArt(on: true, tint: DeviceCategory.hood.color)), AnyView(HoodArt(on: false, tint: DeviceCategory.hood.color))),
            ("lock", AnyView(LockArt(locked: true, tint: DeviceCategory.lock.color)), AnyView(LockArt(locked: false, tint: DeviceCategory.lock.color))),
            ("airer", AnyView(AirerArt(lowered: true, lightOn: true, tint: DeviceCategory.airer.color)), AnyView(AirerArt(lowered: false, lightOn: false, tint: DeviceCategory.airer.color))),
            ("clock", AnyView(ClockArt(on: true, tint: DeviceCategory.clock.color)), AnyView(ClockArt(on: false, tint: DeviceCategory.clock.color))),
            ("gateway", AnyView(GatewayArt(on: true, tint: DeviceCategory.gateway.color)), AnyView(GatewayArt(on: false, tint: DeviceCategory.gateway.color))),
            ("bath-heater", AnyView(BathHeaterArt(on: true, tint: DeviceCategory.bathHeater.color)), AnyView(BathHeaterArt(on: false, tint: DeviceCategory.bathHeater.color))),
            ("water-dispenser", AnyView(WaterDispenserArt(on: true, tint: DeviceCategory.waterDispenser.color)), AnyView(WaterDispenserArt(on: false, tint: DeviceCategory.waterDispenser.color))),
            ("air-monitor", AnyView(AirMonitorArt(on: true, tint: DeviceCategory.airMonitor.color, reading: "12")), AnyView(AirMonitorArt(on: false, tint: DeviceCategory.airMonitor.color))),
            ("scale", AnyView(ScaleArt(on: true, tint: DeviceCategory.scale.color, reading: "62.4")), AnyView(ScaleArt(on: false, tint: DeviceCategory.scale.color))),
            ("ir-remote", AnyView(IRRemoteArt(on: true, tint: DeviceCategory.irRemote.color)), AnyView(IRRemoteArt(on: false, tint: DeviceCategory.irRemote.color))),
            ("oven", AnyView(OvenArt(on: true, tint: DeviceCategory.oven.color)), AnyView(OvenArt(on: false, tint: DeviceCategory.oven.color))),
            ("wireless-switch", AnyView(WirelessSwitchArt(on: true, tint: DeviceCategory.wirelessSwitch.color)), AnyView(WirelessSwitchArt(on: false, tint: DeviceCategory.wirelessSwitch.color))),
            ("microwave", AnyView(MicrowaveArt(on: true, tint: DeviceCategory.microwave.color)), AnyView(MicrowaveArt(on: false, tint: DeviceCategory.microwave.color))),
            ("pet-feeder", AnyView(PetFeederArt(on: true, tint: DeviceCategory.petFeeder.color)), AnyView(PetFeederArt(on: false, tint: DeviceCategory.petFeeder.color))),
            ("pet-waterer", AnyView(PetWatererArt(on: true, tint: DeviceCategory.petWaterer.color)), AnyView(PetWatererArt(on: false, tint: DeviceCategory.petWaterer.color))),
            ("litter-box", AnyView(LitterBoxArt(on: true, tint: DeviceCategory.litterBox.color)), AnyView(LitterBoxArt(on: false, tint: DeviceCategory.litterBox.color))),
            ("hair-dryer", AnyView(HairDryerArt(on: true, tint: DeviceCategory.hairDryer.color)), AnyView(HairDryerArt(on: false, tint: DeviceCategory.hairDryer.color))),
            ("air-fryer", AnyView(AirFryerArt(on: true, tint: DeviceCategory.airFryer.color)), AnyView(AirFryerArt(on: false, tint: DeviceCategory.airFryer.color))),
            ("steamer", AnyView(SteamerArt(on: true, tint: DeviceCategory.steamer.color)), AnyView(SteamerArt(on: false, tint: DeviceCategory.steamer.color))),
            ("coffee-machine", AnyView(CoffeeMachineArt(on: true, tint: DeviceCategory.coffeeMachine.color)), AnyView(CoffeeMachineArt(on: false, tint: DeviceCategory.coffeeMachine.color))),
            ("router", AnyView(RouterArt(on: true, tint: DeviceCategory.router.color)), AnyView(RouterArt(on: false, tint: DeviceCategory.router.color))),
            ("projector", AnyView(ProjectorArt(on: true, tint: DeviceCategory.projector.color)), AnyView(ProjectorArt(on: false, tint: DeviceCategory.projector.color))),
            ("toilet", AnyView(ToiletArt(on: true, tint: DeviceCategory.toilet.color)), AnyView(ToiletArt(on: false, tint: DeviceCategory.toilet.color))),
            ("camera", AnyView(CameraArt(on: true, tint: .purple)), AnyView(CameraArt(on: false, tint: .purple))),
            ("tv", AnyView(TVArt(on: true, playing: true, tint: .indigo)), AnyView(TVArt(on: false, playing: false, tint: .indigo))),
            ("speaker", AnyView(SpeakerArt(playing: true, volume: 0.6, tint: .pink)), AnyView(SpeakerArt(playing: false, volume: 0.6, tint: .pink))),
            ("printer", AnyView(PrinterArt(busy: true, error: false, tint: .blue)), AnyView(PrinterArt(busy: false, error: false, tint: .blue))),
            ("cooker", AnyView(CookerArt(cooking: true, tint: .orange)), AnyView(CookerArt(cooking: false, tint: .orange))),
            ("kettle", AnyView(KettleArt(boiling: true, tint: .orange)), AnyView(KettleArt(boiling: false, tint: .orange))),
            ("dishwasher", AnyView(DishwasherArt(washing: true, tint: .orange)), AnyView(DishwasherArt(washing: false, tint: .orange))),
            ("juicer", AnyView(JuicerArt(blending: true, tint: .orange)), AnyView(JuicerArt(blending: false, tint: .orange))),
            ("ihcooker", AnyView(IHCookerArt(heating: true, tint: .orange)), AnyView(IHCookerArt(heating: false, tint: .orange))),
            ("mfcp", AnyView(MfcpArt(cooking: true, tint: .orange)), AnyView(MfcpArt(cooking: false, tint: .orange))),
            ("purifier", AnyView(PurifierArt(on: true, filter: 72, tint: .blue)), AnyView(PurifierArt(on: false, filter: 72, tint: .blue))),
            ("heater", AnyView(HeaterArt(on: true, level: 0.6, tint: Theme.heat)), AnyView(HeaterArt(on: false, level: 0.6, tint: Theme.heat))),
            ("dehumidifier", AnyView(DehumidifierArt(on: true, level: 0.4, tint: .cyan)), AnyView(DehumidifierArt(on: false, level: 0.4, tint: .cyan))),
            ("humidifier", AnyView(HumidifierArt(on: true, tint: .cyan)), AnyView(HumidifierArt(on: false, tint: .cyan))),
            ("vacuum", AnyView(VacuumArt(on: true, busy: true, tint: .cyan)), AnyView(VacuumArt(on: false, busy: false, tint: .cyan))),
            ("fridge", AnyView(FridgeArt(on: true, tint: DeviceCategory.fridge.color)), AnyView(FridgeArt(on: false, tint: DeviceCategory.fridge.color))),
            ("washer", AnyView(WasherArt(on: true, busy: true, tint: DeviceCategory.washer.color)), AnyView(WasherArt(on: false, busy: false, tint: DeviceCategory.washer.color))),
            ("water-heater", AnyView(WaterHeaterArt(on: true, heating: true, tint: DeviceCategory.waterHeater.color)), AnyView(WaterHeaterArt(on: false, heating: false, tint: DeviceCategory.waterHeater.color))),
            ("curtain", AnyView(CurtainArt(position: 1, tint: DeviceCategory.curtain.color)), AnyView(CurtainArt(position: 0, tint: DeviceCategory.curtain.color))),
            ("curtain-half", AnyView(CurtainArt(position: 0.5, tint: DeviceCategory.curtain.color)), AnyView(CurtainArt(position: 0, tint: DeviceCategory.curtain.color))),
            ("thermo", AnyView(ThermoArt(temp: 25.6, tint: .mint)), AnyView(ThermoArt(temp: nil, tint: .mint))),
            ("motion", AnyView(MotionSensorArt(on: true, tint: .mint)), AnyView(MotionSensorArt(on: false, tint: .mint))),
            ("contact", AnyView(ContactSensorArt(on: true, open: true, tint: .mint)), AnyView(ContactSensorArt(on: false, open: nil, tint: .mint))),
            ("leak", AnyView(LeakSensorArt(on: true, wet: true, tint: .mint)), AnyView(LeakSensorArt(on: false, wet: nil, tint: .mint))),
            ("smoke", AnyView(SmokeArt(on: true, alarm: false, tint: .mint)), AnyView(SmokeArt(on: true, alarm: true, tint: .mint))),
            ("gas", AnyView(GasArt(on: true, alarm: false, tint: .mint)), AnyView(GasArt(on: true, alarm: true, tint: .mint))),
            ("vibration", AnyView(VibrationArt(on: true, active: false, tint: .mint)), AnyView(VibrationArt(on: true, active: true, tint: .mint))),
            ("doorbell", AnyView(DoorbellArt(on: true, tint: .purple)), AnyView(DoorbellArt(on: false, tint: .purple))),
            ("air-purifier", AnyView(AirPurifierArt(on: true, level: 0.6, tint: .cyan)), AnyView(AirPurifierArt(on: false, level: 0.6, tint: .cyan))),
            ("generic", AnyView(GenericArt(on: true, tint: .indigo)), AnyView(GenericArt(on: false, tint: .indigo))),
    ] }
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Self.rows, id: \.0) { r in
                HStack(spacing: 0) {
                    ForEach([r.1, r.2].indices, id: \.self) { i in
                        ZStack(alignment: .topLeading) {
                            [r.1, r.2][i].frame(width: 240, height: 136)
                            Text("\(r.0) · \(i == 0 ? "on" : "off")").font(.system(size: 9, design: .monospaced)).foregroundStyle(.tertiary).padding(4)
                        }.frame(width: 240, height: 138).clipped()
                    }
                }
            }
        }
        .background(Theme.bg)
    }
}

@MainActor
enum Snapshot {
    static var appearance = NSAppearance(named: .darkAqua)
    static func render<V: View>(_ v: V, _ url: URL, size: CGSize = CGSize(width: 360, height: 560)) {
        let host = NSHostingView(rootView: v.frame(width: size.width, height: size.height))
        host.frame = CGRect(origin: .zero, size: size)
        let win = NSWindow(contentRect: host.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        win.appearance = appearance
        win.contentView = host
        win.setFrameOrigin(NSPoint(x: 40, y: 40))
        win.orderFrontRegardless()
        RunLoop.main.run(until: Date().addingTimeInterval(1.5))
        host.layoutSubtreeIfNeeded()
        if let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) {
            host.cacheDisplay(in: host.bounds, to: rep)
            try? rep.representation(using: .png, properties: [:])?.write(to: url)
            print("wrote \(url.path)")
        }
        win.orderOut(nil)
    }

    static func qr(_ s: String) -> NSImage {
        let f = CIFilter.qrCodeGenerator(); f.message = Data(s.utf8)
        let img = f.outputImage!.transformed(by: CGAffineTransform(scaleX: 10, y: 10))
        let rep = NSCIImageRep(ciImage: img); let n = NSImage(size: rep.size); n.addRepresentation(rep); return n
    }

    /// 网站设备阵列用：每张插画的开机状态单独导出（透明底，无标签），浅色 / 深色各一张
    static func art(dir: String) {
        NSApplication.shared.setActivationPolicy(.accessory)
        let out = URL(fileURLWithPath: dir); try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        let ac = ("ac", AnyView(ACIllustration(on: true, tint: Theme.warm(0.12), mode: .cool, speed: 0.6)), CGSize(width: 300, height: 136))
        let items = [ac] + ArtGallery.rows.map { ($0.0, $0.1, CGSize(width: 240, height: 136)) }
        for (suffix, name) in [("light", NSAppearance.Name.aqua), ("dark", NSAppearance.Name.darkAqua)] {
            appearance = NSAppearance(named: name)
            for (n, v, size) in items { render(v, out.appendingPathComponent("\(n.replacingOccurrences(of: " ", with: "-"))-\(suffix).png"), size: size) }
        }
        exit(0)
    }

    static func run(dir: String, liveQR: Bool) {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let out = URL(fileURLWithPath: dir); try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        if CommandLine.arguments.contains("--real") {
            // 真实登录数据（只读），用于本机自检，不要提交
            let m = AppModel()
            let root = RootView().environmentObject(m)
            func wait(_ secs: Double, until: () -> Bool = { false }) {
                let end = Date().addingTimeInterval(secs)
                while Date() < end && !until() { RunLoop.main.run(until: Date().addingTimeInterval(0.1)) }
            }
            appearance = NSAppearance(named: .aqua)
            m.page = .list
            render(root, out.appendingPathComponent("warmup.png")); wait(10)
            var picks: [Device] = []
            for c in [DeviceCategory.ac, .light, .plug, .fan, .sensor, .heater, .dehumidifier, .humidifier, .vacuum, .speaker, .camera, .tv, .printer, .purifier, .waterDispenser, .airPurifier, .other, .kitchen] {
                if let d = m.devices.first(where: { $0.category == c && $0.isOnline && $0.homeId == m.currentHomeId }) ?? m.devices.first(where: { $0.category == c && $0.isOnline }) ?? m.devices.first(where: { $0.category == c }) { picks.append(d) }
            }
            for d in picks where m.states[d.did] == nil {
                var done = false
                Task { await m.loadState(d); done = true }
                wait(15) { done }
            }
            for (suffix, name) in [("light", NSAppearance.Name.aqua), ("dark", NSAppearance.Name.darkAqua)] {
                appearance = NSAppearance(named: name)
                m.page = .list; render(root, out.appendingPathComponent("real-list-\(suffix).png"))
                for d in picks { m.page = .detail(d.did); render(root, out.appendingPathComponent("real-\(d.category.rawValue)-\(suffix).png")) }
            }
            print(picks.map { "\($0.category.rawValue)=\($0.model)" }.joined(separator: " "))
            exit(0)
        }
        let m = AppModel(mock: true)
        let root = RootView().environmentObject(m)
        for (suffix, name) in [("light", NSAppearance.Name.aqua), ("dark", NSAppearance.Name.darkAqua)] {
            appearance = NSAppearance(named: name)
            func f(_ n: String) -> URL { out.appendingPathComponent("\(n)-\(suffix).png") }
            m.session = Session(userId: "demo", ssecurity: "", serviceToken: "", region: "cn")
            m.page = .list; m.showHidden = false; render(root, f("list"))
            m.page = .detail("d1"); render(root, f("ac-cool"))
            m.page = .detail("d2"); m.states["d2"]?.values["power"] = .string("on"); m.states["d2"]?.values["load_power"] = .double(1260); render(root, f("ac-heat"))
            m.states["d2"]?.values["power"] = .string("off")
            m.page = .detail("d3"); render(root, f("light"))
            m.page = .detail("d5"); render(root, f("plug"))
            render(PowerHistoryCard(device: m.device("d5")!).padding(12).frame(width: cardWidth + 24).background(Theme.bg).environmentObject(m), f("power-stats"), size: CGSize(width: cardWidth + 24, height: 290))
            m.page = .detail("d4"); m.states["d4"]?.values["2.1"] = .bool(true); render(root, f("fan"))
            m.states["d4"]?.values["2.1"] = .bool(false)   // 还原，否则深色那一轮的列表会多算一台开启
            m.page = .detail("d10"); render(root, f("camera"))
            m.atHome = false; render(root, f("camera-away")); m.atHome = nil
            m.page = .detail("d11"); render(root, f("doorbell")); m.page = .detail("d12"); render(root, f("contact"))
            m.page = .detail("d13"); render(root, f("leak"))
            m.page = .detail("d15"); render(root, f("humidifier"))
            m.states["d15"]?.values["2.1"] = .bool(false); render(root, f("humidifier-off"))
            m.states["d15"]?.values["2.1"] = .bool(true)
            m.page = .detail("d16"); render(root, f("vacuum"))
            m.states["d16"]?.values["2.1"] = .int(2); render(root, f("vacuum-idle"))
            m.states["d16"]?.values["2.1"] = .int(1)
            m.page = .detail("d17"); render(root, f("fridge"))
            m.states["d17"]?.values["2.1"] = .bool(false); render(root, f("fridge-off"))
            m.states["d17"]?.values["2.1"] = .bool(true)
            m.page = .detail("d18"); render(root, f("washer"))
            m.states["d18"]?.values["2.2"] = .int(2)
            m.states["d18"]?.values["2.3"] = .int(0)
            m.states["d18"]?.values["2.4"] = .int(100); render(root, f("washer-idle"))
            m.states["d18"]?.values["2.1"] = .bool(false); render(root, f("washer-off"))
            m.states["d18"]?.values["2.1"] = .bool(true)
            m.states["d18"]?.values["2.2"] = .int(1)
            m.states["d18"]?.values["2.3"] = .int(32)
            m.states["d18"]?.values["2.4"] = .int(45)
            m.page = .detail("d19"); render(root, f("water-heater"))
            m.states["d19"]?.values["2.3"] = .bool(false); render(root, f("water-heater-idle"))
            m.states["d19"]?.values["2.1"] = .bool(false); render(root, f("water-heater-off"))
            m.states["d19"]?.values["2.1"] = .bool(true)
            m.states["d19"]?.values["2.3"] = .bool(true)
            m.page = .detail("d20"); render(root, f("curtain"))
            m.states["d20"]?.values["2.1"] = .int(50)
            m.states["d20"]?.values["2.2"] = .int(50); render(root, f("curtain-half"))
            m.states["d20"]?.values["2.1"] = .int(0)
            m.states["d20"]?.values["2.2"] = .int(0); render(root, f("curtain-closed"))
            m.states["d20"]?.values["2.1"] = .int(100)
            m.states["d20"]?.values["2.2"] = .int(100)
            m.page = .detail("d21"); render(root, f("air-purifier"))
            m.states["d21"]?.values["2.1"] = .bool(false); render(root, f("air-purifier-off"))
            m.states["d21"]?.values["2.1"] = .bool(true)
            m.page = .detail("d22"); render(root, f("heater"))
            m.states["d22"]?.values["2.1"] = .bool(false); render(root, f("heater-off"))
            m.states["d22"]?.values["2.1"] = .bool(true)
            m.page = .detail("d7"); render(root, f("dehumidifier-off"))
            m.states["d7"]?.values["2.1"] = .bool(true); render(root, f("dehumidifier"))
            m.states["d7"]?.values["2.6"] = .bool(true); render(root, f("dehumidifier-tank-full"))
            m.states["d7"]?.values["2.6"] = .bool(false)
            m.states["d7"]?.values["2.1"] = .bool(false)
            m.page = .detail("d23"); render(root, f("speaker"))
            m.states["d23"]?.values["2.1"] = .int(2); render(root, f("speaker-idle"))
            m.states["d23"]?.values["2.1"] = .int(1)
            m.page = .detail("d24"); render(root, f("cooker"))
            m.states["d24"]?.values["2.1"] = .int(2)
            m.states["d24"]?.values["2.3"] = .int(0); render(root, f("cooker-idle"))
            m.states["d24"]?.values["2.1"] = .int(1)
            m.states["d24"]?.values["2.3"] = .int(25)
            m.page = .detail("d28"); render(root, f("kettle"))
            m.states["d28"]?.values["2.1"] = .int(2); render(root, f("kettle-idle"))
            m.states["d28"]?.values["2.1"] = .int(1)
            m.page = .detail("d29"); render(root, f("dishwasher"))
            m.states["d29"]?.values["2.1"] = .int(2); render(root, f("dishwasher-idle"))
            m.states["d29"]?.values["2.1"] = .int(1)
            m.page = .detail("d30"); render(root, f("juicer"))
            m.states["d30"]?.values["2.1"] = .int(2); render(root, f("juicer-idle"))
            m.states["d30"]?.values["2.1"] = .int(1)
            m.page = .detail("d31"); render(root, f("ihcooker"))
            m.states["d31"]?.values["2.1"] = .int(2); render(root, f("ihcooker-idle"))
            m.states["d31"]?.values["2.1"] = .int(1)
            m.page = .detail("d32"); render(root, f("mfcp"))
            m.states["d32"]?.values["2.1"] = .int(2); m.states["d32"]?.values["2.3"] = .int(0); render(root, f("mfcp-idle"))
            m.states["d32"]?.values["2.1"] = .int(1); m.states["d32"]?.values["2.3"] = .int(18)
            m.page = .detail("d33"); render(root, f("wall-switch"))
            m.states["d33"]?.values["2.1"] = .bool(false); render(root, f("wall-switch-idle"))
            m.states["d33"]?.values["2.1"] = .bool(true)
            m.page = .detail("d34"); render(root, f("hood"))
            m.states["d34"]?.values["2.1"] = .bool(false); render(root, f("hood-idle"))
            m.page = .detail("d35"); render(root, f("lock"))
            m.states["d35"]?.values["2.1"] = .bool(false); render(root, f("lock-idle"))
            m.states["d35"]?.values["2.1"] = .bool(true)
            m.page = .detail("d36"); render(root, f("airer"))
            m.states["d36"]?.values["3.1"] = .bool(false); m.states["d36"]?.values["2.1"] = .int(0); m.states["d36"]?.values["2.2"] = .int(0)
            render(root, f("airer-idle"))
            m.states["d36"]?.values["3.1"] = .bool(true); m.states["d36"]?.values["2.1"] = .int(100); m.states["d36"]?.values["2.2"] = .int(100)
            m.page = .detail("d37"); render(root, f("clock"))
            m.states["d37"]?.values["2.1"] = .bool(false); render(root, f("clock-idle"))
            m.states["d37"]?.values["2.1"] = .bool(true)
            m.page = .detail("d38"); render(root, f("smoke"))
            m.states["d38"]?.values["2.1"] = .bool(true); render(root, f("smoke-alarm"))
            m.states["d38"]?.values["2.1"] = .bool(false)
            m.page = .detail("d39"); render(root, f("gas"))
            m.states["d39"]?.values["2.1"] = .bool(true); render(root, f("gas-alarm"))
            m.states["d39"]?.values["2.1"] = .bool(false)
            m.page = .detail("d59"); render(root, f("vibration"))
            m.states["d59"]?.values["2.1"] = .bool(true); render(root, f("vibration-active"))
            m.states["d59"]?.values["2.1"] = .bool(false)
            m.page = .detail("d40"); render(root, f("gateway"))
            m.states["d40"]?.values["2.1"] = .bool(false); render(root, f("gateway-idle"))
            m.states["d40"]?.values["2.1"] = .bool(true)
            m.page = .detail("d41"); render(root, f("bath-heater"))
            m.states["d41"]?.values["2.1"] = .bool(false); m.states["d41"]?.values["3.1"] = .bool(false)
            render(root, f("bath-heater-idle"))
            m.states["d41"]?.values["2.1"] = .bool(true); m.states["d41"]?.values["3.1"] = .bool(true)
            m.page = .detail("d42"); render(root, f("water-dispenser"))
            m.states["d42"]?.values["2.1"] = .bool(false); render(root, f("water-dispenser-idle"))
            m.states["d42"]?.values["2.1"] = .bool(true)
            m.page = .detail("d43"); render(root, f("air-monitor"))
            if let index = m.devices.firstIndex(where: { $0.did == "d43" }) {
                m.devices[index].isOnline = false; render(root, f("air-monitor-idle"))
                m.devices[index].isOnline = true
            }
            m.page = .detail("d44"); render(root, f("scale"))
            if let index = m.devices.firstIndex(where: { $0.did == "d44" }) {
                m.devices[index].isOnline = false; render(root, f("scale-idle"))
                m.devices[index].isOnline = true
            }
            m.page = .detail("d45"); render(root, f("ir-remote"))
            if let index = m.devices.firstIndex(where: { $0.did == "d45" }) {
                m.devices[index].isOnline = false; render(root, f("ir-remote-idle"))
                m.devices[index].isOnline = true
            }
            m.page = .detail("d46"); render(root, f("oven"))
            if let index = m.devices.firstIndex(where: { $0.did == "d46" }) {
                m.devices[index].isOnline = false; render(root, f("oven-idle"))
                m.devices[index].isOnline = true
            }
            m.page = .detail("d47"); render(root, f("wireless-switch"))
            if let index = m.devices.firstIndex(where: { $0.did == "d47" }) {
                m.devices[index].isOnline = false; render(root, f("wireless-switch-idle"))
                m.devices[index].isOnline = true
            }
            m.page = .detail("d48"); render(root, f("microwave"))
            m.states["d48"]?.values["2.1"] = .bool(false); render(root, f("microwave-idle"))
            m.states["d48"]?.values["2.1"] = .bool(true)
            m.page = .detail("d49"); render(root, f("pet-feeder"))
            m.states["d49"]?.values["2.1"] = .bool(false); render(root, f("pet-feeder-idle"))
            m.states["d49"]?.values["2.1"] = .bool(true)
            m.page = .detail("d50"); render(root, f("pet-waterer"))
            m.states["d50"]?.values["2.1"] = .bool(false); render(root, f("pet-waterer-idle"))
            m.states["d50"]?.values["2.1"] = .bool(true)
            m.page = .detail("d51"); render(root, f("litter-box"))
            m.states["d51"]?.values["2.1"] = .bool(false); render(root, f("litter-box-idle"))
            m.states["d51"]?.values["2.1"] = .bool(true)
            m.page = .detail("d52"); render(root, f("hair-dryer"))
            m.states["d52"]?.values["2.1"] = .bool(false); render(root, f("hair-dryer-idle"))
            m.states["d52"]?.values["2.1"] = .bool(true)
            m.page = .detail("d53"); render(root, f("air-fryer"))
            m.states["d53"]?.values["2.1"] = .int(1); render(root, f("air-fryer-idle"))
            m.states["d53"]?.values["2.1"] = .int(4)
            m.page = .detail("d54"); render(root, f("steamer"))
            m.states["d54"]?.values["2.1"] = .int(1); render(root, f("steamer-idle"))
            m.states["d54"]?.values["2.1"] = .int(4)
            m.page = .detail("d55"); render(root, f("coffee-machine"))
            m.states["d55"]?.values["2.1"] = .bool(false); m.states["d55"]?.values["2.2"] = .int(1); render(root, f("coffee-machine-idle"))
            m.states["d55"]?.values["2.1"] = .bool(true); m.states["d55"]?.values["2.2"] = .int(2)
            m.page = .detail("d56"); render(root, f("router"))
            m.states["d56"]?.values["2.1"] = .bool(false); m.states["d56"]?.values["2.2"] = .int(0); render(root, f("router-idle"))
            m.states["d56"]?.values["2.1"] = .bool(true); m.states["d56"]?.values["2.2"] = .int(1)
            m.page = .detail("d57"); render(root, f("projector"))
            m.states["d57"]?.values["2.1"] = .bool(false); m.states["d57"]?.values["2.2"] = .int(0); render(root, f("projector-idle"))
            m.states["d57"]?.values["2.1"] = .bool(true); m.states["d57"]?.values["2.2"] = .int(1)
            m.page = .detail("d58"); render(root, f("toilet"))
            m.states["d58"]?.values["2.1"] = .bool(false); m.states["d58"]?.values["2.2"] = .int(0); m.states["d58"]?.values["2.4"] = .bool(false); render(root, f("toilet-idle"))
            m.states["d58"]?.values["2.1"] = .bool(true); m.states["d58"]?.values["2.2"] = .int(1); m.states["d58"]?.values["2.4"] = .bool(true)
            m.states["d34"]?.values["2.1"] = .bool(true)
            m.page = .detail("d25"); render(root, f("purifier"))
            m.page = .detail("d26"); render(root, f("motion"))
            m.page = .detail("d27"); render(root, f("printer"))
            m.states["d27"]?.values["2.1"] = .int(2); render(root, f("printer-idle"))
            m.states["d27"]?.values["2.1"] = .int(1)
            m.page = .detail("d6"); render(root, f("thermo-history"), size: CGSize(width: 360, height: 900))
            m.page = .detail("d12"); render(root, f("contact-history"), size: CGSize(width: 360, height: 640))
            LiveControls.snapshotWatching = true
            m.page = .detail("d10"); render(root, f("camera-live")); m.page = .detail("d11"); render(root, f("doorbell-live"))
            LiveControls.snapshotWatching = false
            render(ArtGallery(), f("art-gallery"), size: ArtGallery.size)
            m.page = .settings; render(root, f("settings")); render(AgentSettingsSection().padding(12).frame(maxHeight: .infinity, alignment: .top).background(Theme.bg).environmentObject(m), f("agent"), size: CGSize(width: 360, height: 420))
            m.page = .list; m.showHidden = true; render(root, f("list-hidden")); m.showHidden = false
            m.editingOrder = true; render(root, f("list-reorder")); m.editingOrder = false
            render(NotifySettingsSection().padding(12).frame(maxHeight: .infinity, alignment: .top).background(Theme.bg).environmentObject(m), f("notify-settings"), size: CGSize(width: 360, height: 470))
            GlanceStore.shared.items = [GlanceItem(did: "d6", kind: .temperature), GlanceItem(did: "d6", kind: .humidity), GlanceItem(did: "d5", kind: .power)]
            render(GlanceSettingsSection().padding(12).frame(maxHeight: .infinity, alignment: .top).background(Theme.bg).environmentObject(m), f("glance-settings"), size: CGSize(width: 360, height: 300))
            render(MenuLabel(model: m).padding(.horizontal, 10).frame(height: 24).background(.bar).font(.system(size: 13)), f("glance-menubar"), size: CGSize(width: 200, height: 24))
            GlanceStore.shared.items = []
            m.session = nil; m.qrImage = qr("https://github.com/Beastry/MijiaBar"); m.loginStatus = L("打开米家 App 扫一扫，并在手机上确认登录", "Scan with the Mi Home app")
            render(root, f("login"))
        }
        if liveQR {
            // 真实请求 account.xiaomi.com 拿二维码（不轮询、不登录），验证二维码页面能渲染
            var done = false
            Task {
                do {
                    let ql = QRLogin(); let t = try await ql.start()
                    m.qrImage = NSImage(data: try await ql.image(t)); m.loginStatus = "live QR: " + t.qrURL.host!
                } catch { m.loginStatus = "live QR error: \(error.localizedDescription)" }
                done = true
            }
            while !done { RunLoop.main.run(until: Date().addingTimeInterval(0.1)) }
            print(m.loginStatus)
            render(root, out.appendingPathComponent("login-live.png"))
        }
        exit(0)
    }

    /// 录一段空调卡片动画（制冷 → 制热 → 关机 → 开机），README 动图由此生成
    /// scene: ac（默认，README 动图）、fan、light、plug —— 用来逐帧检查各类设备的状态动画
    static func gif(to path: String, scene: String = "ac", fps: Double = 20) {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let m = AppModel(mock: true)
        let size = CGSize(width: 360, height: 560)
        let host = NSHostingView(rootView: RootView().environmentObject(m).frame(width: size.width, height: size.height))
        host.frame = CGRect(origin: .zero, size: size)
        let win = NSWindow(contentRect: host.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        win.appearance = NSAppearance(named: .darkAqua)
        win.contentView = host
        win.orderFrontRegardless()
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))
        guard let d1 = m.device("d1"), let d2 = m.device("d2"), let d3 = m.device("d3"), let d4 = m.device("d4"), let d5 = m.device("d5") else { exit(1) }
        // (时间点, 动作)
        let scripts: [String: [(Double, () -> Void)]] = [
            "ac": [
                (0.4, { m.open(d1) }),
                (2.6, { m.write(d1, "mode", .string("heat")); m.write(d1, "tar_temp", .int(28)) }),
                (4.4, { m.write(d1, "ver_swing", .string("off")) }),
                (5.4, { m.toggle(d1) }),
                (6.6, { m.toggle(d1) }),
                (8.2, { m.back() }),
                (9.2, { m.open(d2) }),
            ],
            // 风扇：开机加速 → 调到最高档 → 停止摆头 → 关机滑行
            "fan": [(0.4, { m.open(d4) }), (1.2, { m.toggle(d4) }), (3.4, { m.write(d4, "2.2", .int(4)) }),
                    (5.2, { m.write(d4, "2.4", .bool(false)) }), (6.6, { m.toggle(d4) })],
            // 灯：调暗 → 冷白 → 关灯 → 开灯
            "light": [(0.4, { m.open(d3) }), (1.6, { m.write(d3, "2.2", .int(20)) }), (3.0, { m.write(d3, "2.3", .int(6500)) }),
                      (4.6, { m.toggle(d3) }), (6.2, { m.toggle(d3) })],
            // 插座：大功率 → 断电 → 通电 → 小功率
            "plug": [(0.4, { m.open(d5) }), (1.8, { m.write(d5, "11.2", .double(1800)) }), (3.6, { m.toggle(d5) }),
                     (5.0, { m.toggle(d5) }), (6.6, { m.write(d5, "11.2", .double(3)) })],
        ]
        guard let script = scripts[scene] else { print("unknown scene \(scene); use ac, fan, light or plug"); exit(1) }
        // 截图本身较慢，按每帧实际耗时写入延迟，回放速度与真实一致
        var frames: [(CGImage, Double)] = []
        let total = scene == "ac" ? 10.4 : 9.0, start = Date()
        var next = 0, last = start
        while Date().timeIntervalSince(start) < total {
            while next < script.count, script[next].0 <= Date().timeIntervalSince(start) { script[next].1(); next += 1 }
            RunLoop.main.run(until: Date().addingTimeInterval(1 / fps))
            host.layoutSubtreeIfNeeded()
            // 1x 分辨率，控制动图体积
            if let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width), pixelsHigh: Int(size.height), bitsPerSample: 8,
                                          samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) {
                rep.size = size
                host.cacheDisplay(in: host.bounds, to: rep)
                let now = Date()
                if let img = rep.cgImage { frames.append((img, now.timeIntervalSince(last))) }
                last = now
            }
        }
        guard let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, UTType.gif.identifier as CFString, frames.count, nil) else { exit(1) }
        CGImageDestinationSetProperties(dst, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
        for (f, delay) in frames {
            CGImageDestinationAddImage(dst, f, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFUnclampedDelayTime: delay, kCGImagePropertyGIFDelayTime: delay]] as CFDictionary)
        }
        CGImageDestinationFinalize(dst)
        print("gif \(path) (\(frames.count) frames)")
        exit(0)
    }

    static func icon(to path: String) {
        // macOS 图标模板：1024 画布上 824 的圆角主体居中，留出投影的位置
        let v = BrandMark(size: 824, shadow: false).shadow(color: .black.opacity(0.3), radius: 14, y: 12).frame(width: 1024, height: 1024)
        let r = ImageRenderer(content: v.frame(width: 1024, height: 1024)); r.scale = 1
        if let img = r.nsImage, let tiff = img.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff) {
            try? rep.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
            print("icon \(path)")
        }
        exit(0)
    }
}

extension AppModel {
    /// 演示用：最近 60 天、每 10 分钟一个读数的插座功率（白天高、夜里低），只在内存里
    static func demoPowerSeries() -> Series {
        var s = Series(); let now = Date(); let start = now.addingTimeInterval(-60 * 86400)
        var t = start; var i = 0
        while t < now {
            let h = Double(Calendar.current.component(.hour, from: t))
            let base = (9...22).contains(Int(h)) ? 42.0 : 6.0
            let w = base + 10 * sin(Double(i) / 7) + Double((i * 37) % 11)
            History.record(&s, w, at: t, minInterval: 0, energy: true)
            t = t.addingTimeInterval(600); i += 1
        }
        return s
    }
    /// 演示用：最近 7 天、每 15 分钟一个、按日起伏的读数
    static func demoWave(_ mid: Double, _ amp: Double) -> Series {
        var s = Series(); let now = Date(); var t = now.addingTimeInterval(-7 * 86400); var i = 0
        while t < now {
            let h = Double(Calendar.current.component(.hour, from: t)) + Double(Calendar.current.component(.minute, from: t)) / 60
            History.record(&s, ((mid + amp * sin((h - 9) / 24 * 2 * .pi) + Double(i % 5) * 0.06) * 10).rounded() / 10, at: t, minInterval: 0)
            t = t.addingTimeInterval(900); i += 1
        }
        return s
    }
    /// 演示用：几次开 / 关
    static func demoToggles(start: Double = 1) -> Series {
        var s = Series(); let now = Date()
        for (i, back) in [26.0, 9.5, 9.2, 3.1, 2.8, 0.4].enumerated() {
            History.record(&s, (i % 2 == 0) == (start == 1) ? 1 : 0, at: now.addingTimeInterval(-back * 3600), minInterval: 0)
        }
        return s
    }
}
