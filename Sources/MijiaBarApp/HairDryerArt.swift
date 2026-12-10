import SwiftUI

/// 手持吹风机：横向风筒、出风口、后进风口和手枪握把。开机时出风口有短气流、状态灯亮。
struct HairDryerArt: View {
    let on: Bool, tint: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        ZStack {
            Ambient(tint, on ? 0.22 : 0, width: 168, height: 46).position(x: 118, y: 78)
            RoundedRectangle(cornerRadius: 11).appliance(tint, on ? 1 : 0).frame(width: 28, height: 62).position(x: 78, y: 98)
            RoundedRectangle(cornerRadius: 8).fill(aluminum).frame(width: 20, height: 10).position(x: 78, y: 124)
            RoundedRectangle(cornerRadius: 16).appliance(tint, on ? 1 : 0).frame(width: 118, height: 36).position(x: 112, y: 52)
            RoundedRectangle(cornerRadius: 4).fill(darkGlass).frame(width: 16, height: 22).position(x: 66, y: 52)
            ForEach(0..<3, id: \.self) { index in
                Capsule().fill(aluminum.opacity(0.75)).frame(width: 2, height: 16).position(x: 62 + CGFloat(index) * 4, y: 52)
            }
            RoundedRectangle(cornerRadius: 6).fill(aluminum).frame(width: 16, height: 28).position(x: 166, y: 52)
            RoundedRectangle(cornerRadius: 3).fill(darkGlass).frame(width: 8, height: 16).position(x: 170, y: 52)
            Capsule().fill(darkGlass).overlay { Capsule().fill(tint).opacity(on ? 1 : 0) }
                .frame(width: 10, height: 4).position(x: 128, y: 42)
            ForEach(0..<3, id: \.self) { index in
                Capsule().fill(tint.opacity(on ? 0.9 - Double(index) * 0.25 : 0))
                    .frame(width: 18 - CGFloat(index) * 4, height: 3)
                    .position(x: 188 + CGFloat(index) * 9, y: 46 + CGFloat(index) * 6)
            }
        }.frame(width: 220, height: 136).animation(reduceMotion ? nil : Motion.smooth, value: on)
    }
}
