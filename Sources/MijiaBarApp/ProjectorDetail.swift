import SwiftUI
import MijiaCore

struct ProjectorDetail: View {
    @EnvironmentObject var model: AppModel
    let dc: DC

    private func first(_ names: String...) -> SpecProperty? {
        names.lazy.compactMap { name in
            dc.p(name, in: "projector") ?? dc.p(name, in: "display") ?? dc.p(name, in: "speaker") ?? dc.p(name)
        }.first
    }
    var power: SpecProperty? { first("on") }
    var writablePower: SpecProperty? { power.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var status: SpecProperty? { first("status") }
    var brightness: SpecProperty? { first("brightness") }
    var volume: SpecProperty? { first("volume") }
    var mute: SpecProperty? { first("mute") }
    var input: SpecProperty? { first("input-control", "input", "source") }
    var inputControl: SpecProperty? { input }
    var mode: SpecProperty? { first("mode") }
    var workingTime: SpecProperty? { first("working-time", "work-time", "left-time") }

    private var statusName: String? {
        guard let status, let value = dc.v(status) else { return nil }
        return status.options?.first { Double($0.value) == value.doubleValue }?.description.lowercased() ?? value.description.lowercased()
    }
    private var statusIsIdle: Bool {
        guard let name = statusName else { return false }
        return ["off", "offline", "idle", "standby", "sleep", "shutdown", "paused", "error", "fault",
                "关机", "關機", "关闭", "關閉", "待机", "待機", "休眠", "暂停", "暫停", "故障", "错误", "錯誤"]
            .contains { name.contains($0) }
    }
    var on: Bool {
        guard dc.device.isOnline else { return false }
        if dc.bool(power) == false || statusIsIdle { return false }
        if let powerValue = dc.bool(power) { return powerValue }
        if let status, let value = dc.v(status) { return value.doubleValue != 0 }
        return false
    }
    var title: String {
        if !dc.device.isOnline { return L("离线", "Offline") }
        if let text = dc.text(status) { return text }
        if let powered = dc.bool(power) { return powered ? L("已开启", "On") : L("已关闭", "Off") }
        return L("在线", "Online")
    }

    private var known: [SpecProperty] { unique([brightness, volume, status, mute, input, mode, workingTime]) }
    private var writableKnown: [SpecProperty] {
        let all = dc.spec?.controlServices.flatMap(\.properties) ?? []
        return unique((known + all).map { Optional($0) }).filter { $0.writable && $0.key != power?.key }
    }
    var reading: SpecProperty? { [brightness, volume, status, mode, workingTime, input].compactMap { $0 }.first { dc.v($0) != nil } }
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
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("投影仪", "Projector"),
                  powerOn: writablePower.flatMap { dc.bool($0) },
                  onPower: writablePower.map { prop in { model.write(device, prop.key, .bool(!(dc.bool(prop) ?? false))) } }) {
            ProjectorArt(on: on, tint: tint)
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

    private func unique(_ properties: [SpecProperty?]) -> [SpecProperty] {
        var seen = Set<String>()
        return properties.compactMap { $0 }.filter { seen.insert($0.key).inserted }
    }
    private func caption(_ prop: SpecProperty) -> String {
        switch prop.name {
        case "brightness": return L("亮度", "Brightness")
        case "volume": return L("音量", "Volume")
        case "mute": return L("静音", "Mute")
        case "input-control", "input", "source": return L("输入", "Input")
        case "mode": return L("模式", "Mode")
        case "working-time", "work-time": return L("工作时间", "Working time")
        case "left-time": return L("剩余时间", "Remaining")
        default: return L("状态", "Status")
        }
    }
    private func icon(_ prop: SpecProperty) -> String {
        switch prop.name {
        case "brightness": return "sun.max"
        case "volume": return "speaker.wave.2"
        case "mute": return "speaker.slash"
        case "input-control", "input", "source": return "rectangle.on.rectangle"
        case "working-time", "work-time", "left-time": return "clock"
        case "status": return "info.circle"
        default: return propIcon(prop.name)
        }
    }
}
