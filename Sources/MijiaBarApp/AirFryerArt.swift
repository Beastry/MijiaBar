import SwiftUI

/// 台面空气炸锅：圆角方形机身、前抽拉炸篮、横把手和小触控面板。烹饪时炸篮前沿有暖光、状态灯亮。
struct AirFryerArt: View {
    let on: Bool, tint: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        ZStack {
            Ambient(tint, on ? 0.28 : 0, width: 150, height: 64).position(x: 110, y: 100)
            RoundedRectangle(cornerRadius: 22, style: .continuous).appliance(tint, on ? 1 : 0)
                .frame(width: 128, height: 108).position(x: 110, y: 68)
            RoundedRectangle(cornerRadius: 4, style: .continuous).fill(darkGlass)
                .frame(width: 34, height: 10).position(x: 96, y: 32)
            Capsule().fill(darkGlass).overlay { Capsule().fill(tint).opacity(on ? 1 : 0) }
                .frame(width: 10, height: 4).position(x: 146, y: 32)
            RoundedRectangle(cornerRadius: 10, style: .continuous).fill(darkGlass)
                .frame(width: 108, height: 52).position(x: 110, y: 86)
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 1, green: 0.76, blue: 0.34), tint.opacity(0.2)], startPoint: .bottom, endPoint: .top))
                .frame(width: 96, height: 16).opacity(on ? 0.92 : 0).position(x: 110, y: 100)
            Capsule().fill(aluminum).frame(width: 64, height: 8).position(x: 110, y: 90)
        }.frame(width: 220, height: 136).animation(reduceMotion ? nil : Motion.smooth, value: on)
    }
}
