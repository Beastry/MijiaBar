import SwiftUI
import MijiaCore

/// 按设备类型分发到专门设计的详情页
struct TypeDetailView: View {
    @EnvironmentObject var m: AppModel
    let device: Device
    let state: DeviceState
    var body: some View {
        let dc = DC(device: device, state: state)
        switch device.category {
        case .fan: FanDetail(dc: dc)
        case .hood: HoodDetail(dc: dc)
        case .lock: LockDetail(dc: dc)
        case .airer: AirerDetail(dc: dc)
        case .clock: ClockDetail(dc: dc)
        case .gateway: GatewayDetail(dc: dc)
        case .router: RouterDetail(dc: dc)
        case .projector: ProjectorDetail(dc: dc)
        case .toilet: ToiletDetail(dc: dc)
        case .bathHeater: BathHeaterDetail(dc: dc)
        case .humidifier: HumidifierDetail(dc: dc)
        case .vacuum: VacuumDetail(dc: dc)
        case .fridge: FridgeDetail(dc: dc)
        case .washer: WasherDetail(dc: dc)
        case .waterHeater: WaterHeaterDetail(dc: dc)
        case .curtain: CurtainDetail(dc: dc)
        case .light: LightDetail(dc: dc)
        case .plug:
            if device.form == .wallSwitch { WallSwitchDetail(dc: dc) }
            else { PlugDetail(dc: dc) }
        case .tv: TVDetail(dc: dc)
        case .speaker: SpeakerDetail(dc: dc)
        case .camera: CameraDetail(dc: dc)
        case .printer: PrinterDetail(dc: dc)
        case .kitchen:
            if device.form == .kettle { KettleDetail(dc: dc) }
            else if device.form == .dishwasher { DishwasherDetail(dc: dc) }
            else if device.form == .juicer { JuicerDetail(dc: dc) }
            else if device.form == .ihcooker { IHCookerDetail(dc: dc) }
            else if device.form == .mfcp { MfcpDetail(dc: dc) }
            else { CookerDetail(dc: dc) }
        case .purifier: PurifierDetail(dc: dc)
        case .waterDispenser: WaterDispenserDetail(dc: dc)
        case .airMonitor: AirMonitorDetail(dc: dc)
        case .scale: ScaleDetail(dc: dc)
        case .irRemote: IRRemoteDetail(dc: dc)
        case .oven: OvenDetail(dc: dc)
        case .wirelessSwitch: WirelessSwitchDetail(dc: dc)
        case .microwave: MicrowaveDetail(dc: dc)
        case .petFeeder: PetFeederDetail(dc: dc)
        case .petWaterer: PetWatererDetail(dc: dc)
        case .litterBox: LitterBoxDetail(dc: dc)
        case .hairDryer: HairDryerDetail(dc: dc)
        case .airFryer: AirFryerDetail(dc: dc)
        case .steamer: SteamerDetail(dc: dc)
        case .coffeeMachine: CoffeeMachineDetail(dc: dc)
        case .heater: HeaterDetail(dc: dc)
        case .dehumidifier: DehumidifierDetail(dc: dc)
        case .sensor: SensorDetail(dc: dc)
        case .airPurifier: AirPurifierDetail(dc: dc)
        default: DeviceCardView(device: device, state: state).frame(width: cardWidth)
        }
    }
}

/// 还没有状态时（读取中、离线、读取失败）的详情卡片：和正常详情页同一个 TypeShell，插画是该设备关着的样子，
/// 读到状态后原地换成真正的卡片，不会从页面中央的转圈跳到一张卡片
struct DeviceStatusCard: View {
    @EnvironmentObject var m: AppModel
    enum Kind: Equatable { case loading, offline, failed(String) }
    let device: Device
    let kind: Kind
    var body: some View {
        let tint = device.category.color
        let title: String = {
            switch kind {
            case .loading: return L("正在读取状态…", "Reading state…")
            case .offline: return L("设备离线", "Device offline")
            case .failed: return L("读取失败", "Couldn't read state")
            }
        }()
        TypeShell(device: device, tint: tint, isOn: false, title: title, subtitle: zhCategory(device.category)) {
            offArt(device, tint: tint)
        } content: {
            switch kind {
            case .loading:
                ProgressView().controlSize(.small).frame(height: 40)
            case .offline:
                Text(L("请检查设备的电源和网络连接", "Check the device's power and network connection"))
                    .font(.system(size: 11)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            case .failed(let e):
                Text(e).font(.system(size: 11)).foregroundStyle(.secondary).multilineTextAlignment(.center).lineLimit(4).textSelection(.enabled)
                Button(action: retry) {
                    WideButtonFace(title: L("重试", "Retry"), icon: "arrow.clockwise", tint: tint)
                }
                .buttonStyle(.pressable).hoverHighlight().detailKeyboardAction(retry)
            }
        }
    }
    private func retry() {
        m.stateErrors[device.did] = nil
        Task { await m.loadState(device) }
    }
}

/// 设备关着时的插画（没有读数时用）
@MainActor @ViewBuilder func offArt(_ d: Device, tint: Color) -> some View {
    switch d.category {
    case .hood: HoodArt(on: false, tint: tint)
    case .lock: LockArt(locked: false, tint: tint)
    case .airer: AirerArt(lowered: false, lightOn: false, tint: tint)
    case .clock: ClockArt(on: false, tint: tint)
    case .gateway: GatewayArt(on: false, tint: tint)
    case .router: RouterArt(on: false, tint: tint)
    case .projector: ProjectorArt(on: false, tint: tint)
    case .toilet: ToiletArt(on: false, tint: tint)
    case .bathHeater: BathHeaterArt(on: false, tint: tint)
    case .ac: ACIllustration(on: false, tint: tint)
    case .fan: FanArt(on: false, level: 0.5, swing: false, tint: tint)
    case .light: BulbArt(on: false, brightness: 0.7, kelvin: nil)
    case .plug:
        if d.form == .wallSwitch { WallSwitchArt(on: false, tint: tint) }
        else { PlugArt(on: false, watts: nil, tint: tint) }
    case .tv: TVArt(on: false, playing: false, tint: tint)
    case .speaker: SpeakerArt(playing: false, volume: 0.5, tint: tint)
    case .camera: if d.form == .doorbell { DoorbellArt(on: false, tint: tint) } else { CameraArt(on: false, tint: tint) }
    case .printer: PrinterArt(busy: false, error: false, tint: tint)
    case .kitchen:
        if d.form == .kettle { KettleArt(boiling: false, tint: tint) }
        else if d.form == .dishwasher { DishwasherArt(washing: false, tint: tint) }
        else if d.form == .juicer { JuicerArt(blending: false, tint: tint) }
        else if d.form == .ihcooker { IHCookerArt(heating: false, tint: tint) }
        else if d.form == .mfcp { MfcpArt(cooking: false, tint: tint) }
        else { CookerArt(cooking: false, tint: tint) }
    case .purifier: PurifierArt(on: false, filter: nil, tint: tint)
    case .waterDispenser: WaterDispenserArt(on: false, tint: tint)
    case .airMonitor: AirMonitorArt(on: false, tint: tint)
    case .scale: ScaleArt(on: false, tint: tint)
    case .irRemote: IRRemoteArt(on: false, tint: tint)
    case .oven: OvenArt(on: false, tint: tint)
    case .wirelessSwitch: WirelessSwitchArt(on: false, tint: tint)
    case .microwave: MicrowaveArt(on: false, tint: tint)
    case .petFeeder: PetFeederArt(on: false, tint: tint)
    case .petWaterer: PetWatererArt(on: false, tint: tint)
    case .litterBox: LitterBoxArt(on: false, tint: tint)
    case .hairDryer: HairDryerArt(on: false, tint: tint)
    case .airFryer: AirFryerArt(on: false, tint: tint)
    case .steamer: SteamerArt(on: false, tint: tint)
    case .coffeeMachine: CoffeeMachineArt(on: false, tint: tint)
    case .heater: HeaterArt(on: false, level: 0.3, tint: tint)
    case .dehumidifier: DehumidifierArt(on: false, level: 0.3, tint: tint)
    case .humidifier: HumidifierArt(on: false, tint: tint)
    case .vacuum: VacuumArt(on: false, busy: false, tint: tint)
    case .sensor:
        switch d.form {
        case .motion: MotionSensorArt(on: false, tint: tint)
        case .contact: ContactSensorArt(on: false, open: nil, tint: tint)
        case .leak: LeakSensorArt(on: false, wet: nil, tint: tint)
        case .smoke: SmokeArt(on: false, alarm: nil, tint: tint)
        case .gas: GasArt(on: false, alarm: nil, tint: tint)
        case .vibration: VibrationArt(on: false, active: nil, tint: tint)
        default: ThermoArt(temp: nil, tint: tint)
        }
    case .fridge: FridgeArt(on: false, tint: tint)
    case .washer: WasherArt(on: false, busy: false, tint: tint)
    case .waterHeater: WaterHeaterArt(on: false, heating: false, tint: tint)
    case .curtain: CurtainArt(position: 0, tint: tint)
    case .other: GenericArt(on: false, tint: tint)
    case .airPurifier: AirPurifierArt(on: false, level: 0.5, tint: tint)
    }
}

extension View {
    /// 底部按钮行：等宽排列
    func tileRow() -> some View { self.frame(maxWidth: .infinity) }
}

@MainActor private func powerHandler(_ m: AppModel, _ d: Device) -> (() -> Void)? {
    guard let p = m.powerInfo(d) else { return nil }
    return { m.write(d, p.key, p.isOn ? p.off : p.on) }
}
private func joined(_ parts: [String?]) -> String { parts.compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ") }

// MARK: 风扇
struct FanDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Color.teal
        let on = m.powerInfo(d)?.isOn ?? false
        let level = dc.spec?.controlServices.flatMap(\.properties).first { $0.name == "fan-level" && $0.options != nil } ?? dc.p("fan-level") ?? dc.p("speed-level")
        let swing = dc.p("horizontal-swing")
        TypeShell(device: d, tint: tint, isOn: on, title: on ? L("已开启", "On") : L("已关闭", "Off"),
                  subtitle: joined([L("风扇", "Fan"), dc.text(dc.p("mode", in: "fan")), dc.bool(swing) == true ? L("摆头中", "Oscillating") : nil]),
                  powerOn: on, onPower: powerHandler(m, d)) {
            FanArt(on: on, level: propFraction(level, dc.num(level)), swing: dc.bool(swing) ?? false, tint: tint)
        } content: {
            BigValue(value: dc.text(level), caption: L("风速", "Speed"), dim: !on)
            if let level { PropSlider(dc: dc, prop: level, colors: [Color(red: 0.6, green: 0.92, blue: 0.88), .teal, Color(red: 0.2, green: 0.5, blue: 0.9)], enabled: on) }
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("mode", in: "fan"), title: L("模式", "Mode"), icon: "wind", tint: tint)
                PropTile(dc: dc, prop: swing, title: L("摆头", "Oscillate"), icon: "arrow.left.and.right", tint: tint)
                PropTile(dc: dc, prop: dc.p("horizontal-swing-included-angle") ?? dc.p("horizontal-angle"), title: L("摆头角度", "Angle"), icon: "angle", tint: tint)
                PropTile(dc: dc, prop: dc.p("physical-controls-locked"), title: L("童锁", "Child lock"), icon: "lock", tint: tint)
            }
        }
    }
}

// MARK: 灯
struct LightDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let d = dc.device, on = m.powerInfo(d)?.isOn ?? false
        let bri = dc.p("brightness"), ct = dc.p("color-temperature")
        let k = dc.num(ct)
        let tint = on ? kelvinColor(k ?? 3500) : Color.yellow
        TypeShell(device: d, tint: Color.orange, isOn: on, title: on ? L("已开灯", "On") : L("已关灯", "Off"),
                  subtitle: joined([L("灯", "Light"), k.map { "\(Int($0))K" }, dc.text(dc.p("mode", in: "light"))]),
                  powerOn: on, onPower: powerHandler(m, d)) {
            BulbArt(on: on, brightness: propFraction(bri, dc.num(bri)), kelvin: k)
        } content: {
            BigValue(value: dc.num(bri).map { "\(Int($0))" }, unit: "%", caption: L("亮度", "Brightness"), dim: !on)
            if let bri { PropSlider(dc: dc, prop: bri, colors: [Color(red: 0.45, green: 0.38, blue: 0.28), Color(red: 1, green: 0.78, blue: 0.35), Color(red: 1, green: 0.96, blue: 0.85)], enabled: on) }
            HStack(spacing: 8) {
                if let ct, let r = ct.range, r.count >= 2 {
                    let clamp = { (v: Double) in min(max(v, r[0]), r[1]) }
                    PresetTile(dc: dc, prop: ct, title: L("色温", "Color temp"), icon: "thermometer.sun", tint: tint,
                               presets: [(L("暖光", "Warm"), clamp(2700)), (L("柔和", "Soft"), clamp(3500)), (L("自然", "Neutral"), clamp(4500)), (L("冷白", "Cool"), clamp(6500))])
                }
                if let mode = dc.p("mode", in: "light"), (mode.options?.count ?? 0) > 1 {
                    PropTile(dc: dc, prop: mode, title: L("场景", "Scene"), icon: "sparkles", tint: tint)
                }
                if let bri {
                    PresetTile(dc: dc, prop: bri, title: L("亮度预设", "Presets"), icon: "sun.max", tint: tint,
                               presets: [(L("夜灯 10%", "10%"), 10), (L("柔光 40%", "40%"), 40), (L("明亮 70%", "70%"), 70), (L("最亮 100%", "100%"), 100)])
                }
            }
        }
    }
}

// MARK: 插座
struct PlugDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Color.green
        let on = m.powerInfo(d)?.isOn ?? false
        let w = dc.num(dc.p("electric-power"))
        TypeShell(device: d, tint: tint, isOn: on, title: on ? L("通电中", "Powered") : L("已断电", "Off"),
                  subtitle: joined([L("智能插座", "Smart plug"), dc.text(dc.p("fault")).flatMap { $0 == trValue("No Faults") ? nil : $0 }]),
                  powerOn: on, onPower: powerHandler(m, d)) {
            PlugArt(on: on, watts: w, tint: tint)
        } content: {
            BigValue(value: w.map { fmt1($0) }, unit: "W", caption: L("实时功率", "Power"), dim: !on)
            ReadoutRow(items: [("thermometer.medium", dc.num(dc.p("temperature")).map { "\(Int($0))°C" }),
                               ("chart.bar.fill", dc.num(dc.p("power-consumption")).map { L("累计 ", "Total ") + fmt1($0) })], tint: tint)
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("on", in: "indicator-light"), title: L("指示灯", "Indicator"), icon: "lightbulb.led", tint: tint)
                PropTile(dc: dc, prop: dc.p("physical-controls-locked"), title: L("童锁", "Child lock"), icon: "lock", tint: tint)
                PresetTile(dc: dc, prop: dc.p("default-power-on-state"), title: L("来电状态", "Power-on"), icon: "arrow.clockwise.circle", tint: tint,
                           presets: [(L("断电", "Off"), 0), (L("通电", "On"), 1), (L("记忆", "Last"), 2)])
            }
            PowerHistoryCard(device: d, tint: tint)
        }
    }
}

struct HoodDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var on: Bool { dc.bool(dc.spec?.mainOnProperty) ?? false }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: on ? L("已打开", "On") : L("已关闭", "Off"),
                  subtitle: L("油烟机", "Range hood"), powerOn: on,
                  onPower: dc.spec?.mainOnProperty.map { prop in { m.write(device, prop.key, .bool(!on)) } }) {
            HoodArt(on: on, tint: tint)
        } content: {
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("fan-level"), title: L("风速", "Fan"), icon: "wind", tint: tint)
                PropTile(dc: dc, prop: dc.p("on", in: "light"), title: L("照明", "Light"), icon: "lightbulb", tint: tint)
            }
        }
    }
}

struct LockDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var lockProperty: SpecProperty? { [dc.p("locked"), dc.p("lock")].compactMap { $0 }.first { $0.format == "bool" } }
    var locked: Bool { dc.bool(lockProperty) ?? false }
    var body: some View {
        let device = dc.device, tint = device.category.color
        let power = dc.spec?.mainOnProperty
        TypeShell(device: device, tint: tint, isOn: locked, title: locked ? L("已上锁", "Locked") : L("已解锁", "Unlocked"),
                  subtitle: L("门锁", "Door lock"), powerOn: dc.bool(power),
                  onPower: power.map { prop in { m.write(device, prop.key, .bool(!(dc.bool(prop) ?? false))) } }) {
            LockArt(locked: locked, tint: tint)
        } content: {
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("door-state"), title: L("门状态", "Door state"), icon: "door.left.hand.closed", tint: tint)
                PropTile(dc: dc, prop: dc.p("battery-level"), title: L("电量", "Battery"), icon: "battery.75percent", tint: tint)
                PropTile(dc: dc, prop: lockProperty, title: L("门锁", "Door lock"), icon: "lock.fill", tint: tint)
            }
        }
    }
}

struct AirerDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var light: SpecProperty? { dc.p("on", in: "light") ?? dc.p("on") }
    var power: SpecProperty? { light.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } ?? dc.spec?.mainOnProperty }
    var position: SpecProperty? { dc.p("current-position") ?? dc.p("target-position") }
    var lowered: Bool { (dc.num(position) ?? 0) > 0 }
    var on: Bool { dc.bool(power) ?? lowered }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on,
                  title: power != nil ? (on ? L("已开启", "On") : L("已关闭", "Off")) : (lowered ? L("已降下", "Lowered") : L("已升起", "Raised")),
                  subtitle: L("晾衣架", "Clothes airer"), powerOn: dc.bool(power),
                  onPower: power.map { prop in { m.write(device, prop.key, .bool(!on)) } }) {
            AirerArt(lowered: lowered, lightOn: dc.bool(light) ?? false, tint: tint)
        } content: {
            if let target = primarySliderProp(dc) { PropSlider(dc: dc, prop: target, colors: [.gray, tint], enabled: true) }
            HStack(spacing: 8) {
                if let light { PropTile(dc: dc, prop: light, title: L("照明", "Light"), icon: "lightbulb", tint: tint) }
                if let position { PropTile(dc: dc, prop: position, title: L("当前位置", "Position"), icon: "arrow.up.and.down", tint: tint) }
                if let drying = dc.p("drying") { PropTile(dc: dc, prop: drying, title: L("烘干", "Drying"), icon: "wind", tint: tint) }
            }
        }
    }
}

struct BathHeaterDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var light: SpecProperty? { dc.p("on", in: "light") ?? dc.p("on") }
    var power: SpecProperty? { light.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var heating: SpecProperty? { dc.p("heating") ?? dc.p("on", in: "ptc-bath-heater") }
    var ventilation: SpecProperty? { dc.p("ventilation") }
    var blow: SpecProperty? { dc.p("blow") }
    var lightOn: Bool { dc.bool(light) ?? false }
    var on: Bool { [light, heating, ventilation, blow].contains { dc.bool($0) == true } }
    var title: String {
        if dc.bool(heating) == true { return L("加热中", "Heating") }
        if dc.bool(ventilation) == true { return L("换气中", "Ventilating") }
        if dc.bool(blow) == true { return L("吹风中", "Blowing") }
        return lightOn ? L("照明已开", "Light on") : L("已关闭", "Off")
    }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("浴霸", "Bath heater"),
                  powerOn: dc.bool(light), onPower: power.map { prop in { m.write(device, prop.key, .bool(!lightOn)) } }) {
            BathHeaterArt(on: on, tint: tint)
        } content: {
            if let brightness = primarySliderProp(dc) { PropSlider(dc: dc, prop: brightness, colors: [.gray, tint], enabled: lightOn) }
            HStack(spacing: 8) {
                if let heating { PropTile(dc: dc, prop: heating, title: L("加热", "Heating"), icon: "flame", tint: tint) }
                if let ventilation { PropTile(dc: dc, prop: ventilation, title: L("换气", "Ventilation"), icon: "arrow.triangle.2.circlepath", tint: tint) }
                if let blow { PropTile(dc: dc, prop: blow, title: L("吹风", "Blow"), icon: "wind", tint: tint) }
            }
        }
    }
}

struct GatewayDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var light: SpecProperty? { dc.p("on", in: "light") ?? dc.p("on") ?? dc.spec?.mainOnProperty }
    var power: SpecProperty? { light.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var on: Bool { dc.bool(light) ?? false }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: on ? L("已开启", "On") : L("已关闭", "Off"),
                  subtitle: L("网关", "Gateway"), powerOn: dc.bool(light),
                  onPower: power.map { prop in { m.write(device, prop.key, .bool(!on)) } }) {
            GatewayArt(on: on, tint: tint)
        } content: {
            if let brightness = primarySliderProp(dc) { PropSlider(dc: dc, prop: brightness, colors: [.gray, tint], enabled: on) }
            HStack(spacing: 8) {
                if let brightness = dc.p("brightness") { PropTile(dc: dc, prop: brightness, title: L("亮度", "Brightness"), icon: "sun.max", tint: tint) }
            }
        }
    }
}

struct ClockDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var light: SpecProperty? { dc.p("on", in: "light") ?? dc.p("on") ?? dc.spec?.mainOnProperty }
    var power: SpecProperty? { light.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var on: Bool { dc.bool(light) ?? false }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: on ? L("已开启", "On") : L("已关闭", "Off"),
                  subtitle: L("闹钟", "Clock"), powerOn: dc.bool(light),
                  onPower: power.map { prop in { m.write(device, prop.key, .bool(!on)) } }) {
            ClockArt(on: on, tint: tint)
        } content: {
            if let brightness = primarySliderProp(dc) { PropSlider(dc: dc, prop: brightness, colors: [.gray, tint], enabled: on) }
            HStack(spacing: 8) {
                if let brightness = dc.p("brightness") { PropTile(dc: dc, prop: brightness, title: L("亮度", "Brightness"), icon: "sun.max", tint: tint) }
                if let alarm = dc.p("on", in: "alarm") { PropTile(dc: dc, prop: alarm, title: L("闹钟", "Alarm"), icon: "alarm", tint: tint) }
                if let battery = dc.p("battery-level") { PropTile(dc: dc, prop: battery, title: L("电量", "Battery"), icon: "battery.75percent", tint: tint) }
            }
        }
    }
}

struct WallSwitchDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var on: Bool { dc.bool(dc.spec?.mainOnProperty) ?? false }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: on ? L("已打开", "On") : L("已关闭", "Off"),
                  subtitle: L("墙壁开关", "Wall switch"), powerOn: on,
                  onPower: dc.spec?.mainOnProperty.map { prop in { m.write(device, prop.key, .bool(!on)) } }) {
            WallSwitchArt(on: on, tint: tint)
        } content: {
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("on", in: "indicator-light") ?? dc.p("indicator-light"), title: L("指示灯", "Indicator"), icon: "lightbulb.led", tint: tint)
                PropTile(dc: dc, prop: dc.p("physical-controls-locked"), title: L("童锁", "Child lock"), icon: "lock", tint: tint)
            }
        }
    }
}

// MARK: 电视
struct TVDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Color.indigo
        let on = d.isOnline
        let playP = dc.p("playing-state")
        let playing = dc.v(playP)?.doubleValue == Double(playP?.options?.first { $0.description.lowercased() == "playing" }?.value ?? -1)
        let vol = dc.p("volume", in: "speaker") ?? dc.p("volume")
        let input = dc.p("input-control")
        TypeShell(device: d, tint: tint, isOn: on, title: on ? (dc.text(playP) ?? L("已开机", "On")) : L("已关机", "Off"),
                  subtitle: joined([L("电视", "TV"), dc.text(input).map { L("信号源 ", "Input ") + $0 }]),
                  powerOn: on, onPower: dc.a("turn-off", in: "television").map { a in { m.runAction(d, a) } }) {
            TVArt(on: on, playing: playing, tint: tint)
        } content: {
            if let vol {
                VolumeControl(value: dc.num(vol), range: propRange(vol).0, tint: tint, enabled: on) { v in m.write(d, vol.key, PropValue.double(v).coerced(to: vol.format)) }
            }
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: input, title: L("信号源", "Input"), icon: "rectangle.connected.to.line.below", tint: tint)
                PropTile(dc: dc, prop: dc.p("mute", in: "speaker"), title: L("静音", "Mute"), icon: "speaker.slash", tint: tint)
                if let a = dc.a(playing ? "pause" : "play", in: "play-control") {
                    ActionTile(title: playing ? L("暂停", "Pause") : L("播放", "Play"), icon: playing ? "pause.fill" : "play.fill", tint: tint) { m.runAction(d, a) }
                }
                PropTile(dc: dc, prop: dc.p("no-disturb"), title: L("免打扰", "Do not disturb"), icon: "moon", tint: tint)
            }
        }
    }
}

// MARK: 音箱
struct SpeakerDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Color.pink
        let playP = dc.p("playing-state")
        let playing = dc.v(playP)?.doubleValue == Double(playP?.options?.first { $0.description.lowercased() == "playing" }?.value ?? -1)
        let vol = dc.p("volume", in: "speaker") ?? dc.p("volume")
        TypeShell(device: d, tint: tint, isOn: playing, title: dc.text(playP) ?? (d.isOnline ? L("在线", "Online") : L("离线", "Offline")),
                  subtitle: joined([L("智能音箱", "Speaker"), dc.bool(dc.p("mute", in: "speaker")) == true ? L("已静音", "Muted") : nil])) {
            SpeakerArt(playing: playing, volume: propFraction(vol, dc.num(vol)), tint: tint)
        } content: {
            if let vol {
                VolumeControl(value: dc.num(vol), range: propRange(vol).0, tint: tint, enabled: d.isOnline) { v in m.write(d, vol.key, PropValue.double(v).coerced(to: vol.format)) }
            }
            HStack(spacing: 8) {
                if let a = dc.a("previous") { ActionTile(title: L("上一首", "Previous"), icon: "backward.fill", tint: tint) { m.runAction(d, a) } }
                if let a = dc.a(playing ? "pause" : "play", in: "play-control") {
                    ActionTile(title: playing ? L("暂停", "Pause") : L("播放", "Play"), icon: playing ? "pause.fill" : "play.fill", tint: tint, active: playing) { m.runAction(d, a) }
                }
                if let a = dc.a("next") { ActionTile(title: L("下一首", "Next"), icon: "forward.fill", tint: tint) { m.runAction(d, a) } }
                PropTile(dc: dc, prop: dc.p("mute", in: "speaker"), title: L("静音", "Mute"), icon: "speaker.slash", tint: tint)
            }
        }
    }
}

// MARK: 摄像机 / 门铃
struct CameraDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    @State private var watching = LiveControls.snapshotWatching
    var body: some View {
        let d = dc.device, tint = Color.purple
        let pw = m.powerInfo(d)
        let on = pw?.isOn ?? d.isOnline
        TypeShell(device: d, tint: tint, isOn: on, title: on ? L("监控中", "Watching") : L("隐私模式", "Privacy mode"),
                  subtitle: joined([d.form == .doorbell ? L("智能门铃", "Doorbell") : L("摄像机", "Camera"), dc.text(dc.p("status", in: "video-doorbell"))]),
                  powerOn: on, onPower: powerHandler(m, d), artInteractive: true) {
            CameraLiveArt(device: d, watching: $watching) {
                if d.form == .doorbell { DoorbellArt(on: on, tint: tint) } else { CameraArt(on: on, tint: tint) }
            }
        } content: {
            LiveControls(device: d, watching: $watching, tint: tint)
            ReadoutRow(items: [("sdcard.fill", dc.text(dc.p("status", in: "memory-card-management")).map { L("存储卡 ", "SD ") + $0 }),
                               ("battery.75percent", dc.num(dc.p("battery-level")).map { L("电量 ", "Battery ") + "\(Int($0))%" })], tint: tint)
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("night-shot"), title: L("夜视", "Night"), icon: "moon.stars", tint: tint)
                PropTile(dc: dc, prop: dc.p("motion-detection", in: "motion-detection"), title: L("移动侦测", "Motion"), icon: "figure.walk.motion", tint: tint)
                PropTile(dc: dc, prop: dc.p("recording-mode"), title: L("录制", "Record"), icon: "record.circle", tint: tint)
                PropTile(dc: dc, prop: dc.p("on", in: "indicator-light"), title: L("指示灯", "Indicator"), icon: "lightbulb.led", tint: tint)
            }
        }
    }
}

// MARK: 打印机
struct PrinterDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Color.blue
        let st = dc.p("status", in: "printer")
        let raw = dc.v(st).flatMap { v in st?.options?.first { Double($0.value) == v.doubleValue }?.description.lowercased() }
        TypeShell(device: d, tint: tint, isOn: raw == "processing", title: dc.text(st) ?? (d.isOnline ? L("在线", "Online") : L("离线", "Offline")),
                  subtitle: L("打印机", "Printer")) {
            PrinterArt(busy: raw == "processing", error: raw == "error", tint: tint)
        } content: {
            BigValue(value: dc.text(st), caption: L("打印机状态", "Status"))
            ReadoutRow(items: [("doc.on.doc.fill", dc.num(dc.p("printed-page")).map { L("已打印 ", "Printed ") + "\(Int($0)) " + L("页", "pages") })], tint: tint)
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("auto-sleep-mode"), title: L("自动休眠", "Auto sleep"), icon: "zzz", tint: tint)
            }
            Text(L("墨水余量需要在米家 App 中查看", "Ink levels are only available in the Mi Home app")).font(.system(size: 10)).foregroundStyle(.tertiary)
        }
    }
}

// MARK: 厨房电器
struct CookerDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Color.orange
        let st = dc.p("status")
        let raw = dc.v(st).flatMap { v in st?.options?.first { Double($0.value) == v.doubleValue }?.description.lowercased() } ?? ""
        let cooking = ["default", "cooking", "heating", "keepwarm", "keep warm", "boiling", "working", "busy"].contains(raw)
        let left = dc.num(dc.p("left-time"))
        TypeShell(device: d, tint: tint, isOn: cooking, title: dc.text(st) ?? (d.isOnline ? L("在线", "Online") : L("离线", "Offline")),
                  subtitle: joined([L("厨房电器", "Kitchen"), dc.text(dc.p("mode"))])) {
            CookerArt(cooking: cooking, tint: tint)
        } content: {
            if let left, left > 0 { BigValue(value: "\(Int(left))", unit: L("分钟", "min"), caption: L("剩余时间", "Remaining")) }
            else { BigValue(value: dc.text(st), caption: L("当前状态", "Status")) }
            ReadoutRow(items: [("thermometer.medium", dc.num(dc.p("temperature")).map { "\(Int($0))°C" }),
                               ("target", dc.num(dc.p("target-temperature")).map { L("目标 ", "Target ") + "\(Int($0))°C" }),
                               ("flame.fill", dc.num(dc.p("heat-level")).map { L("火力 ", "Heat ") + "\(Int($0))" })], tint: tint)
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("mode"), title: L("模式", "Mode"), icon: "fork.knife", tint: tint)
                PropTile(dc: dc, prop: dc.p("alarm"), title: L("提示音", "Sound"), icon: "bell", tint: tint)
            }
        }
    }
}

struct DishwasherDetail: View {
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Color.orange
        let status = dc.p("status")
        let raw = dc.v(status).flatMap { value in status?.options?.first { Double($0.value) == value.doubleValue }?.description.lowercased() } ?? ""
        let washing = ["washing", "cleaning", "drying", "working", "busy", "running", "default"].contains(raw)
        let left = dc.num(dc.p("left-time"))
        TypeShell(device: d, tint: tint, isOn: washing, title: washing ? L("清洗中", "Washing") : (dc.text(status) ?? (d.isOnline ? L("在线", "Online") : L("离线", "Offline"))),
                  subtitle: L("洗碗机", "Dishwasher")) {
            DishwasherArt(washing: washing, tint: tint)
        } content: {
            if let left, left > 0 { BigValue(value: "\(Int(left))", unit: L("分钟", "min"), caption: L("剩余时间", "Remaining")) }
            else { BigValue(value: dc.text(status), caption: L("当前状态", "Status")) }
            ReadoutRow(items: [("thermometer.medium", dc.num(dc.p("temperature")).map { "\(Int($0))°C" }),
                               ("target", dc.num(dc.p("target-temperature")).map { L("目标 ", "Target ") + "\(Int($0))°C" })], tint: tint)
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("mode"), title: L("模式", "Mode"), icon: "dishwasher", tint: tint)
            }
        }
    }
}

struct JuicerDetail: View {
    let dc: DC
    var body: some View {
        let device = dc.device, tint = Color.orange
        let status = dc.p("status")
        let raw = dc.v(status).flatMap { value in status?.options?.first { Double($0.value) == value.doubleValue }?.description.lowercased() } ?? ""
        let blending = ["blending", "juicing", "working", "busy", "running", "default"].contains(raw)
        TypeShell(device: device, tint: tint, isOn: blending, title: blending ? L("榨汁中", "Blending") : (dc.text(status) ?? (device.isOnline ? L("在线", "Online") : L("离线", "Offline"))),
                  subtitle: L("榨汁机", "Juicer")) {
            JuicerArt(blending: blending, tint: tint)
        } content: {
            BigValue(value: dc.text(status), caption: L("当前状态", "Status"))
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("mode"), title: L("模式", "Mode"), icon: device.icon, tint: tint)
            }
        }
    }
}

struct IHCookerDetail: View {
    let dc: DC
    var body: some View {
        let device = dc.device, tint = Color.orange
        let status = dc.p("status")
        let raw = dc.v(status).flatMap { value in status?.options?.first { Double($0.value) == value.doubleValue }?.description.lowercased() } ?? ""
        let heating = ["heating", "cooking", "working", "busy", "running", "default"].contains(raw)
        TypeShell(device: device, tint: tint, isOn: heating, title: heating ? L("加热中", "Heating") : (dc.text(status) ?? (device.isOnline ? L("在线", "Online") : L("离线", "Offline"))),
                  subtitle: L("电磁炉", "Induction cooktop")) {
            IHCookerArt(heating: heating, tint: tint)
        } content: {
            if let temperature = dc.num(dc.p("temperature")) {
                BigValue(value: "\(Int(temperature))", unit: "°C", caption: L("温度", "Temperature"))
            } else { BigValue(value: dc.text(status), caption: L("当前状态", "Status")) }
            ReadoutRow(items: [("flame.fill", dc.num(dc.p("heat-level")).map { L("火力 ", "Heat ") + "\(Int($0))" })], tint: tint)
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("heat-level"), title: L("加热档位", "Heat level"), icon: "flame", tint: tint)
                PropTile(dc: dc, prop: dc.p("mode"), title: L("模式", "Mode"), icon: device.icon, tint: tint)
            }
        }
    }
}

struct MfcpDetail: View {
    let dc: DC
    var cooking: Bool {
        let status = dc.p("status")
        let raw = dc.v(status).flatMap { value in status?.options?.first { Double($0.value) == value.doubleValue }?.description.lowercased() } ?? ""
        return ["cooking", "heating", "boiling", "working", "busy", "running", "default", "keepwarm", "keep warm"].contains(raw)
    }
    var body: some View {
        let device = dc.device, tint = Color.orange
        let status = dc.p("status"), left = dc.num(dc.p("left-time"))
        TypeShell(device: device, tint: tint, isOn: cooking, title: dc.text(status) ?? (device.isOnline ? L("在线", "Online") : L("离线", "Offline")),
                  subtitle: joined([L("多功能料理锅", "Multifunction cooking pot"), dc.text(dc.p("mode"))])) {
            MfcpArt(cooking: cooking, tint: tint)
        } content: {
            if let left, left > 0 { BigValue(value: "\(Int(left))", unit: L("分钟", "min"), caption: L("剩余时间", "Remaining")) }
            else { BigValue(value: dc.text(status), caption: L("当前状态", "Status")) }
            ReadoutRow(items: [("thermometer.medium", dc.num(dc.p("temperature")).map { "\(Int($0))°C" }),
                               ("flame.fill", dc.num(dc.p("heat-level")).map { L("火力 ", "Heat ") + "\(Int($0))" })], tint: tint)
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("mode"), title: L("模式", "Mode"), icon: device.icon, tint: tint)
                PropTile(dc: dc, prop: dc.p("heat-level"), title: L("加热档位", "Heat level"), icon: "flame", tint: tint)
            }
        }
    }
}

struct KettleDetail: View {
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Color.orange
        let status = dc.p("status")
        let raw = dc.v(status).flatMap { value in status?.options?.first { Double($0.value) == value.doubleValue }?.description.lowercased() } ?? ""
        let boiling = ["cooking", "boiling", "heating", "working"].contains(raw)
        TypeShell(device: d, tint: tint, isOn: boiling, title: boiling ? L("加热中", "Boiling") : (dc.text(status) ?? (d.isOnline ? L("在线", "Online") : L("离线", "Offline"))),
                  subtitle: L("电热水壶", "Electric kettle")) {
            KettleArt(boiling: boiling, tint: tint)
        } content: {
            if let temperature = dc.num(dc.p("temperature")) {
                BigValue(value: "\(Int(temperature))", unit: "°C", caption: L("温度", "Temperature"))
            } else { BigValue(value: dc.text(status), caption: L("当前状态", "Status")) }
            ReadoutRow(items: [("target", dc.num(dc.p("target-temperature")).map { L("目标 ", "Target ") + "\(Int($0))°C" })], tint: tint)
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("target-temperature"), title: L("目标温度", "Target temperature"), icon: "thermometer.medium", tint: tint)
            }
            if let target = dc.p("target-temperature"), target.writable, target.range != nil {
                PropSlider(dc: dc, prop: target, colors: [tint.opacity(0.3), tint], enabled: d.isOnline)
            }
        }
    }
}

struct OvenDetail: View {
    @EnvironmentObject var model: AppModel
    let dc: DC
    var power: SpecProperty? { dc.p("on", in: "oven") ?? dc.p("on") }
    var writablePower: SpecProperty? { power.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var temperature: SpecProperty? { dc.p("temperature") }
    var target: SpecProperty? { dc.p("target-temperature") }
    var mode: SpecProperty? { dc.p("mode") }
    var status: SpecProperty? { dc.p("status") }
    var remaining: SpecProperty? { dc.p("left-time") ?? dc.p("remaining-time") }
    var reading: SpecProperty? { [temperature, target].compactMap { $0 }.first { dc.num($0) != nil } }
    var activity: [String] {
        [status, mode].compactMap { prop -> String? in
            guard let prop, let value = dc.v(prop) else { return nil }
            return prop.options?.first { Double($0.value) == value.doubleValue }?.description.lowercased() ?? value.description.lowercased()
        }
    }
    var preheating: Bool { activity.contains { ["preheat", "preheating", "pre-heating", "pre heating", "预热", "预热中", "預熱", "預熱中"].contains($0) } }
    var on: Bool {
        let idle = activity.contains { ["idle", "off", "standby", "待机", "待機"].contains($0) }
        return dc.device.isOnline && !idle && (dc.bool(power) ?? (preheating || activity.contains { ["cooking", "baking", "heating", "working", "running"].contains($0) }))
    }
    var title: String {
        if !dc.device.isOnline { return L("离线", "Offline") }
        if dc.bool(power) == false { return L("已关闭", "Off") }
        if preheating { return L("预热中", "Preheating") }
        if let powered = dc.bool(power) { return powered ? L("已开启", "On") : L("已关闭", "Off") }
        return L("在线", "Online")
    }
    var readingCaption: String { reading?.name == "target-temperature" ? L("目标温度", "Target temperature") : reading != nil ? L("温度", "Temperature") : L("模式", "Mode") }
    var readouts: [(String, String?)] {
        [("slider.horizontal.3", dc.text(mode).map { L("模式", "Mode") + " " + $0 }),
         ("clock", remaining.flatMap { prop in dc.text(prop).map { L("剩余时间", "Remaining") + " " + $0 + unitText(prop) } }),
         ("thermometer.medium", dc.num(target).map { L("目标温度", "Target temperature") + " " + fmt1($0) + "°C" }),
         ("info.circle", dc.text(status))]
    }
    var settings: [SpecProperty] { [mode].compactMap { $0 }.filter { $0.writable && ($0.format == "bool" || !($0.options ?? []).isEmpty) } }
    var sliders: [SpecProperty] { [target, temperature].compactMap { $0 }.filter { $0.writable && $0.range != nil && $0.options?.isEmpty != false } }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("烤箱", "Oven"),
                  powerOn: writablePower.flatMap { dc.bool($0) }, onPower: writablePower.map { prop in { model.write(device, prop.key, .bool(!(dc.bool(prop) ?? false))) } }) {
            OvenArt(on: on, tint: tint)
        } content: {
            BigValue(value: reading.flatMap { dc.num($0).map { fmt1($0) } } ?? dc.text(mode), unit: reading == nil ? "" : "°C", caption: readingCaption, dim: !on)
            ReadoutRow(items: readouts, tint: tint)
            HStack(spacing: 8) {
                ForEach(settings, id: \.key) { prop in
                    PropTile(dc: dc, prop: prop, title: dc.label(prop), icon: "slider.horizontal.3", tint: tint)
                }
            }
            ForEach(sliders, id: \.key) { prop in
                PropSlider(dc: dc, prop: prop, colors: [tint.opacity(0.3), tint], enabled: device.isOnline)
            }
        }
    }
}

struct WirelessSwitchDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var power: SpecProperty? { dc.p("on") }
    var writablePower: SpecProperty? { power.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var on: Bool { dc.device.isOnline && (dc.bool(power) ?? true) }
    var title: String {
        guard dc.device.isOnline else { return L("离线", "Offline") }
        return dc.bool(power).map { $0 ? L("已开启", "On") : L("已关闭", "Off") } ?? L("在线", "Online")
    }
    var battery: String? { dc.num(dc.p("battery-level")).map { L("电量", "Battery") + " " + fmt1($0) + "%" } }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("无线开关", "Wireless switch"),
                  powerOn: dc.bool(power), onPower: writablePower.map { prop in { m.write(device, prop.key, .bool(!on)) } }) {
            WirelessSwitchArt(on: on, tint: tint)
        } content: {
            BigValue(value: title, unit: "", caption: L("状态", "Status"), dim: !on)
            ReadoutRow(items: [("battery.75percent", battery)], tint: tint)
        }
    }
}

struct IRRemoteDetail: View {
    let dc: DC
    var on: Bool { dc.device.isOnline && (dc.bool(dc.p("on", in: "remote-control")) ?? true) }
    var title: String { dc.device.isOnline ? L("在线", "Online") : L("离线", "Offline") }
    var battery: String? { dc.num(dc.p("battery-level")).map { L("电量", "Battery") + " " + fmt1($0) + "%" } }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("万能遥控器", "IR remote")) {
            IRRemoteArt(on: on, tint: tint)
        } content: {
            BigValue(value: title, unit: "", caption: L("状态", "Status"), dim: !on)
            ReadoutRow(items: [("battery.75percent", battery)], tint: tint)
        }
    }
}

// MARK: 空气检测仪
struct ScaleDetail: View {
    let dc: DC
    var weight: SpecProperty? { dc.p("weight") }
    var reading: SpecProperty? { [weight, dc.p("bmi")].compactMap { $0 }.first { dc.num($0) != nil } }
    var on: Bool { dc.device.isOnline }
    var title: String { reading != nil ? L("最近读数", "Last reading") : on ? L("在线", "Online") : L("离线", "Offline") }
    var readingUnit: String { reading?.name == "weight" ? "kg" : "" }
    var unit: SpecProperty? { dc.p("unit") }
    var heartRateDetection: SpecProperty? { dc.p("heart-rate-detection") }
    var settings: [SpecProperty] {
        [unit, heartRateDetection].compactMap { $0 }.filter { $0.writable && ($0.format == "bool" || !($0.options ?? []).isEmpty) }
    }
    func readout(_ name: String, _ label: String, _ unit: String) -> String? {
        dc.num(dc.p(name)).map { label + " " + fmt1($0) + unit }
    }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("体重秤", "Scale")) {
            ScaleArt(on: on, tint: tint, reading: dc.num(weight).map { fmt1($0) })
        } content: {
            BigValue(value: dc.num(reading).map { fmt1($0) }, unit: readingUnit,
                     caption: reading?.name == "bmi" ? "BMI" : L("体重", "Weight"), dim: !on)
            ReadoutRow(items: [("scalemass", readout("bmi", "BMI", "")),
                               ("percent", readout("body-fat", L("体脂", "Body fat"), "%")),
                               ("figure.stand", readout("muscle", L("肌肉", "Muscle"), dc.p("muscle").map { " " + unitText($0) } ?? ""))], tint: tint)
            ReadoutRow(items: [("heart", readout("heart-rate", L("心率", "Heart rate"), " bpm")),
                               ("waveform.path", readout("impedance", L("阻抗", "Impedance"), " Ω")),
                               ("battery.75percent", readout("battery-level", L("电量", "Battery"), "%"))], tint: tint)
            ReadoutRow(items: [("ruler", dc.text(unit).map { L("单位", "Unit") + " " + $0 })], tint: tint)
            ForEach(settings, id: \.key) { prop in
                PropTile(dc: dc, prop: prop, title: prop.name == "unit" ? L("单位", "Unit") : L("心率检测", "Heart-rate detection"),
                         icon: prop.name == "unit" ? "ruler" : "heart", tint: tint)
            }
        }
    }
}

struct AirMonitorDetail: View {
    let dc: DC
    var reading: SpecProperty? { dc.p("pm2.5-density") ?? dc.p("co2-density") ?? dc.p("air-quality-index") ?? dc.p("air-quality") ?? dc.p("temperature") }
    var screen: SpecProperty? { dc.p("on", in: "screen") }
    var on: Bool { dc.device.isOnline && (dc.bool(screen) ?? true) }
    var title: String { dc.device.isOnline ? L("监测中", "Monitoring") : L("离线", "Offline") }
    var readingCaption: String { reading?.name == "co2-density" ? "CO₂" : reading.map { dc.label($0) } ?? L("空气质量指数", "Air quality index") }
    var readingUnit: String {
        switch reading?.name {
        case "pm2.5-density": return "µg/m³"
        case "co2-density": return "ppm"
        case "temperature": return "°C"
        default: return ""
        }
    }
    func readout(_ name: String, _ label: String, _ unit: String) -> String? {
        dc.num(dc.p(name)).map { label + " " + fmt1($0) + unit }
    }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: device.isOnline, title: title, subtitle: L("空气检测仪", "Air monitor")) {
            AirMonitorArt(on: on, tint: tint, reading: dc.num(dc.p("pm2.5-density") ?? dc.p("air-quality-index") ?? dc.p("air-quality")).map { fmt1($0) },
                          label: dc.p("pm2.5-density") != nil ? "PM2.5" : "AQI")
        } content: {
            BigValue(value: dc.num(reading).map { fmt1($0) }, unit: readingUnit,
                     caption: readingCaption, dim: !device.isOnline)
            ReadoutRow(items: [("thermometer.medium", readout("temperature", L("温度", "Temperature"), "°C")),
                               ("humidity.fill", readout("relative-humidity", L("湿度", "Humidity"), "%")),
                               ("aqi.medium", readout("co2-density", "CO₂", " ppm"))], tint: tint)
            ReadoutRow(items: [("aqi.medium", readout("tvoc-density", "TVOC", dc.p("tvoc-density").map { " " + unitText($0) } ?? "")),
                               ("aqi.medium", readout("pm10-density", "PM10", " µg/m³")),
                               ("battery.75percent", readout("battery-level", L("电量", "Battery"), "%"))], tint: tint)
            if let screen, screen.format == "bool", screen.writable {
                PropTile(dc: dc, prop: screen, title: L("屏幕", "Screen"), icon: "display", tint: tint)
            }
        }
    }
}

struct WaterDispenserDetail: View {
    @EnvironmentObject var model: AppModel
    let dc: DC
    var power: SpecProperty? { dc.p("on", in: "water-dispenser") ?? dc.p("on") }
    var writablePower: SpecProperty? { power.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var temperature: SpecProperty? { dc.p("outlet-temperature") ?? dc.p("temperature") }
    var target: SpecProperty? { dc.p("target-temperature") }
    var mode: SpecProperty? { dc.p("mode") }
    var childLock: SpecProperty? { dc.p("physical-controls-locked") ?? dc.p("child-lock") }
    var temperatureLabel: String { temperature?.name == "outlet-temperature" ? L("出水温度", "Outlet temperature") : L("温度", "Temperature") }
    var on: Bool { dc.bool(power) ?? false }
    var title: String { on ? L("已开启", "On") : L("已关闭", "Off") }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("饮水机", "Water dispenser"),
                  powerOn: dc.bool(power), onPower: writablePower.map { prop in { model.write(device, prop.key, .bool(!on)) } }) {
            WaterDispenserArt(on: on, tint: tint)
        } content: {
            if let reading = temperature ?? target {
                BigValue(value: dc.num(reading).map { "\(Int($0))" }, unit: "°C", caption: temperature == nil ? L("目标温度", "Target temperature") : temperatureLabel)
            }
            ReadoutRow(items: [("drop", dc.text(dc.p("tds-out") ?? dc.p("tds")).map { "TDS " + $0 + " ppm" }),
                               ("waterbottle", dc.p("water-level").flatMap { prop in dc.text(prop).map { L("水位", "Water level") + " " + $0 + unitText(prop) } })], tint: tint)
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: target, title: L("目标温度", "Target temperature"), icon: "thermometer.medium", tint: tint)
                if let temperature, temperature.writable {
                    PropTile(dc: dc, prop: temperature, title: temperatureLabel, icon: "thermometer.medium", tint: tint)
                }
                PropTile(dc: dc, prop: mode, title: L("模式", "Mode"), icon: "slider.horizontal.3", tint: tint)
                PropTile(dc: dc, prop: childLock, title: L("童锁", "Child lock"), icon: "lock", tint: tint)
            }
            ForEach([target, temperature].compactMap { $0 }.filter { $0.writable && $0.range != nil && $0.options?.isEmpty != false }, id: \.key) { prop in
                PropSlider(dc: dc, prop: prop, colors: [tint.opacity(0.3), tint], enabled: device.isOnline)
            }
        }
    }
}

// MARK: 净水器
struct PurifierDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Color.blue
        let all = dc.spec?.controlServices.flatMap(\.properties) ?? []
        let tds = all.filter { $0.name.contains("tds") }
        let filters = all.filter { $0.name.contains("filter-life") }
        let minFilter = filters.compactMap { dc.num($0) }.min()
        TypeShell(device: d, tint: tint, isOn: d.isOnline, title: d.isOnline ? L("正常运行", "Running") : L("离线", "Offline"), subtitle: L("净水器", "Water purifier")) {
            PurifierArt(on: d.isOnline, filter: minFilter, tint: tint)
        } content: {
            BigValue(value: (tds.first { $0.name.contains("out") } ?? tds.first).flatMap { dc.num($0) }.map { "\(Int($0))" }, unit: "ppm", caption: L("净水 TDS", "Pure water TDS"))
            ReadoutRow(items: [("drop", tds.first { $0.name.contains("in") }.flatMap { dc.num($0) }.map { L("原水 ", "Tap ") + "\(Int($0))" }),
                               ("aqi.medium", minFilter.map { L("滤芯 ", "Filter ") + "\(Int($0))%" })], tint: tint)
            if dc.spec == nil {
                Text(L("这个型号没有公开的 MIoT 规格，只能显示在线状态", "No public MIoT spec; only online state is available")).font(.system(size: 10)).foregroundStyle(.tertiary)
            }
        }
    }
}

struct AirPurifierDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let device = dc.device, tint = device.category.color
        let power = m.powerInfo(device), on = power?.isOn ?? false
        let level = dc.p("fan-level") ?? dc.p("speed-level")
        let particulate = dc.p("pm2.5-density"), quality = particulate ?? dc.p("air-quality-index")
        let unit = quality.map { unitText($0) } ?? ""
        TypeShell(device: device, tint: tint, isOn: on, title: on ? L("运行中", "Running") : L("已关闭", "Off"),
                  subtitle: joined([L("空气净化器", "Air purifier"), dc.text(dc.p("mode"))]),
                  powerOn: power?.isOn, onPower: powerHandler(m, device)) {
            AirPurifierArt(on: on, level: propFraction(level, dc.num(level)), tint: tint)
        } content: {
            BigValue(value: dc.num(quality).map { fmt1($0) }, unit: particulate != nil && unit.isEmpty ? "µg/m³" : unit,
                     caption: particulate != nil ? L("PM2.5", "PM2.5") : L("空气质量指数", "Air quality index"), dim: !on)
            if let level, level.writable, level.options == nil, level.range != nil {
                PropSlider(dc: dc, prop: level, colors: [tint.opacity(0.3), tint], enabled: on)
            }
            ReadoutRow(items: [("aqi.medium", dc.num(dc.p("filter-life-level")).map { L("滤芯寿命", "Filter life") + " \(Int($0))%" }),
                               ("humidity.fill", dc.num(dc.p("relative-humidity")).map { L("湿度 ", "Humidity ") + "\(Int($0))%" })], tint: tint)
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("mode"), title: L("模式", "Mode"), icon: "slider.horizontal.3", tint: tint)
                if let level, level.writable, level.options != nil {
                    PropTile(dc: dc, prop: level, title: L("风速", "Fan"), icon: "wind", tint: tint)
                }
            }
        }
    }
}

struct HumidifierDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let device = dc.device, tint = device.category.color
        let on = m.powerInfo(device)?.isOn ?? false
        let target = dc.p("target-humidity")
        TypeShell(device: device, tint: tint, isOn: on, title: on ? L("运行中", "Running") : L("已关闭", "Off"),
                  subtitle: joined([L("加湿器", "Humidifier"), dc.text(dc.p("mode"))]),
                  powerOn: on, onPower: powerHandler(m, device)) {
            HumidifierArt(on: on, tint: tint)
        } content: {
            if let target {
                BigValue(value: dc.num(target).map { "\(Int($0))" }, unit: "%", caption: L("目标湿度", "Target humidity"), dim: !on)
                if target.writable { PropSlider(dc: dc, prop: target, colors: [Theme.heat, .cyan, Theme.cool], enabled: on) }
            }
            ReadoutRow(items: [("humidity.fill", dc.num(dc.p("relative-humidity")).map { L("湿度 ", "Humidity ") + "\(Int($0))%" })], tint: tint)
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("mode"), title: L("模式", "Mode"), icon: "slider.horizontal.3", tint: tint)
                PropTile(dc: dc, prop: dc.p("fan-level"), title: L("风速", "Fan"), icon: "wind", tint: tint)
                PropTile(dc: dc, prop: dc.p("physical-controls-locked"), title: L("童锁", "Child lock"), icon: "lock", tint: tint)
            }
        }
    }
}

enum CurtainCommand: CaseIterable {
    case open, pause, close
    var title: String {
        switch self {
        case .open: return L("打开", "Open")
        case .pause: return L("暂停", "Pause")
        case .close: return L("关闭", "Close")
        }
    }
    var icon: String {
        switch self {
        case .open: return "arrow.left.and.right"
        case .pause: return "pause.fill"
        case .close: return "arrow.right.and.line.vertical.and.arrow.left"
        }
    }
    func option(in prop: SpecProperty?) -> ValueOption? {
        guard let prop, prop.writable else { return nil }
        let names: [String]
        switch self {
        case .open: names = ["open", "up"]
        case .pause: names = ["pause", "stop"]
        case .close: names = ["close", "down"]
        }
        return prop.options?.first { names.contains($0.description.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()) }
    }
}

struct CurtainDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var position: Double? { HouseDeviceState.curtainPosition(dc.state) }
    var title: String {
        guard let position else { return L("暂无读数", "No reading") }
        if position == 1 { return L("全开", "Open") }
        if position == 0 { return L("全关", "Closed") }
        return "\(Int((position * 100).rounded()))%"
    }
    var body: some View {
        let device = dc.device, tint = device.category.color
        let motor = dc.p("motor-control"), target = primarySliderProp(dc)
        let commands = CurtainCommand.allCases.filter { $0.option(in: motor) != nil }
        let enabled = device.isOnline && !m.busy.contains(device.did)
        TypeShell(device: device, tint: tint, isOn: device.isOnline, title: title, subtitle: L("窗帘", "Curtain")) {
            CurtainArt(position: position ?? 0, tint: tint)
        } content: {
            BigValue(value: position.map { "\(Int(($0 * 100).rounded()))" }, unit: "%", caption: L("开合", "Position"), dim: !device.isOnline)
            HStack(spacing: 8) {
                ForEach(commands, id: \.self) { command in
                    if let motor, let option = command.option(in: motor) {
                        ActionTile(title: command.title, icon: command.icon, tint: tint) {
                            m.write(device, motor.key, PropValue.int(option.value).coerced(to: motor.format))
                        }.disabled(!enabled)
                    }
                }
            }
            if let target {
                PropSlider(dc: dc, prop: target, colors: [tint.opacity(0.3), tint], enabled: enabled)
            }
            if commands.isEmpty && target == nil {
                Text(L("只读", "Read only")).font(.system(size: Theme.TypeSize.caption)).foregroundStyle(.secondary)
            }
        }
    }
}

struct FridgeDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let device = dc.device, tint = device.category.color
        let power = m.powerInfo(device), target = dc.p("target-temperature")
        let on = power?.isOn ?? device.isOnline
        TypeShell(device: device, tint: tint, isOn: on,
                  title: power == nil ? (on ? L("在线", "Online") : L("离线", "Offline")) : (on ? L("运行中", "Running") : L("已关闭", "Off")),
                  subtitle: joined([L("冰箱", "Fridge"), dc.text(dc.p("mode"))]),
                  powerOn: power?.isOn, onPower: powerHandler(m, device)) {
            FridgeArt(on: on, tint: tint)
        } content: {
            if let target {
                BigValue(value: dc.num(target).map { fmt1($0) }, unit: "°C", caption: L("目标温度", "Target temperature"), dim: !on)
                if target.writable { PropSlider(dc: dc, prop: target, colors: [Theme.cool, tint], enabled: on) }
            }
            ReadoutRow(items: [("thermometer.medium", dc.num(dc.p("temperature")).map { L("温度", "Temperature") + " \(fmt1($0))°C" })], tint: tint)
            PropTile(dc: dc, prop: dc.p("mode"), title: L("模式", "Mode"), icon: "snowflake", tint: tint)
        }
    }
}

struct WasherDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let device = dc.device, tint = device.category.color
        let power = m.powerInfo(device), remaining = dc.p("remaining-time")
        let on = power?.isOn ?? device.isOnline
        let busy = on && HouseDeviceState.busy(dc.state, otherwise: false)
        TypeShell(device: device, tint: tint, isOn: on,
                  title: !on ? L("已关闭", "Off") : dc.text(dc.p("status")) ?? L("在线", "Online"),
                  subtitle: L("洗衣机", "Washer"), powerOn: power?.isOn, onPower: powerHandler(m, device)) {
            WasherArt(on: on, busy: busy, tint: tint)
        } content: {
            if let remaining {
                BigValue(value: dc.text(remaining), unit: unitText(remaining), caption: L("剩余时间", "Remaining"), dim: !on)
            }
            ReadoutRow(items: [("chart.bar.fill", dc.p("progress").flatMap { prop in dc.text(prop).map { L("进度", "Progress") + " " + $0 + unitText(prop) } }),
                               ("battery.75percent", dc.num(dc.p("battery-level")).map { L("电量", "Battery") + " \(Int($0))%" })], tint: tint)
            PropTile(dc: dc, prop: dc.p("mode"), title: L("模式", "Mode"), icon: "slider.horizontal.3", tint: tint)
        }
    }
}

struct WaterHeaterDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var heating: Bool { dc.bool(dc.p("heating")) ?? HouseDeviceState.busy(dc.state, otherwise: false) }
    var body: some View {
        let device = dc.device, tint = device.category.color
        let power = m.powerInfo(device), target = dc.p("target-temperature")
        let on = power?.isOn ?? device.isOnline
        TypeShell(device: device, tint: tint, isOn: on,
                  title: !on ? L("已关闭", "Off") : (heating ? L("加热中", "Heating") : dc.text(dc.p("status")) ?? L("在线", "Online")),
                  subtitle: L("热水器", "Water heater"), powerOn: power?.isOn, onPower: powerHandler(m, device)) {
            WaterHeaterArt(on: on, heating: on && heating, tint: tint)
        } content: {
            if let target {
                BigValue(value: dc.num(target).map { fmt1($0) }, unit: "°C", caption: L("目标温度", "Target temperature"), dim: !on)
                if target.writable { PropSlider(dc: dc, prop: target, colors: [Theme.cool, Theme.heat], enabled: on) }
            }
            ReadoutRow(items: [("thermometer.medium", dc.num(dc.p("temperature")).map { L("温度", "Temperature") + " \(fmt1($0))°C" })], tint: tint)
            PropTile(dc: dc, prop: dc.p("mode"), title: L("模式", "Mode"), icon: "slider.horizontal.3", tint: tint)
        }
    }
}

enum VacuumCommand: CaseIterable {
    case start, stop, charge
    var names: [String] {
        switch self {
        case .start: return ["start-sweep", "start"]
        case .stop: return ["stop-sweeping", "stop"]
        case .charge: return ["start-charge", "charge", "dock"]
        }
    }
    var title: String {
        switch self {
        case .start: return L("开始清扫", "Start cleaning")
        case .stop: return L("停止", "Stop")
        case .charge: return L("回充", "Dock")
        }
    }
    var icon: String {
        switch self {
        case .start: return "play.fill"
        case .stop: return "stop.fill"
        case .charge: return "house.fill"
        }
    }
    func action(in dc: DC) -> SpecAction? {
        let actions = dc.spec?.controlServices.flatMap(\.actions) ?? []
        return names.lazy.compactMap { name in actions.first { $0.name == name && $0.inputs.isEmpty } }.first
    }
}

struct VacuumDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let device = dc.device, tint = device.category.color
        let power = m.powerInfo(device)
        let on = power?.isOn ?? device.isOnline
        let working = on && HouseDeviceState.busy(dc.state, otherwise: false)
        let status = dc.text(dc.p("status"))
        TypeShell(device: device, tint: tint, isOn: on,
                  title: !on ? L("已关闭", "Off") : status ?? (working ? L("运行中", "Running") : L("待机", "Idle")),
                  subtitle: L("扫地机", "Vacuum"), powerOn: power?.isOn, onPower: powerHandler(m, device)) {
            VacuumArt(on: on, busy: working, tint: tint)
        } content: {
            if let battery = dc.p("battery-level") {
                BigValue(value: dc.num(battery).map { "\(Int($0))" }, unit: "%", caption: L("电量", "Battery"), dim: !on)
            }
            HStack(spacing: 8) {
                ForEach(VacuumCommand.allCases, id: \.self) { command in
                    if let action = command.action(in: dc) {
                        ActionTile(title: command.title, icon: command.icon, tint: tint) { m.runAction(device, action) }
                            .disabled(!device.isOnline || m.busy.contains(device.did))
                    }
                }
            }
        }
    }
}

// MARK: 取暖器
struct HeaterDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Theme.heat
        let on = m.powerInfo(d)?.isOn ?? false
        let target = dc.p("target-temperature")
        let hum = dc.num(dc.p("relative-humidity"))
        TypeShell(device: d, tint: tint, isOn: on, title: on ? L("运行中", "Running") : L("已关闭", "Off"),
                  subtitle: joined([L("取暖器", "Heater"), dc.text(dc.p("mode"))]),
                  powerOn: on, onPower: powerHandler(m, d)) {
            HeaterArt(on: on, level: propFraction(target, dc.num(target)), tint: tint)
        } content: {
            BigValue(value: dc.num(target).map { "\(Int($0))" }, unit: "°C", caption: L("目标温度", "Target"), dim: !on)
            if let target { PropSlider(dc: dc, prop: target, colors: [Theme.cool, Color(red: 1, green: 0.85, blue: 0.4), Theme.heat], enabled: on) }
            ReadoutRow(items: [("thermometer.medium", dc.num(dc.p("temperature")).map { L("室温 ", "Room ") + "\(PropValue.double($0))°C" }),
                               ("humidity.fill", hum.map { L("湿度 ", "Humidity ") + "\(Int($0))%" })], tint: tint)
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("mode"), title: L("模式", "Mode"), icon: "slider.horizontal.3", tint: tint)
                PropTile(dc: dc, prop: dc.p("heat-level"), title: L("档位", "Level"), icon: "flame", tint: tint)
                PropTile(dc: dc, prop: dc.p("physical-controls-locked"), title: L("童锁", "Child lock"), icon: "lock", tint: tint)
                PropTile(dc: dc, prop: dc.p("alarm"), title: L("提示音", "Sound"), icon: "bell", tint: tint)
            }
        }
    }
}

// MARK: 除湿机
struct DehumidifierDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Color.cyan
        let on = m.powerInfo(d)?.isOn ?? false
        let target = dc.p("target-humidity")
        let hum = dc.num(dc.p("relative-humidity"))
        let tankFull = dc.bool(dc.p("tank-full") ?? dc.p("water-tank-full"))
        TypeShell(device: d, tint: tint, isOn: on, title: on ? L("运行中", "Running") : L("已关闭", "Off"),
                  subtitle: joined([L("除湿机", "Dehumidifier"), dc.text(dc.p("mode")), tankFull == true ? L("水箱已满", "Tank full") : nil]),
                  powerOn: on, onPower: powerHandler(m, d)) {
            DehumidifierArt(on: on, level: tankFull == true ? 1 : max(0.15, (hum ?? 40) / 100 * 0.6), tint: tint)
        } content: {
            BigValue(value: dc.num(target).map { "\(Int($0))" }, unit: "%", caption: L("目标湿度", "Target humidity"), dim: !on)
            if let target { PropSlider(dc: dc, prop: target, colors: [Theme.heat, .cyan, Theme.cool], enabled: on) }
            ReadoutRow(items: [("thermometer.medium", dc.num(dc.p("temperature")).map { L("室温 ", "Room ") + "\(PropValue.double($0))°C" }),
                               ("humidity.fill", hum.map { L("湿度 ", "Humidity ") + "\(Int($0))%" })], tint: tint)
            HStack(spacing: 8) {
                PropTile(dc: dc, prop: dc.p("mode"), title: L("模式", "Mode"), icon: "slider.horizontal.3", tint: tint)
                PropTile(dc: dc, prop: dc.p("fan-level"), title: L("风速", "Fan"), icon: "wind", tint: tint)
                PropTile(dc: dc, prop: dc.p("physical-controls-locked"), title: L("童锁", "Child lock"), icon: "lock", tint: tint)
                PropTile(dc: dc, prop: dc.p("alarm"), title: L("提示音", "Sound"), icon: "bell", tint: tint)
            }
        }
    }
}

// MARK: 传感器
struct SensorDetail: View {
    @EnvironmentObject var m: AppModel
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Color.mint
        let t = dc.num(dc.p("temperature")), h = dc.num(dc.p("relative-humidity"))
        if dc.p("contact-state") != nil || d.form == .contact { ContactSensorDetail(dc: dc) }
        else if dc.p("submersion-state") != nil || d.form == .leak { LeakSensorDetail(dc: dc) }
        else if dc.p("smoke-detection") != nil || d.form == .smoke { SmokeSensorDetail(dc: dc) }
        else if dc.p("gas-leakage") != nil || dc.p("gas-concentration") != nil || d.form == .gas { GasSensorDetail(dc: dc) }
        else if dc.isVibrationSensor { VibrationSensorDetail(dc: dc) }
        else if dc.p("temperature") == nil { MotionSensorDetail(dc: dc) } else {
        TypeShell(device: d, tint: tint, isOn: d.isOnline, title: d.isOnline ? L("在线", "Online") : L("离线", "Offline"), subtitle: L("传感器", "Sensor")) {
            ThermoArt(temp: t, tint: tint)
        } content: {
            HStack {
                BigValue(value: t.map { fmt1($0) }, unit: "°C", caption: L("温度", "Temperature"))
                if h != nil || dc.p("relative-humidity") != nil { BigValue(value: h.map { "\(Int($0))" }, unit: "%", caption: L("湿度", "Humidity")) }
            }
            ReadoutRow(items: [("battery.75percent", dc.num(dc.p("battery-level")).map { L("电量 ", "Battery ") + "\(Int($0))%" })], tint: tint)
            if dc.p("temperature") != nil { SensorHistoryCard(device: d, metric: "temperature", title: L("温度记录", "Temperature history"), style: .line(unit: "°C"), tint: .orange) }
            if dc.p("relative-humidity") != nil { SensorHistoryCard(device: d, metric: "humidity", title: L("湿度记录", "Humidity history"), style: .line(unit: "%"), tint: .blue) }
            if d.isBLE && t == nil {
                Text(L("蓝牙设备的读数经网关同步，可能有延迟", "BLE readings sync via gateway and may be delayed")).font(.system(size: 10)).foregroundStyle(.tertiary)
            }
        }
        }
    }
}

/// 人体 / 门窗等无温度的传感器
struct MotionSensorDetail: View {
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Color.mint
        let lux = dc.num(dc.p("illumination"))
        TypeShell(device: d, tint: tint, isOn: d.isOnline, title: d.isOnline ? L("在线", "Online") : L("离线", "Offline"), subtitle: L("传感器", "Sensor")) {
            MotionSensorArt(on: d.isOnline, tint: tint)
        } content: {
            BigValue(value: lux.map { "\(Int($0))" }, unit: "lux", caption: L("光照", "Illuminance"))
            ReadoutRow(items: [("battery.75percent", dc.num(dc.p("battery-level")).map { L("电量 ", "Battery ") + "\(Int($0))%" })], tint: tint)
            if dc.p("illumination") != nil { SensorHistoryCard(device: d, metric: "illumination", title: L("光照记录", "Illuminance history"), style: .line(unit: " lux"), tint: .yellow) }
            Text(L("人体移动事件请在米家 App 中查看", "Motion events are shown in the Mi Home app")).font(.system(size: 10)).foregroundStyle(.tertiary)
        }
    }
}

/// 门窗传感器：标题说门窗开着还是关着（contact-state 为 true 表示两块贴合，即关着）
struct ContactSensorDetail: View {
    let dc: DC
    var body: some View {
        let d = dc.device, tint = Color.mint
        let open = dc.bool(dc.p("contact-state")).map { !$0 }
        let title = !d.isOnline ? L("离线", "Offline") : open.map { $0 ? L("已打开", "Open") : L("已关闭", "Closed") } ?? L("在线", "Online")
        TypeShell(device: d, tint: tint, isOn: d.isOnline, title: title, subtitle: L("门窗传感器", "Door & window sensor")) {
            ContactSensorArt(on: d.isOnline, open: open, tint: tint)
        } content: {
            ReadoutRow(items: [("battery.75percent", dc.num(dc.p("battery-level")).map { L("电量 ", "Battery ") + "\(Int($0))%" })], tint: tint)
            SensorHistoryCard(device: d, metric: "contact", title: L("开合记录", "Open / close history"), style: .state(on: L("关闭", "Closed"), off: L("打开", "Opened")), tint: tint)
        }
    }
}

/// 水浸传感器：检测到浸水时整张卡片换成橙色警示
struct LeakSensorDetail: View {
    let dc: DC
    var body: some View {
        let d = dc.device
        let wet = dc.bool(dc.p("submersion-state"))
        let tint = wet == true ? Color.orange : Color.mint
        let title = !d.isOnline ? L("离线", "Offline") : wet.map { $0 ? L("检测到浸水", "Water detected") : L("无浸水", "No water") } ?? L("在线", "Online")
        TypeShell(device: d, tint: tint, isOn: d.isOnline, title: title, subtitle: L("水浸传感器", "Water leak sensor")) {
            LeakSensorArt(on: d.isOnline, wet: wet, tint: tint)
        } content: {
            ReadoutRow(items: [("battery.75percent", dc.num(dc.p("battery-level")).map { L("电量 ", "Battery ") + "\(Int($0))%" })], tint: tint)
            SensorHistoryCard(device: d, metric: "leak", title: L("浸水记录", "Leak history"), style: .state(on: L("检测到浸水", "Water detected"), off: L("恢复正常", "Dry again")), tint: .orange)
        }
    }
}

struct VibrationSensorDetail: View {
    let dc: DC

    private func reading(_ prop: SpecProperty?, unit: String, range: ClosedRange<Double>) -> Double? {
        guard let value = dc.v(prop) else { return nil }
        let number: Double?
        switch value {
        case .bool: return nil
        case .string(let text): number = Double(text.trimmingCharacters(in: CharacterSet(charactersIn: unit + " ")))
        default: number = value.doubleValue
        }
        return number.flatMap { range.contains($0) ? $0 : nil }
    }

    var body: some View {
        let d = dc.device, active = dc.vibrationActive
        let tint = d.isOnline && active == true ? Color.orange : d.category.color
        let detected = L("检测到振动", "Vibration detected")
        let title = !d.isOnline ? L("离线", "Offline") : active.map { $0 ? detected : L("无振动", "No vibration") } ?? L("在线", "Online")
        let battery = reading(dc.p("battery-level") ?? dc.p("battery"), unit: "%", range: 0...100)
        TypeShell(device: d, tint: tint, isOn: d.isOnline, title: title, subtitle: L("动静贴", "Vibration sensor")) {
            VibrationArt(on: d.isOnline, active: active, tint: tint)
        } content: {
            if let angle = dc.p("tilt-angle") {
                let tilt = reading(angle, unit: "°", range: -360...360)
                BigValue(value: tilt.map(fmt1), unit: "°", caption: L("倾斜角度", "Tilt angle"), dim: !d.isOnline, number: tilt)
            }
            ReadoutRow(items: [("battery.75percent", battery.map { L("电量 ", "Battery ") + fmt1($0) + "%" })], tint: tint)
            SensorHistoryCard(device: d, metric: "vibration", title: L("振动记录", "Vibration history"), style: .state(on: detected, off: L("恢复正常", "Clear again")), tint: .orange)
        }
    }
}

struct GasSensorDetail: View {
    let dc: DC
    var body: some View {
        let d = dc.device, alarm = dc.gasAlarm
        let tint = alarm == true ? Color.orange : Color.mint
        let title = !d.isOnline ? L("离线", "Offline") : alarm.map { $0 ? L("检测到燃气", "Gas detected") : L("无燃气泄漏", "No gas leak") } ?? L("在线", "Online")
        TypeShell(device: d, tint: tint, isOn: d.isOnline, title: title, subtitle: L("燃气传感器", "Gas sensor")) {
            GasArt(on: d.isOnline, alarm: alarm, tint: tint)
        } content: {
            if let concentration = dc.p("gas-concentration") {
                BigValue(value: dc.num(concentration).map { fmt1($0) }, unit: concentration.unit == "percentage" ? "%" : "%LEL", caption: L("燃气浓度", "Gas concentration"))
            }
            ReadoutRow(items: [("battery.75percent", dc.num(dc.p("battery-level")).map { L("电量 ", "Battery ") + "\(Int($0))%" })], tint: tint)
            SensorHistoryCard(device: d, metric: "gas", title: L("燃气记录", "Gas history"), style: .state(on: L("检测到燃气", "Gas detected"), off: L("恢复正常", "Clear again")), tint: .orange)
        }
    }
}

struct SmokeSensorDetail: View {
    let dc: DC
    var body: some View {
        let d = dc.device
        let alarm = dc.bool(dc.p("smoke-detection"))
        let tint = alarm == true ? Color.orange : Color.mint
        let title = !d.isOnline ? L("离线", "Offline") : alarm.map { $0 ? L("检测到烟雾", "Smoke detected") : L("无烟雾", "No smoke") } ?? L("在线", "Online")
        TypeShell(device: d, tint: tint, isOn: d.isOnline, title: title, subtitle: L("烟雾传感器", "Smoke sensor")) {
            SmokeArt(on: d.isOnline, alarm: alarm, tint: tint)
        } content: {
            ReadoutRow(items: [("battery.75percent", dc.num(dc.p("battery-level")).map { L("电量 ", "Battery ") + "\(Int($0))%" })], tint: tint)
            SensorHistoryCard(device: d, metric: "smoke", title: L("烟雾记录", "Smoke history"), style: .state(on: L("检测到烟雾", "Smoke detected"), off: L("恢复正常", "Clear again")), tint: .orange)
        }
    }
}
