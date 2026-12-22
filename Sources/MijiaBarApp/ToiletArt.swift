import SwiftUI

/// 智能马桶：陶瓷座体与底座、后侧薄控制台、侧面指示键和贴合的座圈 / 上盖。
/// 在线且开机或座圈加热时座圈泛暖光、指示键带设备色；关机、空闲或离线时熄灭。
struct ToiletArt: View {
    let on: Bool, tint: Color

    var body: some View {
        PowerTimeline(on: on, running: true) { _, k in
            ZStack {
                Ambient(tint, k * 0.38, width: 196, height: 92).position(x: 112, y: 96)
                Ellipse().fill(Color.black.opacity(0.16)).frame(width: 92, height: 12).position(x: 104, y: 124)
                pedestal(k)
                bowl(k)
                deck(k)
                lid(k)
                seat(k)
                buttons(k)
            }
            .frame(width: 220, height: 136)
        }
    }

    private func pedestal(_ k: Double) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .appliance(tint, k * 0.55)
                .frame(width: 58, height: 46)
                .position(x: 102, y: 104)
            Capsule().fill(Color.black.opacity(0.10)).frame(width: 36, height: 4).position(x: 102, y: 122)
        }
    }

    private func bowl(_ k: Double) -> some View {
        ZStack {
            Ellipse()
                .fill(LinearGradient(colors: [Color(white: 0.98), Color(white: 0.84)], startPoint: .top, endPoint: .bottom))
                .frame(width: 108, height: 52)
                .overlay(Ellipse().stroke(.white.opacity(0.7), lineWidth: 1).frame(width: 108, height: 52))
                .shadow(color: k > 0.01 ? tint.opacity(0.28 * k) : .black.opacity(0.16), radius: 4, y: 3)
                .position(x: 100, y: 86)
            Ellipse()
                .fill(LinearGradient(colors: [Color(white: 0.90), Color(white: 0.74)], startPoint: .top, endPoint: .bottom))
                .frame(width: 62, height: 24)
                .position(x: 98, y: 88)
        }
    }

    private func deck(_ k: Double) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(LinearGradient(colors: [Color(white: 0.96), Color(white: 0.78)], startPoint: .top, endPoint: .bottom))
                .frame(width: 78, height: 22)
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(.white.opacity(0.55), lineWidth: 1).frame(width: 78, height: 22))
                .position(x: 128, y: 58)
            Capsule().fill(darkGlass).frame(width: 18, height: 5)
                .overlay(Capsule().fill(tint).frame(width: 10, height: 2).opacity(0.18 + 0.82 * k))
                .position(x: 128, y: 58)
        }
    }

    private func lid(_ k: Double) -> some View {
        Ellipse()
            .fill(LinearGradient(colors: [Color(white: 0.97), Color(white: 0.80 - 0.04 * k)], startPoint: .top, endPoint: .bottom))
            .frame(width: 86, height: 34)
            .overlay(Ellipse().stroke(.white.opacity(0.62), lineWidth: 1).frame(width: 86, height: 34))
            .rotationEffect(.degrees(-8))
            .position(x: 118, y: 50)
    }

    private func seat(_ k: Double) -> some View {
        ZStack {
            Ellipse()
                .stroke(LinearGradient(colors: [Color(white: 0.94), Color(white: 0.76)], startPoint: .top, endPoint: .bottom), lineWidth: 9)
                .frame(width: 92, height: 38)
            Ellipse()
                .stroke(tint.opacity(0.10 + 0.55 * k), lineWidth: 3)
                .frame(width: 92, height: 38)
            Glow(tint, 0.55 * k, diameter: 54, softness: 16)
        }
        .position(x: 100, y: 78)
    }

    private func buttons(_ k: Double) -> some View {
        VStack(spacing: 5) {
            ForEach(0..<3, id: \.self) { i in
                Capsule()
                    .fill(Color.black.opacity(0.18))
                    .frame(width: 5, height: 11)
                    .overlay(Capsule().fill(tint).frame(width: 2.5, height: 6).opacity((i == 0 ? 1 : 0.7) * k))
            }
        }
        .position(x: 164, y: 78)
    }
}
