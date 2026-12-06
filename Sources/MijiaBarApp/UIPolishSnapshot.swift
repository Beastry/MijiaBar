import SwiftUI
import AppKit
import MijiaCore

extension Snapshot {
    static func uiPolish(dir: String) {
        NSApplication.shared.setActivationPolicy(.accessory)
        let output = URL(fileURLWithPath: dir)
        do { try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true) }
        catch { print("ui-polish-snapshot: \(error)"); exit(1) }
        let model = AppModel(mock: true)
        guard let device = model.devices.first(where: { $0.category == .light }), let state = model.states[device.did] else {
            print("ui-polish-snapshot: missing mock light"); exit(1)
        }
        for (suffix, name, scheme) in [("light", NSAppearance.Name.aqua, ColorScheme.light), ("dark", .darkAqua, .dark)] {
            appearance = NSAppearance(named: name)
            render(TypeDetailView(device: device, state: state).padding(12)
                .frame(maxHeight: .infinity, alignment: .top).background(Theme.bg)
                .environmentObject(model).environment(\.colorScheme, scheme),
                output.appendingPathComponent("ui-polish-detail-\(suffix).png"))
            let focusSuffix = suffix == "light" ? "" : "-dark"
            render(HStack(spacing: 28) {
                PowerButton(on: true, tint: Theme.cool, action: {})
                PowerButton(on: false, tint: Theme.cool, action: {})
                PowerButton(on: false, tint: Theme.cool, action: {}).disabled(true)
            }.frame(maxWidth: .infinity, maxHeight: .infinity).background(Theme.bg)
                .environment(\.colorScheme, scheme).environment(\.forceFocusChrome, true),
                output.appendingPathComponent("ui-polish-focus-power\(focusSuffix).png"), size: CGSize(width: 360, height: 120))
            render(UIPolishFocusTiles().padding(18).background(Theme.bg)
                .environment(\.colorScheme, scheme).environment(\.forceFocusChrome, true),
                output.appendingPathComponent("ui-polish-focus-tile\(focusSuffix).png"), size: CGSize(width: 360, height: 260))
            render(UIPolishFocusList().padding(18).background(Theme.bg)
                .environmentObject(model).environment(\.colorScheme, scheme).environment(\.forceFocusChrome, true),
                output.appendingPathComponent("ui-polish-focus-list\(focusSuffix).png"), size: CGSize(width: 360, height: 320))
            render(UIPolishFocusSettings().padding(18).background(Theme.bg)
                .environment(\.colorScheme, scheme).environment(\.forceFocusChrome, true),
                output.appendingPathComponent("ui-polish-focus-settings\(focusSuffix).png"), size: CGSize(width: 360, height: 260))
            let loginModel = AppModel(mock: true)
            loginModel.session = nil; loginModel.qrImage = nil; loginModel.loggingIn = false
            render(LoginView().background(Theme.bg)
                .environmentObject(loginModel).environment(\.colorScheme, scheme).environment(\.forceFocusChrome, true),
                output.appendingPathComponent("ui-polish-focus-login\(focusSuffix).png"))
        }
        exit(0)
    }
}

private struct UIPolishFocusList: View {
    @EnvironmentObject var m: AppModel
    @FocusState private var searchFocused: Bool
    @State private var search = ""

    var body: some View {
        VStack(spacing: 16) {
            DeviceSearchField(text: $search, focused: $searchFocused, submit: {})
            if let device = m.devices.first(where: { $0.category == .light }) {
                DeviceRow(device: device, focused: false)
                DeviceRow(device: device, focused: false).disabled(true)
            }
            if let device = m.devices.first(where: { $0.category == .ac }) {
                ACMiniCard(device: device).frame(width: 152)
            }
        }
    }
}

private struct UIPolishFocusSettings: View {
    @State private var isOn = true

    var body: some View {
        SettingsGroup {
            VStack(spacing: 18) {
                SwitchRow(title: L("每次写操作弹窗确认", "Confirm every write"), isOn: $isOn)
                SwitchRow(title: L("设备离线", "Device offline"), isOn: .constant(false)).disabled(true)
                ActionRow(title: L("重试", "Retry"), icon: "arrow.clockwise", action: {})
                ActionRow(title: L("清除历史记录…", "Clear history…"), icon: "trash", destructive: true, action: {})
                ActionRow(title: L("重试", "Retry"), icon: "arrow.clockwise", action: {}).disabled(true)
            }
        }
    }
}

private struct UIPolishFocusTiles: View {
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                ToggleTile(title: L("开关", "Power"), icon: "power", isOn: true, tint: Theme.cool, action: {})
                MenuTile(title: L("模式", "Mode"), value: L("自动", "Auto"), icon: "a.circle", active: false, tint: Theme.cool) {
                    Button(L("自动", "Auto")) {}
                }
                ActionTile(title: L("重试", "Retry"), icon: "arrow.clockwise", tint: Theme.cool, action: {})
            }
            Button {} label: { WideButtonFace(title: L("看直播", "Watch live"), icon: "play.fill", tint: .purple) }
                .buttonStyle(.pressable).detailKeyboardAction({})
            Button {} label: { WideButtonFace(title: L("重试", "Retry"), icon: "arrow.clockwise", tint: .purple, enabled: false) }
                .buttonStyle(.pressable).detailKeyboardAction({}).disabled(true)
        }
    }
}
