import SwiftUI

/// 家用无线路由器：低矮横向机身、后侧天线、前侧状态灯和无线信号弧线。
/// 在线且开启时灯和信号弧线亮起，离线、关机或空闲时全部熄灭。
struct RouterArt: View {
    let on: Bool, tint: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        PowerTimeline(on: on, running: true) { t, k in
            let pulse = reduceMotion ? 1.0 : 0.82 + 0.18 * sin(t * 2.2)
            ZStack {
                Ambient(tint, k * 0.42, width: 214, height: 86).position(x: 110, y: 94)
                antennas(k)
                signalArcs(k, pulse: pulse)
                chassis(k)
                vents
                leds(k, pulse: pulse)
            }
            .frame(width: 220, height: 136)
        }
    }

    private func antennas(_ k: Double) -> some View {
        ZStack {
            Capsule().fill(aluminum).frame(width: 7, height: 64).position(x: 46, y: 49)
                .overlay(Capsule().fill(tint.opacity(0.18 * k)).frame(width: 3, height: 52).position(x: 46, y: 46))
            Capsule().fill(aluminum).frame(width: 6, height: 54).position(x: 76, y: 54)
            Capsule().fill(aluminum).frame(width: 6, height: 54).position(x: 144, y: 54)
            Capsule().fill(aluminum).frame(width: 7, height: 64).position(x: 174, y: 49)
                .overlay(Capsule().fill(tint.opacity(0.18 * k)).frame(width: 3, height: 52).position(x: 174, y: 46))
        }
    }

    private func signalArcs(_ k: Double, pulse: Double) -> some View {
        ZStack {
            ForEach(0..<3, id: \.self) { i in
                Circle().trim(from: 0.63, to: 0.87)
                    .stroke(tint.opacity(k * pulse * (0.34 - Double(i) * 0.07)), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .frame(width: 34 + CGFloat(i) * 16, height: 34 + CGFloat(i) * 16)
                    .position(x: 110, y: 72)
            }
        }
    }

    private func chassis(_ k: Double) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(Color.black.opacity(0.16))
                .frame(width: 174, height: 18)
                .offset(y: 13)
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .appliance(tint, k * 0.8)
                .frame(width: 178, height: 38)
                .position(x: 110, y: 93)
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(LinearGradient(colors: [Color.white.opacity(0.5), Color.white.opacity(0.05)], startPoint: .top, endPoint: .bottom))
                .frame(width: 164, height: 11)
                .position(x: 110, y: 80)
            Capsule().fill(Color.black.opacity(0.10)).frame(width: 56, height: 3).position(x: 110, y: 106)
        }
    }

    private var vents: some View {
        HStack(spacing: 4) {
            ForEach(0..<8, id: \.self) { _ in Capsule().fill(Color.black.opacity(0.17)).frame(width: 8, height: 2) }
        }
        .position(x: 110, y: 94)
    }

    private func leds(_ k: Double, pulse: Double) -> some View {
        HStack(spacing: 7) {
            ForEach(0..<4, id: \.self) { i in
                Circle().fill(Color.black.opacity(0.34))
                    .frame(width: 5, height: 5)
                    .overlay(Circle().fill(tint).frame(width: 3, height: 3).opacity(k * pulse * (i == 0 ? 1 : 0.75)))
            }
        }
        .position(x: 110, y: 101)
    }
}
