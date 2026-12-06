import SwiftUI

struct MicrowaveArt: View {
    let on: Bool, tint: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        ZStack {
            Ambient(tint, on ? 0.3 : 0, width: 200, height: 75).position(x: 110, y: 93)
            ForEach([41.0, 179.0], id: \.self) { horizontal in
                RoundedRectangle(cornerRadius: 2).fill(aluminum).frame(width: 17, height: 7).position(x: horizontal, y: 109)
            }
            RoundedRectangle(cornerRadius: 9).appliance(tint, on ? 1 : 0).frame(width: 204, height: 83).position(x: 110, y: 65)
            RoundedRectangle(cornerRadius: 6).fill(darkGlass).frame(width: 148, height: 66).position(x: 88, y: 65)
            RoundedRectangle(cornerRadius: 4).fill(darkGlass).frame(width: 123, height: 48).position(x: 84, y: 65)
                .overlay {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(RadialGradient(colors: [Color(red: 1, green: 0.77, blue: 0.36), tint.opacity(0.18)], center: .trailing, startRadius: 0, endRadius: 125))
                        .frame(width: 123, height: 48).opacity(on ? 0.8 : 0)
                }
            Ellipse().fill(aluminum.opacity(on ? 0.5 : 0.1)).frame(width: 85, height: 5).position(x: 84, y: 81)
            ForEach(0..<7) { column in
                ForEach(0..<3) { row in
                    Circle().fill(Color.black.opacity(0.25)).frame(width: 2, height: 2)
                        .position(x: CGFloat(38 + column * 15), y: CGFloat(50 + row * 11))
                }
            }
            Capsule().fill(aluminum).frame(width: 4, height: 35).position(x: 152, y: 65)
            RoundedRectangle(cornerRadius: 3).fill(darkGlass).frame(width: 29, height: 13).position(x: 185, y: 44)
            HStack(spacing: 2) {
                ForEach(0..<4) { _ in Capsule().fill(tint).frame(width: 3, height: 6) }
            }.opacity(on ? 1 : 0).position(x: 185, y: 44)
            ForEach(0..<3) { row in
                ForEach(0..<3) { column in
                    RoundedRectangle(cornerRadius: 1).fill(aluminum).frame(width: 6, height: 4)
                        .position(x: CGFloat(175 + column * 10), y: CGFloat(61 + row * 9))
                }
            }
            RoundedRectangle(cornerRadius: 2).fill(aluminum).frame(width: 27, height: 6).position(x: 185, y: 92)
        }.frame(width: 220, height: 136).animation(reduceMotion ? nil : Motion.smooth, value: on)
    }
}
