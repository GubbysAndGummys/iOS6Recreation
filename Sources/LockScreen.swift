import SwiftUI

struct LockScreenView: View {
    let wallpaper: Wallpaper
    let onUnlock: () -> Void
    @State var opening = false

    var body: some View {
        ZStack {
            WallpaperView(wallpaper: wallpaper)
            VStack(spacing: 0) {
                LockClockPanel()
                    .offset(y: opening ? -170 : 0)
                Spacer()
                SlideToUnlockBar {
                    withAnimation(.easeIn(duration: 0.3)) { opening = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { onUnlock() }
                }
                .offset(y: opening ? 170 : 0)
            }
        }
    }
}

struct LockClockPanel: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { ctx in
            VStack(spacing: 0) {
                Text(ctx.date, format: .dateTime.hour(.defaultDigits(amPM: .omitted)).minute())
                    .font(Helvetica.light(64))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.6), radius: 1, x: 0, y: -1)
                Text(ctx.date, format: .dateTime.weekday(.wide).month(.wide).day())
                    .font(Helvetica.bold(15))
                    .foregroundColor(.white)
                    .embossedDark()
            }
            .frame(maxWidth: .infinity)
            .frame(height: 106)
            .background(GlassPanel())
        }
    }
}

struct SlideToUnlockBar: View {
    let onUnlock: () -> Void
    @State var dragX: CGFloat = 0
    @State var shimmer: CGFloat = 0
    @State var unlocked = false
    let knobWidth: CGFloat = 70

    var body: some View {
        GeometryReader { geo in
            let trackWidth = geo.size.width - 40
            let maxX = max(trackWidth - knobWidth - 6, 1)
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(LinearGradient(colors: [Color(hex: 0x050505), Color(hex: 0x2A2A2A)], startPoint: .top, endPoint: .bottom))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.18), lineWidth: 1))
                ShimmerText(text: "slide to unlock", phase: shimmer)
                    .frame(maxWidth: .infinity)
                    .padding(.leading, knobWidth)
                    .opacity(Double(max(0, 1 - dragX / max(maxX * 0.45, 1))))
                knob
                    .offset(x: 3 + dragX)
                    .gesture(
                        DragGesture()
                            .onChanged { v in
                                guard !unlocked else { return }
                                dragX = min(max(0, v.translation.width), maxX)
                            }
                            .onEnded { _ in
                                guard !unlocked else { return }
                                if dragX >= maxX * 0.9 {
                                    unlocked = true
                                    withAnimation(.easeOut(duration: 0.1)) { dragX = maxX }
                                    onUnlock()
                                } else {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { dragX = 0 }
                                }
                            }
                    )
            }
            .frame(width: trackWidth, height: 52)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: 96)
        .background(GlassPanel())
        .onAppear {
            withAnimation(.linear(duration: 2.4).repeatForever(autoreverses: false)) { shimmer = 1 }
        }
    }

    private var knob: some View {
        RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(LinearGradient(colors: [Color(hex: 0xFAFAFA), Color(hex: 0xBDBDBD)], startPoint: .top, endPoint: .bottom))
            .overlay(
                Image(systemName: "arrow.right")
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundColor(Color(hex: 0x8C8C8C))
                    .embossedLight()
            )
            .frame(width: knobWidth, height: 46)
            .shadow(color: .black.opacity(0.5), radius: 1, x: 0, y: 1)
    }
}

/// "slide to unlock" with the moving shine.
struct ShimmerText: View {
    let text: String
    let phase: CGFloat

    var body: some View {
        let label = Text(text).font(Helvetica.regular(22))
        label
            .foregroundColor(Color(white: 0.42))
            .overlay(
                GeometryReader { g in
                    LinearGradient(colors: [.clear, .white, .clear], startPoint: .leading, endPoint: .trailing)
                        .frame(width: g.size.width * 0.45)
                        .offset(x: -g.size.width * 0.45 + phase * g.size.width * 1.45)
                }
                .mask(label)
            )
    }
}
