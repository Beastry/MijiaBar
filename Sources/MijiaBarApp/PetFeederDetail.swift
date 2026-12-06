import SwiftUI
import MijiaCore

struct PetFeederDetail: View {
    @EnvironmentObject var model: AppModel
    let dc: DC
    var power: SpecProperty? { dc.p("on", in: "pet-feeder") ?? dc.p("on") }
    var writablePower: SpecProperty? { power.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var food: SpecProperty? { dc.p("food-level") ?? dc.p("remaining-food") }
    var nextMeal: SpecProperty? { dc.p("next-feeding-time") ?? dc.p("next-meal-time") }
    var schedule: SpecProperty? { dc.p("feeding-plan") ?? dc.p("feeding-schedule") }
    var mode: SpecProperty? { dc.p("mode") }
    var portion: SpecProperty? { dc.p("feeding-measure") ?? dc.p("portion") }
    var status: SpecProperty? { dc.p("status") }
    var on: Bool { dc.device.isOnline && (dc.bool(power) ?? false) }
    var title: String {
        if !dc.device.isOnline { return L("离线", "Offline") }
        if dc.bool(power) == false { return L("已关闭", "Off") }
        return on ? L("已开启", "On") : L("在线", "Online")
    }
    var reading: SpecProperty? { [food, nextMeal, schedule, mode, portion].compactMap { $0 }.first { dc.v($0) != nil } }
    var readingValue: String? { dc.text(reading) }
    var readingUnit: String { reading.map { ($0.options ?? []).isEmpty ? unitText($0) : "" } ?? "" }
    var readingCaption: String {
        guard let reading else { return L("剩余粮量", "Food remaining") }
        if reading.key == food?.key { return L("剩余粮量", "Food remaining") }
        if reading.key == nextMeal?.key { return L("下次喂食", "Next meal") }
        if reading.key == schedule?.key { return L("喂食计划", "Feeding schedule") }
        return reading.key == mode?.key ? L("模式", "Mode") : L("喂食份量", "Portion")
    }
    var readouts: [(String, String?)] {
        [("slider.horizontal.3", dc.text(mode).map { L("模式", "Mode") + " " + $0 }),
         ("scalemass", dc.text(portion).map { L("喂食份量", "Portion") + " " + $0 }),
         ("clock", dc.text(nextMeal).map { L("下次喂食", "Next meal") + " " + $0 }),
         ("calendar", dc.text(schedule).map { L("喂食计划", "Feeding schedule") + " " + $0 }),
         ("info.circle", dc.text(status)),
         ("battery.100percent", dc.text(dc.p("battery-level")))]
    }
    var settings: [SpecProperty] { [mode, portion, schedule].compactMap { $0 }.filter { $0.writable && ($0.format == "bool" || !($0.options ?? []).isEmpty) } }
    var sliders: [SpecProperty] { [portion].compactMap { $0 }.filter { $0.writable && $0.range != nil && $0.options?.isEmpty != false } }
    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("宠物喂食器", "Pet feeder"),
                  powerOn: writablePower.flatMap { dc.bool($0) }, onPower: writablePower.map { prop in { model.write(device, prop.key, .bool(!(dc.bool(prop) ?? false))) } }) {
            PetFeederArt(on: on, tint: tint)
        } content: {
            BigValue(value: readingValue, unit: readingUnit, caption: readingCaption, dim: !on)
            ReadoutRow(items: readouts, tint: tint)
            HStack(spacing: 8) {
                ForEach(settings, id: \.key) { prop in
                    PropTile(dc: dc, prop: prop, title: prop.key == mode?.key ? L("模式", "Mode") : prop.key == portion?.key ? L("喂食份量", "Portion") : L("喂食计划", "Feeding schedule"), icon: "slider.horizontal.3", tint: tint)
                }
            }
            ForEach(sliders, id: \.key) { prop in
                PropSlider(dc: dc, prop: prop, colors: [tint.opacity(0.3), tint], enabled: device.isOnline)
            }
        }
    }
}
