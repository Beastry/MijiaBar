import SwiftUI
import MijiaCore

struct MicrowaveDetail: View {
    @EnvironmentObject var model: AppModel
    let dc: DC
    var power: SpecProperty? { dc.p("on", in: "microwave-oven") ?? dc.p("on", in: "microwave") ?? dc.p("on") }
    var writablePower: SpecProperty? { power.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var temperature: SpecProperty? { dc.p("temperature") }
    var target: SpecProperty? { dc.p("target-temperature") }
    var mode: SpecProperty? { dc.p("mode") }
    var status: SpecProperty? { dc.p("status") }
    var remaining: SpecProperty? { dc.p("left-time") ?? dc.p("remaining-time") }
    var reading: SpecProperty? { [temperature, target].compactMap { $0 }.first { dc.num($0) != nil } }
    var activity: String? {
        guard let status, let value = dc.v(status) else { return nil }
        return status.options?.first { Double($0.value) == value.doubleValue }?.description.lowercased() ?? value.description.lowercased()
    }
    var idle: Bool { activity.map { ["idle", "off", "standby", "待机", "待機", "关闭", "關閉"].contains($0) } ?? false }
    var on: Bool {
        dc.device.isOnline && !idle && (dc.bool(power) ?? activity.map { ["cooking", "heating", "working", "running", "烹饪中", "烹飪中", "加热中", "加熱中"].contains($0) } ?? false)
    }
    var title: String {
        if !dc.device.isOnline { return L("离线", "Offline") }
        if dc.bool(power) == false || idle { return L("已关闭", "Off") }
        if on { return L("已开启", "On") }
        return L("在线", "Online")
    }
    var readingValue: String? { reading.flatMap { dc.num($0).map { fmt1($0) } } ?? dc.text(mode) ?? dc.text(remaining) }
    var readingUnit: String { reading != nil ? "°C" : dc.text(mode) != nil ? "" : remaining.map { unitText($0) } ?? "" }
    var readingCaption: String {
        if reading != nil { return reading?.name == "target-temperature" ? L("目标温度", "Target temperature") : L("温度", "Temperature") }
        return dc.text(mode) != nil ? L("模式", "Mode") : L("剩余时间", "Remaining")
    }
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
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("微波炉", "Microwave"),
                  powerOn: writablePower.flatMap { dc.bool($0) }, onPower: writablePower.map { prop in { model.write(device, prop.key, .bool(!(dc.bool(prop) ?? false))) } }) {
            MicrowaveArt(on: on, tint: tint)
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
}
