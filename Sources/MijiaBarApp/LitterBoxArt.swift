import SwiftUI

struct LitterBoxArt: View {
    let on: Bool, tint: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        ZStack {
            Ambient(tint, on ? 0.22 : 0, width: 155, height: 45).position(x: 110, y: 112)
            RoundedRectangle(cornerRadius: 8).fill(darkGlass).frame(width: 14, height: 12).position(x: 70, y: 123)
            RoundedRectangle(cornerRadius: 8).fill(darkGlass).frame(width: 14, height: 12).position(x: 150, y: 123)
            RoundedRectangle(cornerRadius: 17).appliance(tint, on ? 1 : 0).frame(width: 132, height: 32).position(x: 110, y: 109)
            Ellipse().fill(aluminum).frame(width: 128, height: 107).position(x: 110, y: 58)
            Ellipse().fill(LinearGradient(colors: [Theme.bg2.opacity(0.85), tint.opacity(0.16)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 114, height: 96).position(x: 113, y: 58)
            RoundedRectangle(cornerRadius: 33).fill(aluminum).frame(width: 77, height: 79).position(x: 110, y: 65)
            RoundedRectangle(cornerRadius: 29).fill(darkGlass)
                .frame(width: 65, height: 67).position(x: 110, y: 65)
            Ellipse().fill(tint.opacity(0.4)).frame(width: 51, height: 13).position(x: 110, y: 89)
            ForEach(0..<7) { index in
                Capsule().fill(aluminum.opacity(0.6)).frame(width: 3, height: 2)
                    .position(x: 92 + CGFloat(index) * 6, y: index.isMultiple(of: 2) ? 87 : 91)
            }
            RoundedRectangle(cornerRadius: 5).fill(aluminum).frame(width: 78, height: 8).position(x: 110, y: 99)
            RoundedRectangle(cornerRadius: 7).stroke(Theme.stroke, lineWidth: 1).frame(width: 88, height: 15).position(x: 110, y: 114)
            Capsule().fill(.secondary).frame(width: 24, height: 3).position(x: 110, y: 112)
            Capsule().fill(darkGlass).overlay { Capsule().fill(tint).opacity(on ? 1 : 0) }
                .frame(width: 9, height: 3).position(x: 157, y: 108)
        }.frame(width: 220, height: 136).animation(reduceMotion ? nil : Motion.smooth, value: on)
    }
}
