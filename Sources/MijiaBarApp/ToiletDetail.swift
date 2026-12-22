import SwiftUI
import MijiaCore

struct ToiletDetail: View {
    @EnvironmentObject var model: AppModel
    let dc: DC

    private func first(_ names: String...) -> SpecProperty? {
        let services = ["toilet", "seat", "wash", "dry", "bidet", "toiletlid", "custom"]
        for name in names {
            for service in services {
                if let prop = dc.p(name, in: service) { return prop }
            }
            if let prop = dc.p(name) { return prop }
        }
        return nil
    }
    var power: SpecProperty? { first("on", "starting") }
    var writablePower: SpecProperty? { power.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var status: SpecProperty? { first("status") }
    var mode: SpecProperty? { first("mode") }
    var seatHeating: SpecProperty? { first("seat-heating", "heating", "seatheating") }
    var seatTemp: SpecProperty? { first("seat-temperature", "seattemperature") }
    var waterTemp: SpecProperty? { first("water-temperature", "watertemperature") }
    var seating: SpecProperty? { first("seating-state") }
    var flush: SpecProperty? { first("flush") }
    var wash: SpecProperty? { first("deodorization", "wash") }

    private var actions: [SpecAction] {
        let names = ["flush", "start-flush", "toilet-flush", "start-wash", "start-hip-wash", "start-women-washing", "wash", "stop"]
        let all = dc.spec?.controlServices.flatMap(\.actions) ?? []
        var seen = Set<String>()
        return names.compactMap { name in all.first { $0.name == name && $0.inputs.isEmpty } }.filter { seen.insert($0.key).inserted }
    }

    private var statusName: String? {
        guard let status, let value = dc.v(status) else { return nil }
        return status.options?.first { Double($0.value) == value.doubleValue }?.description.lowercased() ?? value.description.lowercased()
    }
    private var statusIsIdle: Bool {
        guard let name = statusName else { return false }
        return ["off", "offline", "idle", "standby", "sleep", "shutdown", "paused", "error", "fault",
                "关机", "關機", "关闭", "關閉", "待机", "待機", "休眠", "空闲", "空閒", "暂停", "暫停", "故障", "错误", "錯誤"]
            .contains { name.contains($0) }
    }
    var on: Bool {
        guard dc.device.isOnline else { return false }
        if dc.bool(power) == false { return false }
        if dc.bool(seatHeating) == true { return true }
        if statusIsIdle { return false }
        if let powerValue = dc.bool(power) { return powerValue }
        if let status, let value = dc.v(status) { return value.doubleValue != 0 }
        return true
    }
    var title: String {
        if !dc.device.isOnline { return L("离线", "Offline") }
        if let text = dc.text(status) { return text }
        if dc.bool(seatHeating) == true { return L("座圈加热", "Seat heating") }
        if let powered = dc.bool(power) { return powered ? L("已开启", "On") : L("已关闭", "Off") }
        return L("在线", "Online")
    }

    private var known: [SpecProperty] { unique([seatTemp, waterTemp, seatHeating, mode, status, seating, flush, wash]) }
    private var writableKnown: [SpecProperty] {
        let all = dc.spec?.controlServices.flatMap(\.properties) ?? []
        return unique((known + all).map { Optional($0) }).filter { $0.writable && $0.key != power?.key }
    }
    var reading: SpecProperty? { [seatTemp, waterTemp, status, mode, seating].compactMap { $0 }.first { dc.v($0) != nil } }
    var readingValue: String? { dc.text(reading) }
    var readingUnit: String { reading.map { ($0.options ?? []).isEmpty ? unitText($0) : "" } ?? "" }
    var readingCaption: String {
        guard let reading else { return L("状态", "Status") }
        return caption(reading)
    }
    var readouts: [(String, String?)] {
        let main = reading?.key
        return known.filter { $0.key != main }.map { p in
            (icon(p), dc.text(p).map { caption(p) + " " + $0 + (($0.isEmpty || !($0.first?.isNumber ?? false)) ? "" : unitText(p)) })
        }
    }
    var settings: [SpecProperty] {
        writableKnown.filter { $0.format == "bool" || ($0.options?.isEmpty == false) }
    }
    var sliders: [SpecProperty] {
        let tiles = Set(settings.map(\.key))
        return writableKnown.filter { $0.isNumber && ($0.range?.count ?? 0) >= 2 && ($0.options ?? []).isEmpty && !tiles.contains($0.key) }
    }

    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("智能马桶", "Smart Toilet"),
                  powerOn: writablePower.flatMap { dc.bool($0) },
                  onPower: writablePower.map { prop in { model.write(device, prop.key, .bool(!(dc.bool(prop) ?? false))) } }) {
            ToiletArt(on: on, tint: tint)
        } content: {
            BigValue(value: readingValue, unit: readingUnit, caption: readingCaption, dim: !on)
            ReadoutRow(items: readouts, tint: tint)
            HStack(spacing: 8) {
                ForEach(settings, id: \.key) { prop in
                    PropTile(dc: dc, prop: prop, title: caption(prop), icon: icon(prop), tint: tint)
                }
                ForEach(actions, id: \.key) { action in
                    ActionTile(title: actionTitle(action), icon: actionIcon(action), tint: tint) { model.runAction(device, action) }
                }
            }.disabled(!device.isOnline)
            ForEach(sliders, id: \.key) { prop in
                PropSlider(dc: dc, prop: prop, colors: [tint.opacity(0.3), tint], enabled: device.isOnline)
            }
        }
    }

    private func unique(_ properties: [SpecProperty?]) -> [SpecProperty] {
        var seen = Set<String>()
        return properties.compactMap { $0 }.filter { seen.insert($0.key).inserted }
    }
    private func caption(_ prop: SpecProperty) -> String {
        switch prop.name {
        case "seat-heating", "heating", "seatheating": return L("座圈加热", "Seat heating")
        case "seat-temperature", "seattemperature": return L("座圈温度", "Seat temperature")
        case "water-temperature", "watertemperature": return L("水温", "Water temperature")
        case "mode": return L("模式", "Mode")
        case "seating-state": return L("着座", "Seated")
        case "flush": return L("冲水", "Flush")
        case "deodorization", "wash": return L("冲洗", "Wash")
        default: return L("状态", "Status")
        }
    }
    private func icon(_ prop: SpecProperty) -> String {
        switch prop.name {
        case "seat-heating", "heating", "seatheating": return "thermometer.sun"
        case "seat-temperature", "seattemperature", "water-temperature", "watertemperature": return "thermometer.medium"
        case "mode": return "slider.horizontal.3"
        case "seating-state": return "figure.seated.side"
        case "flush": return "drop"
        case "deodorization", "wash": return "drop"
        case "status": return "info.circle"
        default: return propIcon(prop.name)
        }
    }
    private func actionTitle(_ action: SpecAction) -> String {
        switch action.name {
        case "flush", "start-flush", "toilet-flush": return L("冲水", "Flush")
        case "stop": return L("停止", "Stop")
        default: return L("冲洗", "Wash")
        }
    }
    private func actionIcon(_ action: SpecAction) -> String {
        action.name == "stop" ? "stop.fill" : "drop"
    }
}
