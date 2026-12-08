import SwiftUI
import MijiaCore

struct PetWatererDetail: View {
    @EnvironmentObject var model: AppModel
    let dc: DC
    var power: SpecProperty? { dc.p("on", in: "pet-waterer") ?? dc.p("on") }
    var writablePower: SpecProperty? { power.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var water: SpecProperty? { dc.p("water-level") }
    var filter: SpecProperty? { dc.p("filter-life-level") ?? dc.p("filter-left-time") }
    var mode: SpecProperty? { dc.p("mode") }
    var on: Bool { dc.device.isOnline && (dc.bool(power) ?? false) }
    var title: String {
        if !dc.device.isOnline { return L("离线", "Offline") }
        if dc.bool(power) == false { return L("已关闭", "Off") }
        return on ? L("已开启", "On") : L("在线", "Online")
    }
    var reading: SpecProperty? { [water, filter, mode].compactMap { $0 }.first { dc.v($0) != nil } }
    var readingValue: String? { dc.text(reading) }
    var readingUnit: String { reading.map { ($0.options ?? []).isEmpty ? unitText($0) : "" } ?? "" }
    var readingCaption: String {
        guard let reading else { return L("水位", "Water level") }
        if reading.key == water?.key { return L("水位", "Water level") }
        return reading.key == filter?.key ? L("滤芯", "Filter") : L("模式", "Mode")
    }
    var readouts: [(String, String?)] {
        [("slider.horizontal.3", dc.text(mode).map { L("模式", "Mode") + " " + $0 }),
         ("line.3.horizontal.decrease.circle", filter.flatMap { prop in dc.text(prop).map { L("滤芯", "Filter") + " " + $0 + unitText(prop) } }),
         ("info.circle", dc.text(dc.p("status"))),
         ("battery.100percent", dc.text(dc.p("battery-level")))]
    }
    var settings: [SpecProperty] { [mode, dc.p("physical-controls-locked"), dc.p("indicator-light", in: "pet-waterer")].compactMap { $0 }.filter { $0.writable && ($0.format == "bool" || !($0.options ?? []).isEmpty) } }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("宠物饮水机", "Pet water fountain"),
                  powerOn: writablePower.flatMap { dc.bool($0) }, onPower: writablePower.map { prop in { model.write(device, prop.key, .bool(!(dc.bool(prop) ?? false))) } }) {
            PetWatererArt(on: on, tint: tint)
        } content: {
            BigValue(value: readingValue, unit: readingUnit, caption: readingCaption, dim: !on)
            ReadoutRow(items: readouts, tint: tint)
            HStack(spacing: 8) {
                ForEach(settings, id: \.key) { prop in
                    PropTile(dc: dc, prop: prop, title: dc.label(prop), icon: "slider.horizontal.3", tint: tint)
                }
            }
        }
    }
}
