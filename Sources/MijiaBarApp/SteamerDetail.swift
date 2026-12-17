import SwiftUI
import MijiaCore

struct SteamerDetail: View {
    let dc: DC
    var target: SpecProperty? { dc.p("target-temperature", in: "electric-steamer") }
    var left: SpecProperty? { dc.p("left-time", in: "electric-steamer") }
    var mode: SpecProperty? { dc.p("mode", in: "electric-steamer") }
    var status: SpecProperty? { dc.p("status", in: "electric-steamer") }
    /// 没有电源属性，按烹饪和保温状态点亮。
    var on: Bool {
        guard dc.device.isOnline, let status, let code = dc.num(status) else { return false }
        let name = status.options?.first { Double($0.value) == code }?.description.lowercased() ?? ""
        let idle = ["idle", "off", "standby", "shutdown", "pause", "scheduled", "关机", "關機", "待机", "待機", "暂停", "暫停", "预约", "預約"]
        if idle.contains(where: { name.contains($0) }) { return false }
        switch name {
        case "cooking", "steaming", "keep warm", "keepwarm", "keeping warm", "烹饪", "烹飪", "烹饪中", "烹飪中", "保温", "保溫", "保温中", "保溫中": return true
        default: return code == 4 || code == 6
        }
    }
    var title: String {
        if !dc.device.isOnline { return L("离线", "Offline") }
        return dc.text(status) ?? L("在线", "Online")
    }
    private var properties: [SpecProperty] { [target, left, mode].compactMap { $0 } }
    var reading: SpecProperty? { properties.first { dc.v($0) != nil } }
    var readingValue: String? { dc.text(reading) }
    var readingUnit: String { reading.map { unit($0) } ?? "" }
    var readingCaption: String { reading.map { caption($0) } ?? L("目标温度", "Target temperature") }
    var readouts: [(String, String?)] {
        let main = reading?.key
        return properties.filter { $0.key != main }.map { prop in
            (icon(prop), dc.text(prop).map { caption(prop) + " " + $0 + unit(prop) })
        }
    }
    var settings: [SpecProperty] {
        properties.filter { $0.writable && ($0.format == "bool" || $0.options?.isEmpty == false) }
    }
    var sliders: [SpecProperty] {
        properties.filter { $0.writable && $0.isNumber && ($0.range?.count ?? 0) >= 2 && ($0.options ?? []).isEmpty }
    }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("电蒸锅", "Steamer")) {
            SteamerArt(on: on, tint: tint)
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
        case "left-time": return L("剩余时间", "Remaining")
        default: return L("模式", "Mode")
        }
    }
    private func unit(_ prop: SpecProperty) -> String { (prop.options ?? []).isEmpty ? unitText(prop) : "" }
    private func icon(_ prop: SpecProperty) -> String { prop.name == "left-time" ? "clock" : propIcon(prop.name) }
}
