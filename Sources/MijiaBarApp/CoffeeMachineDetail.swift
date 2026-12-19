import SwiftUI
import MijiaCore

struct CoffeeMachineDetail: View {
    @EnvironmentObject var model: AppModel
    let dc: DC
    var power: SpecProperty? { dc.p("on", in: "coffee-machine") ?? dc.p("on") }
    var writablePower: SpecProperty? { power.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var status: SpecProperty? { dc.p("status", in: "coffee-machine") ?? dc.p("status") }
    var mode: SpecProperty? { dc.p("mode", in: "coffee-machine") ?? dc.p("mode") }
    var target: SpecProperty? { dc.p("target-temperature", in: "coffee-machine") ?? dc.p("target-temperature") }
    /// 待机、关机或离线时熄灭；冲煮、预热或已开机且非空闲时点亮。
    var on: Bool {
        guard dc.device.isOnline else { return false }
        if dc.bool(power) == false { return false }
        if let status, let value = dc.v(status) {
            let name = status.options?.first { Double($0.value) == value.doubleValue }?.description.lowercased() ?? ""
            let idle = ["idle", "off", "standby", "shutdown", "shutting", "pause", "paused", "delay", "error", "fault",
                        "关机", "關機", "待机", "待機", "关闭", "關閉", "暂停", "暫停", "预约", "預約", "故障", "错误", "錯誤"]
            if idle.contains(where: { name.contains($0) }) { return false }
            let hot = ["busy", "brew", "brewing", "preheat", "preheating", "heating", "working", "running", "cooking",
                       "制作", "製作", "冲煮", "沖煮", "预热", "預熱", "加热", "加熱", "工作"]
            if hot.contains(where: { name.contains($0) }) { return true }
            if name.isEmpty { return dc.bool(power) ?? (value.doubleValue == 2 || value.doubleValue == 3 || value.doubleValue == 5) }
        }
        return dc.bool(power) ?? false
    }
    var title: String {
        if !dc.device.isOnline { return L("离线", "Offline") }
        if let text = dc.text(status) { return text }
        if let powered = dc.bool(power) { return powered ? L("已开启", "On") : L("已关闭", "Off") }
        return L("在线", "Online")
    }
    private var properties: [SpecProperty] { [status, target, mode].compactMap { $0 } }
    var reading: SpecProperty? { properties.first { dc.v($0) != nil } }
    var readingValue: String? { dc.text(reading) }
    var readingUnit: String { reading.map { ($0.options ?? []).isEmpty ? unitText($0) : "" } ?? "" }
    var readingCaption: String {
        guard let reading else { return L("状态", "Status") }
        if reading.key == status?.key { return L("状态", "Status") }
        return reading.key == target?.key ? L("目标温度", "Target temperature") : L("模式", "Mode")
    }
    var readouts: [(String, String?)] {
        let main = reading?.key
        return properties.filter { $0.key != main }.map { prop in
            (icon(prop), dc.text(prop).map { caption(prop) + " " + $0 + unit(prop) })
        }
    }
    var settings: [SpecProperty] {
        [mode].compactMap { $0 }.filter { $0.writable && ($0.format == "bool" || $0.options?.isEmpty == false) }
    }
    var sliders: [SpecProperty] {
        let tiles = Set(settings.map(\.key))
        return [target, mode].compactMap { $0 }.filter { $0.writable && $0.isNumber && ($0.range?.count ?? 0) >= 2 && ($0.options ?? []).isEmpty && !tiles.contains($0.key) }
    }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("咖啡机", "Coffee Machine"),
                  powerOn: writablePower.flatMap { dc.bool($0) },
                  onPower: writablePower.map { prop in { model.write(device, prop.key, .bool(!(dc.bool(prop) ?? false))) } }) {
            CoffeeMachineArt(on: on, tint: tint)
        } content: {
            BigValue(value: readingValue, unit: readingUnit, caption: readingCaption, dim: !on)
            ReadoutRow(items: readouts, tint: tint)
            HStack(spacing: 8) {
                ForEach(settings, id: \.key) { prop in
                    PropTile(dc: dc, prop: prop, title: caption(prop), icon: icon(prop), tint: tint)
                }
            }.disabled(!device.isOnline)
            ForEach(sliders, id: \.key) { prop in
                PropSlider(dc: dc, prop: prop, colors: [tint.opacity(0.3), tint], enabled: device.isOnline)
            }
        }
    }
    private func caption(_ prop: SpecProperty) -> String {
        switch prop.name {
        case "target-temperature": return L("目标温度", "Target temperature")
        case "mode": return L("模式", "Mode")
        default: return L("状态", "Status")
        }
    }
    private func unit(_ prop: SpecProperty) -> String { (prop.options ?? []).isEmpty ? unitText(prop) : "" }
    private func icon(_ prop: SpecProperty) -> String { prop.name == "status" ? "info.circle" : propIcon(prop.name) }
}
