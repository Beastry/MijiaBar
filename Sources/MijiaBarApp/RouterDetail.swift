import SwiftUI
import MijiaCore

struct RouterDetail: View {
    @EnvironmentObject var model: AppModel
    let dc: DC

    var power: SpecProperty? { dc.p("on", in: "router") ?? dc.p("on", in: "wifi-router") ?? dc.p("on") }
    var writablePower: SpecProperty? { power.flatMap { $0.writable && $0.format == "bool" ? $0 : nil } }
    var status: SpecProperty? { dc.p("status", in: "router") ?? dc.p("status", in: "wifi-router") ?? dc.p("status") }
    var connectedDevices: SpecProperty? { first("connected-device-number", "connected-device-count", "device-number", "connected-devices") }
    var downloadSpeed: SpecProperty? { first("download-speed", "download-rate") }
    var uploadSpeed: SpecProperty? { first("upload-speed", "upload-rate") }
    var wifiEnabled: SpecProperty? { first("wifi-enabled", "wifi-on") }
    var mode: SpecProperty? { dc.p("mode", in: "router") ?? dc.p("mode") }
    var connected: SpecProperty? { connectedDevices }
    var download: SpecProperty? { downloadSpeed }
    var upload: SpecProperty? { uploadSpeed }
    var wifi: SpecProperty? { wifiEnabled }

    private func first(_ names: String...) -> SpecProperty? { names.lazy.compactMap { dc.p($0, in: "router") ?? dc.p($0, in: "wifi-router") ?? dc.p($0) }.first }

    private var statusDescription: String? {
        guard let status, let value = dc.v(status) else { return nil }
        return status.options?.first { Double($0.value) == value.doubleValue }?.description.lowercased() ?? value.description.lowercased()
    }
    private var statusIdle: Bool {
        guard let name = statusDescription else { return false }
        return ["offline", "disconnected", "disconnect", "disabled", "off", "idle", "standby", "error", "fault",
                "离线", "離線", "断开", "斷開", "关闭", "關閉", "关机", "關機", "待机", "待機", "故障", "錯誤", "错误"].contains { name.contains($0) }
    }
    var on: Bool {
        guard dc.device.isOnline, dc.bool(power) != false, !statusIdle else { return false }
        return dc.bool(power) ?? true
    }
    var title: String {
        if !dc.device.isOnline { return L("离线", "Offline") }
        if let text = dc.text(status) { return text }
        if let powered = dc.bool(power) { return powered ? L("已开启", "On") : L("已关闭", "Off") }
        return L("在线", "Online")
    }

    private var readings: [SpecProperty] { unique([status, connectedDevices, downloadSpeed, uploadSpeed, wifiEnabled, mode]) }
    private var writableProperties: [SpecProperty] {
        unique((dc.spec?.controlServices.flatMap(\.properties) ?? []).filter { $0.writable && $0.key != writablePower?.key })
    }
    var reading: SpecProperty? { [status, connectedDevices, downloadSpeed, uploadSpeed].compactMap { $0 }.first { dc.v($0) != nil } }
    var readingValue: String? { dc.text(reading) }
    var readingUnit: String { reading.map { ($0.options ?? []).isEmpty ? unitText($0) : "" } ?? "" }
    var readingCaption: String { reading.map(caption) ?? L("状态", "Status") }
    var readouts: [(String, String?)] {
        let main = reading?.key
        return readings.filter { $0.key != main }.map { p in
            (icon(p), dc.text(p).map { caption(p) + " " + $0 + (($0.isEmpty || !($0.first?.isNumber ?? false)) ? "" : unitText(p)) })
        }
    }
    var settings: [SpecProperty] { writableProperties.filter { $0.format == "bool" || ($0.options?.isEmpty == false) } }
    var sliders: [SpecProperty] { writableProperties.filter { $0.isNumber && ($0.range?.count ?? 0) >= 2 && ($0.options ?? []).isEmpty } }

    var body: some View {
        let device = dc.device, tint = device.category.color
        TypeShell(device: device, tint: tint, isOn: on, title: title, subtitle: L("路由器", "Router"),
                  powerOn: writablePower.flatMap { dc.bool($0) },
                  onPower: writablePower.map { prop in { model.write(device, prop.key, .bool(!(dc.bool(prop) ?? false))) } }) {
            RouterArt(on: on, tint: tint)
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
        case "connected-device-number", "connected-device-count", "device-number", "connected-devices": return L("连接设备", "Connected devices")
        case "download-speed", "download-rate": return L("下载速度", "Download speed")
        case "upload-speed", "upload-rate": return L("上传速度", "Upload speed")
        case "wifi-enabled", "wifi-on": return L("Wi-Fi", "Wi-Fi")
        case "mode": return L("模式", "Mode")
        case "status": return L("状态", "Status")
        default: return dc.label(prop)
        }
    }
    private func icon(_ prop: SpecProperty) -> String {
        switch prop.name {
        case "connected-device-number", "connected-device-count", "device-number", "connected-devices": return "person.2"
        case "download-speed", "download-rate": return "arrow.down.circle"
        case "upload-speed", "upload-rate": return "arrow.up.circle"
        case "wifi-enabled", "wifi-on": return "wifi"
        case "status": return "info.circle"
        default: return propIcon(prop.name)
        }
    }
}
