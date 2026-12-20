import SwiftUI

/// 投影仪：紧凑机身、侧面散热孔、偏置镜头和开机投影光束。
struct ProjectorArt: View {
    let on: Bool, tint: Color

    var body: some View {
        PowerTimeline(on: on, running: true) { _, k in
            ZStack {
                Ambient(tint, k * 0.42, width: 214, height: 86).position(x: 112, y: 92)
                beam(k)
                chassis(k)
                lens(k)
                vents
                indicator(k)
            }
            .frame(width: 220, height: 136)
        }
    }

    private func beam(_ k: Double) -> some View {
        Path { p in
            p.move(to: CGPoint(x: 51, y: 85))
            p.addLine(to: CGPoint(x: 6, y: 58))
            p.addLine(to: CGPoint(x: 6, y: 112))
            p.closeSubpath()
        }
        .fill(LinearGradient(colors: [tint.opacity(0.02 * k), tint.opacity(0.34 * k)], startPoint: .leading, endPoint: .trailing))
        .overlay {
            Path { p in
                p.move(to: CGPoint(x: 51, y: 85)); p.addLine(to: CGPoint(x: 6, y: 62))
                p.move(to: CGPoint(x: 51, y: 85)); p.addLine(to: CGPoint(x: 6, y: 108))
            }
            .stroke(tint.opacity(0.32 * k), lineWidth: 1)
        }
    }

    private func chassis(_ k: Double) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(Color.black.opacity(0.16))
                .frame(width: 132, height: 18)
                .offset(y: 17)
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .appliance(tint, k * 0.8)
                .frame(width: 138, height: 58)
                .position(x: 108, y: 91)
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(LinearGradient(colors: [.white.opacity(0.52), .white.opacity(0.04)], startPoint: .top, endPoint: .bottom))
                .frame(width: 122, height: 13)
                .position(x: 108, y: 70)
            Capsule().fill(Color.black.opacity(0.12)).frame(width: 74, height: 3).position(x: 108, y: 111)
        }
    }

    private func lens(_ k: Double) -> some View {
        ZStack {
            Circle().fill(aluminum).frame(width: 35, height: 35)
            Circle().fill(darkGlass).frame(width: 27, height: 27)
            Circle().stroke(tint.opacity(0.82 * k), lineWidth: 2).frame(width: 31, height: 31)
            Circle().fill(.white.opacity(0.22 * k)).frame(width: 7, height: 4).offset(x: -6, y: -7)
        }
        .position(x: 51, y: 85)
    }

    private var vents: some View {
        VStack(spacing: 4) {
            ForEach(0..<6, id: \.self) { _ in
                Capsule().fill(Color.black.opacity(0.19)).frame(width: 20, height: 2)
            }
        }
        .position(x: 148, y: 91)
    }

    private func indicator(_ k: Double) -> some View {
        Capsule().fill(darkGlass).frame(width: 16, height: 5)
            .overlay(Capsule().fill(tint).frame(width: 9, height: 2).opacity(k))
            .position(x: 118, y: 80)
    }
}
