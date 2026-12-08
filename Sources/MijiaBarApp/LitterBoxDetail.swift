import SwiftUI
import MijiaCore

struct LitterBoxDetail: View {
    @EnvironmentObject var model: AppModel
    let dc: DC
    var power: SpecProperty? { dc.p("on", in: "cat-litter") ?? dc.p("on", in: "litter-box") ?? dc.p("on") }
    var writablePower: SpecProperty? { power.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var litter: SpecProperty? { dc.p("cat-litter-left-level") ?? dc.p("litter-level") ?? dc.p("left-level", in: "cat-litter") }
    var status: SpecProperty? { dc.p("status", in: "cat-litter") ?? dc.p("status", in: "litter-box") ?? dc.p("status") }
    var trash: SpecProperty? { dc.p("trash-can-status") ?? dc.p("status", in: "trash-can") }
    var deodorant: SpecProperty? { dc.p("deodorant-left-level") ?? dc.p("deodorant-life-level") ?? dc.p("left-level", in: "deodorant") }
    var on: Bool { dc.device.isOnline && (dc.bool(power) ?? false) }
    var title: String {
        if !dc.device.isOnline { return L("离线", "Offline") }
        if dc.bool(power) == false { return L("已关闭", "Off") }
        return on ? L("已开启", "On") : L("在线", "Online")
    }
    var reading: SpecProperty? { [litter, status, trash, deodorant].compactMap { $0 }.first { dc.v($0) != nil } }
    var readingValue: String? { dc.text(reading) }
    var readingUnit: String { reading.map { ($0.options ?? []).isEmpty ? unitText($0) : "" } ?? "" }
    var readingCaption: String {
        guard let reading else { return L("猫砂余量", "Litter level") }
        if reading.key == litter?.key { return L("猫砂余量", "Litter level") }
        if reading.key == status?.key { return L("状态", "Status") }
        return reading.key == trash?.key ? L("集便盒", "Waste drawer") : L("除臭剂余量", "Deodorant life")
    }
    var readouts: [(String, String?)] {
        [("info.circle", dc.text(status)),
         ("shippingbox", dc.text(trash)),
         ("leaf", deodorant.flatMap { prop in dc.text(prop).map { L("除臭剂余量", "Deodorant life") + " " + $0 + (prop.options?.isEmpty == false ? "" : unitText(prop)) } }),
         ("battery.100percent", dc.text(dc.p("battery-level")))]
    }
    var settings: [SpecProperty] { [dc.p("mode"), dc.p("physical-controls-locked"), dc.p("indicator-light", in: "cat-litter") ?? dc.p("indicator-light", in: "litter-box")].compactMap { $0 }.filter { $0.writable && ($0.format == "bool" || !($0.options ?? []).isEmpty) } }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("猫砂盆", "Litter box"),
                  powerOn: writablePower.flatMap { dc.bool($0) }, onPower: writablePower.map { prop in { model.write(device, prop.key, .bool(!(dc.bool(prop) ?? false))) } }) {
            LitterBoxArt(on: on, tint: tint)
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
