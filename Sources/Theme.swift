import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }
}

enum Helvetica {
    static func regular(_ size: CGFloat) -> Font { .custom("HelveticaNeue", size: size) }
    static func bold(_ size: CGFloat) -> Font { .custom("HelveticaNeue-Bold", size: size) }
    static func light(_ size: CGFloat) -> Font { .custom("HelveticaNeue-Light", size: size) }
}

enum MarkerFelt {
    static func thin(_ size: CGFloat) -> Font { .custom("MarkerFelt-Thin", size: size) }
    static func wide(_ size: CGFloat) -> Font { .custom("MarkerFelt-Wide", size: size) }
}

/// Small deterministic random generator so textures look the same every launch.
struct SeededRandom {
    private var state: UInt64

    init(seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }

    mutating func next() -> Double {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Double(state >> 11) / 9007199254740992.0
    }

    mutating func next(_ range: ClosedRange<Double>) -> Double {
        range.lowerBound + next() * (range.upperBound - range.lowerBound)
    }
}

struct DimPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.brightness(configuration.isPressed ? -0.25 : 0)
    }
}

extension View {
    /// Classic iOS 6 engraved look for white text on dark bars.
    func embossedDark() -> some View { shadow(color: .black.opacity(0.55), radius: 0, x: 0, y: -1) }
    /// Classic iOS 6 letterpress look for dark text on light surfaces.
    func embossedLight() -> some View { shadow(color: .white.opacity(0.9), radius: 0, x: 0, y: 1) }
}
