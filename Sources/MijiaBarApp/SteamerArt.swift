import SwiftUI

/// 电蒸锅：水箱底座、两层透明蒸笼和拱盖。
struct SteamerArt: View {
    let on: Bool, tint: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        PowerTimeline(on: on, running: true) { t, k in
            ZStack {
                Ambient(tint, k * 0.5, width: 178, height: 106).position(x: 110, y: 83)
                base(k).position(x: 110, y: 111)
                basket.position(x: 110, y: 83)
                basket.position(x: 110, y: 57)
                Path { path in
                    path.move(to: CGPoint(x: 48, y: 44))
                    path.addCurve(to: CGPoint(x: 172, y: 44), control1: CGPoint(x: 60, y: 22), control2: CGPoint(x: 160, y: 22))
                    path.closeSubpath()
                }
                .fill(shellFill).overlay {
                    Capsule().fill(aluminum).frame(width: 16, height: 6).position(x: 110, y: 27)
                    Capsule().fill(shellFill).frame(width: 26, height: 6).position(x: 110, y: 24)
                }
                ForEach([82.0, 138.0], id: \.self) { x in
                    Capsule().fill(aluminum).frame(width: 8, height: 2).position(x: x, y: 33)
                }
                Canvas { ctx, _ in steam(&ctx, t: t, k: k) }
            }
            .frame(width: 220, height: 136)
        }
    }
    private func base(_ k: Double) -> some View {
        ZStack {
            Capsule().fill(aluminum).frame(width: 112, height: 6).offset(y: 14)
            RoundedRectangle(cornerRadius: 12, style: .continuous).appliance(tint, k).frame(width: 134, height: 30)
            // 水位窗
            Capsule().fill(Color(white: 0.68))
                .overlay(alignment: .bottom) {
                    Rectangle().fill(LinearGradient(colors: [.cyan.opacity(0.48), .blue.opacity(0.35)], startPoint: .top, endPoint: .bottom))
                        .frame(height: 6)
                }
                .clipShape(Capsule()).overlay(Capsule().stroke(.white.opacity(0.8), lineWidth: 1))
                .frame(width: 42, height: 10).offset(x: -27)
            Capsule().fill(darkGlass).frame(width: 24, height: 10)
                .overlay { Capsule().fill(tint).frame(width: 13, height: 4).opacity(k).shadow(color: tint, radius: 3 * k) }
                .offset(x: 32)
        }
    }
    private var basket: some View {
        let glass = RoundedRectangle(cornerRadius: 8, style: .continuous)
        return ZStack {
            glass.fill(LinearGradient(colors: [Color(white: 0.60).opacity(0.8), .white.opacity(0.82),
                                               Color(white: 0.83).opacity(0.48), .white.opacity(0.62), Color(white: 0.55).opacity(0.8)],
                                      startPoint: .leading, endPoint: .trailing))
                .overlay(glass.stroke(.white.opacity(0.7), lineWidth: 1))
                .frame(width: 124, height: 26)
            Capsule().fill(.white.opacity(0.6)).frame(width: 3, height: 13).offset(x: -53)
            Capsule().fill(aluminum).frame(width: 116, height: 4).offset(y: 10)
            HStack(spacing: 5) {
                ForEach(0..<12) { _ in Capsule().fill(.black.opacity(0.22)).frame(width: 3, height: 1.5) }
            }.offset(y: 9)
            Capsule().fill(shellFill).frame(width: 144, height: 6).offset(y: -13)
        }.frame(width: 144, height: 26)
    }
    /// 蒸汽从盖顶两侧升起，向外散开。
    private func steam(_ ctx: inout GraphicsContext, t: Double, k: Double) {
        guard k > 0.01 else { return }
        let phase = reduceMotion ? 0 : t * 0.44
        var dots: [(CGPoint, Double)] = []
        for side in [-1.0, 1.0] {
            for i in 0..<8 {
                let u = (phase + Double(i) / 8 + (side + 1) * 0.03).truncatingRemainder(dividingBy: 1)
                let x = 110 + side * (28 + u * 9) + sin(u * 7 - phase * 2 + side) * 3 * u
                dots.append((CGPoint(x: x, y: 33 - u * 31), k * 0.64 * sin(u * .pi)))
            }
        }
        particles(&ctx, dots, tint: tint)
    }
}
