import SwiftUI

enum Wallpaper: Int, CaseIterable, Identifiable {
    case raindrops, linen, sunset

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .raindrops: return "Raindrops"
        case .linen: return "Linen"
        case .sunset: return "Sunset"
        }
    }
}

struct WallpaperView: View {
    let wallpaper: Wallpaper

    var body: some View {
        Group {
            switch wallpaper {
            case .raindrops: RaindropsWallpaper()
            case .linen: LinenTexture(base: Color(hex: 0x5D6169))
            case .sunset: SunsetWallpaper()
            }
        }
        .drawingGroup()
    }
}

struct RaindropsWallpaper: View {
    var body: some View {
        Canvas { ctx, size in
            let rect = CGRect(origin: .zero, size: size)
            ctx.fill(Path(rect), with: .linearGradient(
                Gradient(colors: [Color(hex: 0x0B3D6E), Color(hex: 0x1C6EA4), Color(hex: 0x0A2C52)]),
                startPoint: .zero,
                endPoint: CGPoint(x: size.width, y: size.height)))

            var rng = SeededRandom(seed: 6)
            let count = Int(size.width * size.height / 2600)
            for _ in 0..<count {
                let r = rng.next(2...13)
                let x = rng.next(0...Double(size.width))
                let y = rng.next(0...Double(size.height))
                let drop = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2.15)
                ctx.fill(Path(ellipseIn: drop), with: .radialGradient(
                    Gradient(colors: [Color.white.opacity(0.04), Color.white.opacity(0.28)]),
                    center: CGPoint(x: x, y: y + r * 0.2),
                    startRadius: 0,
                    endRadius: r * 1.1))
                ctx.stroke(Path(ellipseIn: drop), with: .color(.white.opacity(0.18)), lineWidth: 0.6)
                let glint = CGRect(x: x - r * 0.45, y: y - r * 0.6, width: r * 0.4, height: r * 0.3)
                ctx.fill(Path(ellipseIn: glint), with: .color(.white.opacity(0.55)))
            }
        }
    }
}

struct LinenTexture: View {
    var base: Color

    var body: some View {
        Canvas { ctx, size in
            let rect = CGRect(origin: .zero, size: size)
            ctx.fill(Path(rect), with: .color(base))
            var rng = SeededRandom(seed: 42)

            var y: CGFloat = 0
            while y < size.height {
                let alpha = rng.next(0.02...0.09)
                let tone: Color = rng.next() > 0.5 ? .white : .black
                ctx.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 1)), with: .color(tone.opacity(alpha)))
                y += 1.5
            }

            var x: CGFloat = 0
            while x < size.width {
                let alpha = rng.next(0.02...0.08)
                let tone: Color = rng.next() > 0.5 ? .white : .black
                ctx.fill(Path(CGRect(x: x, y: 0, width: 1, height: size.height)), with: .color(tone.opacity(alpha)))
                x += 1.5
            }

            ctx.fill(Path(rect), with: .radialGradient(
                Gradient(colors: [.clear, .black.opacity(0.35)]),
                center: CGPoint(x: size.width / 2, y: size.height / 2),
                startRadius: 0,
                endRadius: max(size.width, size.height) * 0.75))
        }
    }
}

struct SunsetWallpaper: View {
    var body: some View {
        Canvas { ctx, size in
            let rect = CGRect(origin: .zero, size: size)
            ctx.fill(Path(rect), with: .linearGradient(
                Gradient(colors: [Color(hex: 0x2B1B4A), Color(hex: 0x8C3B6B), Color(hex: 0xF07A45), Color(hex: 0xFFC46B)]),
                startPoint: .zero,
                endPoint: CGPoint(x: 0, y: size.height)))

            let sun = CGPoint(x: size.width * 0.5, y: size.height * 0.72)
            ctx.fill(Path(ellipseIn: CGRect(x: sun.x - 160, y: sun.y - 160, width: 320, height: 320)),
                     with: .radialGradient(Gradient(colors: [Color(hex: 0xFFF2C4, opacity: 0.9), .clear]),
                                           center: sun, startRadius: 10, endRadius: 160))

            var hills = Path()
            hills.move(to: CGPoint(x: 0, y: size.height * 0.8))
            hills.addCurve(to: CGPoint(x: size.width, y: size.height * 0.78),
                           control1: CGPoint(x: size.width * 0.3, y: size.height * 0.7),
                           control2: CGPoint(x: size.width * 0.6, y: size.height * 0.88))
            hills.addLine(to: CGPoint(x: size.width, y: size.height))
            hills.addLine(to: CGPoint(x: 0, y: size.height))
            hills.closeSubpath()
            ctx.fill(hills, with: .color(Color(hex: 0x2A1430, opacity: 0.85)))
        }
    }
}

/// The blue-gray striped background used behind iOS 6 settings tables.
struct PinstripeBackground: View {
    var body: some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: 0xC5CCD4)))
            var x: CGFloat = 0
            while x < size.width {
                ctx.fill(Path(CGRect(x: x, y: 0, width: 3, height: size.height)), with: .color(Color(hex: 0xCBD2D8)))
                x += 7
            }
        }
    }
}
