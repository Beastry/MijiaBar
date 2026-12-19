import SwiftUI

/// 台面咖啡机：立式机身、侧水箱、冲煮头、滴水盘和杯子。开机冲煮时冒蒸汽、状态灯亮。
struct CoffeeMachineArt: View {
    let on: Bool, tint: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        PowerTimeline(on: on, running: true) { t, k in
            ZStack {
                Ambient(tint, k * 0.46, width: 168, height: 92).position(x: 112, y: 86)
                tank.position(x: 156, y: 70)
                bodyShell(k).position(x: 100, y: 68)
                brewHead.position(x: 100, y: 48)
                dripTray.position(x: 100, y: 116)
                cup.position(x: 100, y: 104)
                Canvas { ctx, _ in steam(&ctx, t: t, k: k) }
            }
            .frame(width: 220, height: 136)
        }
    }
    private var tank: some View {
        let glass = RoundedRectangle(cornerRadius: 8, style: .continuous)
        return ZStack {
            glass.fill(LinearGradient(colors: [Color(white: 0.72).opacity(0.55), .white.opacity(0.78),
                                               Color(white: 0.86).opacity(0.42), Color(white: 0.62).opacity(0.7)],
                                      startPoint: .leading, endPoint: .trailing))
                .overlay(glass.stroke(.white.opacity(0.72), lineWidth: 1))
                .frame(width: 28, height: 78)
            glass.fill(LinearGradient(colors: [.cyan.opacity(0.42), .blue.opacity(0.28)], startPoint: .top, endPoint: .bottom))
                .frame(width: 18, height: 46).offset(y: 10)
            Capsule().fill(.white.opacity(0.55)).frame(width: 3, height: 28).offset(x: -8, y: -6)
        }
    }
    private func bodyShell(_ k: Double) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous).appliance(tint, k).frame(width: 86, height: 92)
            RoundedRectangle(cornerRadius: 4, style: .continuous).fill(darkGlass).frame(width: 28, height: 10).offset(x: -16, y: -28)
            Capsule().fill(darkGlass).frame(width: 22, height: 8)
                .overlay { Capsule().fill(tint).frame(width: 12, height: 4).opacity(k).shadow(color: tint, radius: 3 * k) }
                .offset(x: 20, y: -28)
        }
    }
    private var brewHead: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6, style: .continuous).fill(aluminum).frame(width: 54, height: 16)
            Capsule().fill(darkGlass).frame(width: 10, height: 14).offset(y: 12)
            Capsule().fill(aluminum).frame(width: 18, height: 4).offset(y: 6)
        }
    }
    private var dripTray: some View {
        ZStack {
            Capsule().fill(aluminum).frame(width: 108, height: 8)
            RoundedRectangle(cornerRadius: 4, style: .continuous).fill(darkGlass).frame(width: 92, height: 10)
            HStack(spacing: 4) {
                ForEach(0..<9, id: \.self) { _ in Capsule().fill(.white.opacity(0.18)).frame(width: 6, height: 1.5) }
            }
        }
    }
    private var cup: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(LinearGradient(colors: [Color(white: 0.97), Color(white: 0.82)], startPoint: .top, endPoint: .bottom))
                .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous).stroke(.white.opacity(0.8), lineWidth: 1))
                .frame(width: 28, height: 22)
            Capsule().stroke(aluminum, lineWidth: 2).frame(width: 10, height: 12).offset(x: 16)
            Capsule().fill(Color(red: 0.36, green: 0.20, blue: 0.12).opacity(0.85)).frame(width: 20, height: 5).offset(y: -6)
        }
    }
    /// 蒸汽从杯口升起，冲煮时可见。
    private func steam(_ ctx: inout GraphicsContext, t: Double, k: Double) {
        guard k > 0.01 else { return }
        let phase = reduceMotion ? 0 : t * 0.42
        var dots: [(CGPoint, Double)] = []
        for i in 0..<10 {
            let u = (phase + Double(i) / 10).truncatingRemainder(dividingBy: 1)
            let x = 100 + sin(u * 8 - phase * 2) * 5 * u
            dots.append((CGPoint(x: x, y: 90 - u * 28), k * 0.62 * sin(u * .pi)))
        }
        particles(&ctx, dots, tint: tint)
    }
}
