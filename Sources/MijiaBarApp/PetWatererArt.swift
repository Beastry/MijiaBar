import SwiftUI

struct PetWatererArt: View {
    let on: Bool, tint: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        ZStack {
            Ambient(tint, on ? 0.25 : 0, width: 155, height: 55).position(x: 110, y: 104)
            RoundedRectangle(cornerRadius: 22).fill(aluminum).frame(width: 90, height: 74).position(x: 110, y: 51)
            RoundedRectangle(cornerRadius: 18)
                .fill(LinearGradient(colors: [Theme.bg2.opacity(0.85), tint.opacity(0.22)], startPoint: .leading, endPoint: .trailing))
                .frame(width: 80, height: 64).position(x: 110, y: 52)
            RoundedRectangle(cornerRadius: 13).fill(tint.opacity(on ? 0.5 : 0.18))
                .frame(width: 68, height: 37).position(x: 110, y: 64)
            Ellipse().fill(tint.opacity(on ? 0.65 : 0.22)).frame(width: 68, height: 9).position(x: 110, y: 46)
            Capsule().fill(Theme.bg2.opacity(0.45)).frame(width: 8, height: 47).position(x: 80, y: 49)
            Capsule().fill(aluminum).frame(width: 87, height: 9).position(x: 110, y: 17)
            RoundedRectangle(cornerRadius: 23).appliance(tint, on ? 1 : 0).frame(width: 132, height: 40).position(x: 110, y: 99)
            Ellipse().fill(aluminum).frame(width: 116, height: 33).position(x: 110, y: 103)
            Ellipse().fill(darkGlass).frame(width: 100, height: 24).position(x: 110, y: 100)
            Ellipse().fill(tint.opacity(on ? 0.62 : 0.18)).frame(width: 94, height: 18).position(x: 110, y: 100)
            Capsule().fill(aluminum).frame(width: 28, height: 13).position(x: 110, y: 87)
            Capsule().fill(tint.opacity(on ? 0.9 : 0.15)).frame(width: 17, height: 5).position(x: 110, y: 86)
            if on {
                Capsule().fill(tint.opacity(0.8)).frame(width: 8, height: 10).position(x: 110, y: 93)
                Ellipse().stroke(tint.opacity(0.85), lineWidth: 1.5).frame(width: 34, height: 7).position(x: 110, y: 100)
                Ellipse().stroke(tint.opacity(0.45), lineWidth: 1).frame(width: 67, height: 12).position(x: 110, y: 101)
            }
            Capsule().fill(darkGlass).overlay { Capsule().fill(tint).opacity(on ? 1 : 0) }
                .frame(width: 12, height: 3).position(x: 110, y: 118)
        }.frame(width: 220, height: 136).animation(reduceMotion ? nil : Motion.smooth, value: on)
    }
}
