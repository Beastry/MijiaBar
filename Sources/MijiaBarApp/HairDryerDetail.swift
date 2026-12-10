import SwiftUI
import MijiaCore

struct HairDryerDetail: View {
    @EnvironmentObject var model: AppModel
    let dc: DC
    var power: SpecProperty? { dc.p("on", in: "hair-dryer") ?? dc.p("on") }
    var writablePower: SpecProperty? { power.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var temperature: SpecProperty? { dc.p("temperature", in: "hair-dryer") ?? dc.p("temperature") }
    var target: SpecProperty? { dc.p("target-temperature") }
    var wind: SpecProperty? { dc.p("fan-level") ?? dc.p("speed-level") ?? dc.p("wind-speed") }
    var mode: SpecProperty? { dc.p("mode", in: "hair-dryer") ?? dc.p("mode") }
    var status: SpecProperty? { dc.p("status", in: "hair-dryer") ?? dc.p("status") }
    var on: Bool { dc.device.isOnline && (dc.bool(power) ?? false) }
    var title: String {
        if !dc.device.isOnline { return L("离线", "Offline") }
        if dc.bool(power) == false { return L("已关闭", "Off") }
        return on ? L("已开启", "On") : L("在线", "Online")
    }
    var reading: SpecProperty? { [temperature, target, wind, mode].compactMap { $0 }.first { dc.v($0) != nil } }
    var readingValue: String? { dc.text(reading) }
    var readingUnit: String { reading.map { ($0.options ?? []).isEmpty ? unitText($0) : "" } ?? "" }
    var readingCaption: String {
        guard let reading else { return L("温度", "Temperature") }
        if reading.key == temperature?.key { return L("温度", "Temperature") }
        if reading.key == target?.key { return L("目标温度", "Target temperature") }
        return reading.key == wind?.key ? L("风速", "Speed") : L("模式", "Mode")
    }
    var readouts: [(String, String?)] {
        [("thermometer.medium", labeled(temperature, L("温度", "Temperature"))),
         ("wind", labeled(wind, L("风速", "Speed"))),
         ("slider.horizontal.3", dc.text(mode).map { L("模式", "Mode") + " " + $0 }),
         ("info.circle", dc.text(status))]
    }
    var settings: [SpecProperty] {
        [mode, wind, target, dc.p("physical-controls-locked"), dc.p("indicator-light", in: "hair-dryer") ?? dc.p("indicator-light")]
            .compactMap { $0 }.filter { $0.writable && ($0.format == "bool" || !($0.options ?? []).isEmpty) }
    }
    var sliders: [SpecProperty] {
        let tiles = Set(settings.map(\.key))
        return [target, temperature, wind].compactMap { $0 }.filter { $0.writable && $0.range != nil && ($0.options ?? []).isEmpty && !tiles.contains($0.key) }
    }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("吹风机", "Hair dryer"),
                  powerOn: writablePower.flatMap { dc.bool($0) }, onPower: writablePower.map { prop in { model.write(device, prop.key, .bool(!(dc.bool(prop) ?? false))) } }) {
            HairDryerArt(on: on, tint: tint)
        } content: {
            BigValue(value: readingValue, unit: readingUnit, caption: readingCaption, dim: !on)
            ReadoutRow(items: readouts, tint: tint)
            HStack(spacing: 8) {
                ForEach(settings, id: \.key) { prop in
                    PropTile(dc: dc, prop: prop, title: dc.label(prop), icon: prop.key == wind?.key ? "wind" : "slider.horizontal.3", tint: tint)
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
