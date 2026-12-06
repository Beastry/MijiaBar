import SwiftUI

struct PetFeederArt: View {
    let on: Bool, tint: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        ZStack {
            Ambient(tint, on ? 0.25 : 0, width: 150, height: 65).position(x: 110, y: 103)
            RoundedRectangle(cornerRadius: 16).fill(aluminum).frame(width: 78, height: 78).position(x: 110, y: 48)
            RoundedRectangle(cornerRadius: 13)
                .fill(LinearGradient(colors: [Theme.bg2.opacity(0.85), tint.opacity(on ? 0.24 : 0.08)], startPoint: .leading, endPoint: .trailing))
                .frame(width: 72, height: 70).position(x: 110, y: 48)
            RoundedRectangle(cornerRadius: 10).fill(tint.opacity(on ? 0.55 : 0.16))
                .frame(width: 62, height: on ? 46 : 18).position(x: 110, y: on ? 58 : 72)
            ForEach(0..<4) { (row: Int) in
                ForEach(0..<5) { (column: Int) in
                    let angle: Double = (row + column).isMultiple(of: 2) ? 20 : -20
                    let horizontal: CGFloat = CGFloat(87 + column * 11)
                    let vertical: CGFloat = CGFloat(43 + row * 10)
                    Capsule().fill(tint.opacity(on ? 0.85 : 0.2)).frame(width: 7, height: 4)
                        .rotationEffect(.degrees(angle))
                        .position(x: horizontal, y: vertical)
                }
            }.opacity(on ? 1 : 0)
            RoundedRectangle(cornerRadius: 13).fill(Theme.bg2.opacity(0.25)).frame(width: 11, height: 59).position(x: 83, y: 46)
            Capsule().fill(aluminum).frame(width: 86, height: 10).position(x: 110, y: 12)
            Capsule().fill(Theme.bg2).frame(width: 70, height: 4).position(x: 110, y: 9)
            RoundedRectangle(cornerRadius: 15).appliance(tint, on ? 1 : 0).frame(width: 104, height: 43).position(x: 110, y: 95)
            Capsule().fill(darkGlass).overlay { Capsule().fill(tint).opacity(on ? 1 : 0) }
                .frame(width: 14, height: 3).position(x: 110, y: 85)
            Ellipse().fill(aluminum).frame(width: 86, height: 27).position(x: 110, y: 116)
            Ellipse().fill(darkGlass).frame(width: 72, height: 17).position(x: 110, y: 112)
            Ellipse().fill(tint.opacity(on ? 0.65 : 0.15)).frame(width: 59, height: 10).position(x: 110, y: 114)
            ForEach(0..<6) { index in
                Capsule().fill(tint).frame(width: 6, height: 3)
                    .position(x: CGFloat(88 + index * 9), y: CGFloat(112 + (index % 2) * 3))
            }.opacity(on ? 1 : 0)
        }.frame(width: 220, height: 136).animation(reduceMotion ? nil : Motion.smooth, value: on)
    }
}
