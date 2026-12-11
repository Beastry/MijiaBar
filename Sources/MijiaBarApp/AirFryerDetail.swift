import SwiftUI
import MijiaCore

struct AirFryerDetail: View {
    let dc: DC
    var target: SpecProperty? { dc.p("target-temperature", in: "air-fryer") ?? dc.p("target-temperature") }
    var left: SpecProperty? { dc.p("left-time", in: "air-fryer") ?? dc.p("left-time") }
    var mode: SpecProperty? { dc.p("mode", in: "air-fryer") ?? dc.p("mode") }
    var status: SpecProperty? { dc.p("status", in: "air-fryer") ?? dc.p("status") }
    /// 公开规格没有 on。烹饪中 / 保温中（含 status 4、10）才点亮炸篮暖光。
    var on: Bool {
        guard dc.device.isOnline, let status, let value = dc.v(status) else { return false }
        let raw = status.options?.first { Double($0.value) == value.doubleValue }?.description.lowercased() ?? ""
        let idle = ["idle", "off", "standby", "shutdown", "shutting", "paused", "pause", "scheduled", "关机", "待机", "关闭", "暂停", "预约", "待機", "關閉", "暫停", "預約"]
        if idle.contains(where: { raw.contains($0) }) { return false }
        let hot = ["cooking", "cook", "keep warm", "keepwarm", "keeping", "preheat", "heating", "working", "running", "烹饪", "保温", "预热", "烹飪", "保溫", "預熱"]
        if hot.contains(where: { raw.contains($0) }) { return true }
        return value.doubleValue == 4 || value.doubleValue == 10
    }
    var title: String {
        if !dc.device.isOnline { return L("离线", "Offline") }
        if let text = dc.text(status) { return text }
        return L("在线", "Online")
    }
    var reading: SpecProperty? { [target, left, mode].compactMap { $0 }.first { dc.v($0) != nil } }
    var readingValue: String? { dc.text(reading) }
    var readingUnit: String { reading.map { ($0.options ?? []).isEmpty ? unitText($0) : "" } ?? "" }
    var readingCaption: String {
        guard let reading else { return L("目标温度", "Target temperature") }
        if reading.key == target?.key { return L("目标温度", "Target temperature") }
        return reading.key == left?.key ? L("剩余时间", "Remaining") : L("模式", "Mode")
    }
    var readouts: [(String, String?)] {
        [("thermometer.medium", labeled(target, L("目标温度", "Target temperature"))),
         ("clock", labeled(left, L("剩余时间", "Remaining"))),
         ("slider.horizontal.3", dc.text(mode).map { L("模式", "Mode") + " " + $0 }),
         ("info.circle", dc.text(status))]
    }
    var settings: [SpecProperty] {
        [mode].compactMap { $0 }.filter { $0.writable && ($0.format == "bool" || !($0.options ?? []).isEmpty) }
    }
    var sliders: [SpecProperty] {
        let tiles = Set(settings.map(\.key))
        return [target, left, mode].compactMap { $0 }.filter { $0.writable && $0.range != nil && ($0.options ?? []).isEmpty && !tiles.contains($0.key) }
    }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("空气炸锅", "Air fryer")) {
            AirFryerArt(on: on, tint: tint)
        } content: {
            BigValue(value: readingValue, unit: readingUnit, caption: readingCaption, dim: !on)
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
    private func labeled(_ prop: SpecProperty?, _ caption: String) -> String? {
        guard let prop, let text = dc.text(prop) else { return nil }
        return caption + " " + text + ((prop.options ?? []).isEmpty ? unitText(prop) : "")
    }
}
